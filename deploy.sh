#!/bin/bash
# Deployment script for Oracle Graph Database

set -e

echo "=== Oracle Graph Database Deployment ==="

# Check if Docker and Docker Compose are installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check Docker daemon is running
if ! docker info &> /dev/null; then
    echo "Error: Docker daemon is not running. Please start Docker service."
    exit 1
fi

echo "✓ Docker and Docker Compose are ready"

# Make scripts executable
chmod +x scripts/*.sh
chmod +x scripts/setup/*.sh
chmod +x scripts/startup/*.sh
chmod +x config/graph/graph-env.sh

echo "✓ Scripts made executable"

# Pull Oracle Database image (this may take a while)
echo "Pulling Oracle Database image (this may take several minutes)..."
docker pull container-registry.oracle.com/database/free:latest

# Build the custom image
echo "Building Oracle Graph Database image..."
docker-compose build

# Start the services
echo "Starting Oracle Graph Database services..."
docker-compose up -d

echo "✓ Services started successfully"

# Wait for database to be ready
echo "Waiting for database to be ready (this may take 2-3 minutes)..."
timeout=300  # 5 minutes timeout
counter=0

while ! docker exec oracle-graph-db sqlplus -s / as sysdba <<< "SELECT 1 FROM DUAL;" &> /dev/null; do
    if [ $counter -ge $timeout ]; then
        echo "Error: Database failed to start within 5 minutes"
        docker-compose logs oracle-db
        exit 1
    fi
    echo "Still waiting... ($counter/$timeout seconds)"
    sleep 10
    counter=$((counter + 10))
done

echo "✓ Database is ready!"

# Show connection information
echo ""
echo "=== Connection Information ==="
echo "Database URL: localhost:1521/ORCLPDB1"
echo "System User: sys (password: Oracle123!)"
echo "Graph User: graphuser (password: GraphPass123!)"
echo "Enterprise Manager: https://localhost:5500/em"
echo "Graph Server: http://localhost:7007"
echo ""

# Show running containers
echo "=== Running Containers ==="
docker-compose ps

echo ""
echo "=== Deployment Complete! ==="
echo "Your Oracle Graph Database is now ready for use."
echo ""
echo "To connect to the database:"
echo "  docker exec -it oracle-graph-db sqlplus graphuser/GraphPass123!@ORCLPDB1"
echo ""
echo "To view logs:"
echo "  docker-compose logs -f"
echo ""
echo "To stop the services:"
echo "  docker-compose down"
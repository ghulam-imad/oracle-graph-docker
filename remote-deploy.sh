#!/bin/bash
# Remote deployment script for Oracle Graph Database to devlab.reka-wawasan.com

set -e

# Configuration
REMOTE_HOST="devlab.reka-wawasan.com"
REMOTE_USER="reka"
REMOTE_PATH="/home/reka/oracle-graph"
PROJECT_NAME="oracle-graph"

echo "=== Remote Oracle Graph Database Deployment ==="
echo "Target Server: $REMOTE_USER@$REMOTE_HOST"
echo "Remote Path: $REMOTE_PATH"
echo ""

# Check if SSH key authentication works
echo "Testing SSH connection..."
if ! ssh -o BatchMode=yes -o ConnectTimeout=10 $REMOTE_USER@$REMOTE_HOST echo "SSH connection successful" 2>/dev/null; then
    echo "Error: Cannot connect to $REMOTE_HOST via SSH"
    echo "Please ensure:"
    echo "1. SSH key authentication is set up"
    echo "2. Server is accessible"
    echo "3. User has proper permissions"
    exit 1
fi

echo "✓ SSH connection verified"

# Create remote directory
echo "Creating remote directory structure..."
ssh $REMOTE_USER@$REMOTE_HOST "mkdir -p $REMOTE_PATH"

# Copy project files to remote server
echo "Copying project files to remote server..."
rsync -avz --progress \
    --exclude='.git' \
    --exclude='*.log' \
    --exclude='.DS_Store' \
    --exclude='node_modules' \
    ./ $REMOTE_USER@$REMOTE_HOST:$REMOTE_PATH/

echo "✓ Files copied successfully"

# Run remote installation and deployment
echo "Running remote deployment..."
ssh $REMOTE_USER@$REMOTE_HOST << 'ENDSSH'
set -e

cd /home/reka/oracle-graph

echo "=== Remote Server Deployment ==="
echo "Server: $(hostname)"
echo "User: $(whoami)"
echo "Working Directory: $(pwd)"
echo ""

# Check system requirements
echo "Checking system requirements..."

# Check available memory
MEMORY_GB=$(free -g | awk '/^Mem:/{print $2}')
if [ "$MEMORY_GB" -lt 8 ]; then
    echo "Warning: System has only ${MEMORY_GB}GB RAM. Oracle DB requires at least 8GB."
    echo "Proceeding anyway, but performance may be affected."
else
    echo "✓ Memory: ${MEMORY_GB}GB available"
fi

# Check disk space
DISK_GB=$(df -BG . | awk 'NR==2 {print $4}' | sed 's/G//')
if [ "$DISK_GB" -lt 50 ]; then
    echo "Warning: Only ${DISK_GB}GB disk space available. Oracle DB requires at least 50GB."
else
    echo "✓ Disk Space: ${DISK_GB}GB available"
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    echo "✓ Docker installed"
else
    echo "✓ Docker already installed"
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "✓ Docker Compose installed"
else
    echo "✓ Docker Compose already installed"
fi

# Start Docker service if not running
if ! sudo systemctl is-active --quiet docker; then
    echo "Starting Docker service..."
    sudo systemctl start docker
    sudo systemctl enable docker
fi

echo "✓ Docker service is running"

# Make scripts executable
chmod +x deploy.sh
chmod +x scripts/*.sh
chmod +x scripts/setup/*.sh
chmod +x scripts/startup/*.sh
chmod +x config/graph/graph-env.sh

echo "✓ Scripts made executable"

# Check if we need to login to Oracle Container Registry
echo "Checking Oracle Container Registry access..."
if ! docker pull container-registry.oracle.com/database/free:latest &> /dev/null; then
    echo ""
    echo "Note: You may need to accept Oracle's license and login to container registry:"
    echo "1. Visit: https://container-registry.oracle.com"
    echo "2. Accept Oracle Standard Terms and Restrictions"
    echo "3. Run: docker login container-registry.oracle.com"
    echo ""
    echo "Continuing with deployment..."
fi

# Run the deployment
echo "Starting Oracle Graph Database deployment..."
./deploy.sh

echo ""
echo "=== Remote Deployment Complete! ==="
echo "Oracle Graph Database is now running on devlab.reka-wawasan.com"
echo ""
echo "Connection Details:"
echo "  Database: devlab.reka-wawasan.com:1521/ORCLPDB1"
echo "  Graph User: graphuser / GraphPass123!"
echo "  Enterprise Manager: https://devlab.reka-wawasan.com:5500/em"
echo "  Graph Server: http://devlab.reka-wawasan.com:7007"
echo ""
echo "To connect from your local machine:"
echo "  sqlplus graphuser/GraphPass123!@devlab.reka-wawasan.com:1521/ORCLPDB1"

ENDSSH

echo ""
echo "=== Deployment Summary ==="
echo "✓ Files copied to remote server"
echo "✓ Dependencies installed"
echo "✓ Oracle Graph Database deployed"
echo ""
echo "Next Steps:"
echo "1. Test the connection from your local machine"
echo "2. Configure firewall rules if needed"
echo "3. Set up monitoring and backups"
echo ""
echo "Remote Management Commands:"
echo "  SSH Access: ssh $REMOTE_USER@$REMOTE_HOST"
echo "  Check Status: ssh $REMOTE_USER@$REMOTE_HOST 'cd $REMOTE_PATH && docker-compose ps'"
echo "  View Logs: ssh $REMOTE_USER@$REMOTE_HOST 'cd $REMOTE_PATH && docker-compose logs -f'"
echo "  Stop Services: ssh $REMOTE_USER@$REMOTE_HOST 'cd $REMOTE_PATH && docker-compose down'"
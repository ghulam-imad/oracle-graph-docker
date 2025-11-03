#!/bin/bash
# Database setup script for Oracle Graph features

echo "Setting up Oracle Database for Graph features..."

# Wait for database to be ready
while ! sqlplus -s / as sysdba <<< "SELECT 1 FROM DUAL;" > /dev/null 2>&1; do
    echo "Waiting for database to be ready..."
    sleep 10
done

echo "Database is ready. Configuring Graph features..."

# Connect to database and set up Graph features
sqlplus / as sysdba <<EOF
-- Set container to PDB
ALTER SESSION SET CONTAINER = ORCLPDB1;

-- Enable required features
ALTER SYSTEM SET java_jit_enabled = TRUE SCOPE = BOTH;
ALTER SYSTEM SET "_allow_insert_with_update_check" = TRUE SCOPE = BOTH;

-- Create Graph-related directories
!mkdir -p /opt/oracle/graph/data
!mkdir -p /opt/oracle/graph/work

-- Configure memory parameters for Graph operations
ALTER SYSTEM SET pga_aggregate_target = 2G SCOPE = BOTH;
ALTER SYSTEM SET sga_target = 4G SCOPE = BOTH;

-- Enable parallel query for Graph operations
ALTER SYSTEM SET parallel_max_servers = 20 SCOPE = BOTH;

EXIT;
EOF

echo "Graph database setup completed!"
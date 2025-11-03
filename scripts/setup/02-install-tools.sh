#!/bin/bash
# Install additional Graph components and tools

echo "Installing Graph development tools..."

# Install Python libraries for Graph development
pip3 install --user \
    oracledb \
    networkx \
    matplotlib \
    pandas \
    jupyter \
    plotly

# Create Graph configuration files
cat > /opt/oracle/graph/config/pgx.conf <<EOF
{
  "graph_server": {
    "host": "0.0.0.0",
    "port": 7007,
    "enable_tls": false
  },
  "database": {
    "url": "jdbc:oracle:thin:@localhost:1521/ORCLPDB1",
    "username": "graphuser",
    "password": "GraphPass123!"
  },
  "memory": {
    "heap_size": "2G",
    "max_memory": "4G"
  },
  "logging": {
    "level": "INFO",
    "file": "/opt/oracle/graph/logs/pgx.log"
  }
}
EOF

echo "Graph tools installation completed!"
#!/bin/bash
# Test client connections to Oracle Graph Database on remote server

set -e

SERVER="devlab.reka-wawasan.com"
DB_PORT="1521"
EM_PORT="5500"
GRAPH_PORT="7007"

echo "=== Testing Oracle Graph Database Connections ==="
echo "Target Server: $SERVER"
echo ""

# Test network connectivity
echo "Testing network connectivity..."

# Test Database port
echo -n "Database port ($DB_PORT): "
if timeout 5 bash -c "</dev/tcp/$SERVER/$DB_PORT" 2>/dev/null; then
    echo "✓ Reachable"
else
    echo "✗ Not reachable"
fi

# Test Enterprise Manager port
echo -n "Enterprise Manager port ($EM_PORT): "
if timeout 5 bash -c "</dev/tcp/$SERVER/$EM_PORT" 2>/dev/null; then
    echo "✓ Reachable"
else
    echo "✗ Not reachable"
fi

# Test Graph Server port
echo -n "Graph Server port ($GRAPH_PORT): "
if timeout 5 bash -c "</dev/tcp/$SERVER/$GRAPH_PORT" 2>/dev/null; then
    echo "✓ Reachable"
else
    echo "✗ Not reachable"
fi

echo ""

# Test HTTP endpoints
echo "Testing HTTP endpoints..."

# Test Graph Server REST API
echo -n "Graph Server REST API: "
if command -v curl &> /dev/null; then
    if curl -s --connect-timeout 5 "http://$SERVER:$GRAPH_PORT" > /dev/null 2>&1; then
        echo "✓ Responding"
    else
        echo "✗ Not responding"
    fi
else
    echo "curl not available for testing"
fi

# Test Enterprise Manager (HTTPS)
echo -n "Enterprise Manager (HTTPS): "
if command -v curl &> /dev/null; then
    if curl -s -k --connect-timeout 5 "https://$SERVER:$EM_PORT" > /dev/null 2>&1; then
        echo "✓ Responding"
    else
        echo "✗ Not responding"
    fi
else
    echo "curl not available for testing"
fi

echo ""

# Test database connection if sqlplus is available
if command -v sqlplus &> /dev/null; then
    echo "Testing database connection with SQLPlus..."
    
    # Test system connection
    echo "Testing system connection..."
    if echo "SELECT 'Connection successful' FROM DUAL;" | sqlplus -s sys/Oracle123!@$SERVER:$DB_PORT/ORCL as sysdba 2>/dev/null | grep -q "Connection successful"; then
        echo "✓ System connection successful"
    else
        echo "✗ System connection failed"
    fi
    
    # Test graph user connection
    echo "Testing graph user connection..."
    if echo "SELECT 'Graph user connected' FROM DUAL;" | sqlplus -s graphuser/GraphPass123!@$SERVER:$DB_PORT/ORCLPDB1 2>/dev/null | grep -q "Graph user connected"; then
        echo "✓ Graph user connection successful"
        
        # Test sample graph data
        echo "Testing sample graph data..."
        GRAPH_TEST=$(echo "SELECT COUNT(*) FROM vertices;" | sqlplus -s graphuser/GraphPass123!@$SERVER:$DB_PORT/ORCLPDB1 2>/dev/null | grep -E '^[0-9]+$' | head -1)
        if [ ! -z "$GRAPH_TEST" ] && [ "$GRAPH_TEST" -gt 0 ]; then
            echo "✓ Sample graph data found ($GRAPH_TEST vertices)"
        else
            echo "✗ No sample graph data found"
        fi
    else
        echo "✗ Graph user connection failed"
    fi
else
    echo "SQLPlus not available for database testing"
    echo "To test database connection, install Oracle Instant Client and SQLPlus"
fi

echo ""
echo "=== Connection Summary ==="
echo "Database URL: $SERVER:$DB_PORT/ORCLPDB1"
echo "Graph User: graphuser / GraphPass123!"
echo "Enterprise Manager: https://$SERVER:$EM_PORT/em"
echo "Graph Server: http://$SERVER:$GRAPH_PORT"
echo ""
echo "Sample connection commands:"
echo "  sqlplus: sqlplus graphuser/GraphPass123!@$SERVER:$DB_PORT/ORCLPDB1"
echo "  JDBC: jdbc:oracle:thin:@$SERVER:$DB_PORT/ORCLPDB1"
echo ""

# Test Graph Server API if available
if command -v curl &> /dev/null && timeout 5 bash -c "</dev/tcp/$SERVER/$GRAPH_PORT" 2>/dev/null; then
    echo "Testing Graph Server API endpoints..."
    
    # Test health endpoint
    echo -n "Health endpoint: "
    if curl -s --connect-timeout 5 "http://$SERVER:$GRAPH_PORT/health" > /dev/null 2>&1; then
        echo "✓ Available"
    else
        echo "✗ Not available"
    fi
    
    # Test version endpoint
    echo -n "Version endpoint: "
    if curl -s --connect-timeout 5 "http://$SERVER:$GRAPH_PORT/version" > /dev/null 2>&1; then
        echo "✓ Available"
    else
        echo "✗ Not available"
    fi
fi
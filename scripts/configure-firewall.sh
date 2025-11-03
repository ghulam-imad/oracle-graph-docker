#!/bin/bash
# Firewall configuration for Oracle Graph Database on remote server

echo "=== Configuring Firewall for Oracle Graph Database ==="

# Check if UFW is installed and active
if command -v ufw &> /dev/null; then
    echo "Configuring UFW firewall..."
    
    # Allow SSH (ensure we don't lock ourselves out)
    sudo ufw allow ssh
    
    # Allow Oracle Database port
    sudo ufw allow 1521/tcp comment 'Oracle Database'
    
    # Allow Enterprise Manager port
    sudo ufw allow 5500/tcp comment 'Oracle Enterprise Manager'
    
    # Allow Graph Server port
    sudo ufw allow 7007/tcp comment 'Oracle Graph Server'
    
    # Show status
    sudo ufw status numbered
    
    echo "✓ UFW firewall configured"

# Check if firewalld is installed and active
elif command -v firewall-cmd &> /dev/null && systemctl is-active --quiet firewalld; then
    echo "Configuring firewalld..."
    
    # Allow Oracle Database port
    sudo firewall-cmd --permanent --add-port=1521/tcp
    sudo firewall-cmd --permanent --add-port=5500/tcp
    sudo firewall-cmd --permanent --add-port=7007/tcp
    
    # Add rich rules with descriptions
    sudo firewall-cmd --permanent --add-rich-rule='rule port port="1521" protocol="tcp" accept'
    sudo firewall-cmd --permanent --add-rich-rule='rule port port="5500" protocol="tcp" accept'
    sudo firewall-cmd --permanent --add-rich-rule='rule port port="7007" protocol="tcp" accept'
    
    # Reload firewall
    sudo firewall-cmd --reload
    
    # Show status
    sudo firewall-cmd --list-all
    
    echo "✓ firewalld configured"

# Check if iptables is available
elif command -v iptables &> /dev/null; then
    echo "Configuring iptables..."
    
    # Allow Oracle Database port
    sudo iptables -A INPUT -p tcp --dport 1521 -j ACCEPT
    sudo iptables -A INPUT -p tcp --dport 5500 -j ACCEPT
    sudo iptables -A INPUT -p tcp --dport 7007 -j ACCEPT
    
    # Save rules (this varies by distribution)
    if command -v iptables-save &> /dev/null; then
        sudo iptables-save > /etc/iptables/rules.v4 2>/dev/null || true
    fi
    
    echo "✓ iptables configured"

else
    echo "No firewall detected or not active. Manual configuration may be required."
    echo "Required ports: 1521 (Oracle DB), 5500 (Enterprise Manager), 7007 (Graph Server)"
fi

echo ""
echo "=== Port Configuration Summary ==="
echo "Port 1521: Oracle Database"
echo "Port 5500: Oracle Enterprise Manager (HTTPS)"
echo "Port 7007: Oracle Graph Server (HTTP)"
echo ""
echo "External Access URLs:"
echo "  Database: devlab.reka-wawasan.com:1521/ORCLPDB1"
echo "  Enterprise Manager: https://devlab.reka-wawasan.com:5500/em"
echo "  Graph Server: http://devlab.reka-wawasan.com:7007"
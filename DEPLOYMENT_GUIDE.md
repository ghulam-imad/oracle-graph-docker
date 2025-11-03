# Quick Deployment Guide for devlab.reka-wawasan.com

## Prerequisites

1. **SSH Access**: Ensure you have SSH key authentication set up for `reka@devlab.reka-wawasan.com`
2. **Local Machine**: Docker and Docker Compose installed (for building/testing locally if needed)

## Step-by-Step Deployment

### 1. Test SSH Connection
```bash
ssh reka@devlab.reka-wawasan.com echo "Connection successful"
```

### 2. Deploy to Remote Server
```bash
./remote-deploy.sh
```

This will:
- Copy all project files to `/home/reka/oracle-graph/`
- Install Docker and Docker Compose if not present
- Configure the Oracle Graph Database
- Start all services

### 3. Configure Firewall (if needed)
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && ./scripts/configure-firewall.sh'
```

### 4. Test the Deployment
```bash
./test-connection.sh
```

## Verification Steps

### Check Services are Running
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose ps'
```

Expected output:
```
       Name                     Command               State                    Ports                  
----------------------------------------------------------------------------------------------------
oracle-graph-db     /bin/sh -c exec $ORACLE_B ...   Up      0.0.0.0:1521->1521/tcp,:::1521->1521/tcp,
                                                             0.0.0.0:5500->5500/tcp,:::5500->5500/tcp,
                                                             0.0.0.0:7007->7007/tcp,:::7007->7007/tcp
```

### Test Database Connection
```bash
# If you have SQLPlus installed locally
sqlplus graphuser/GraphPass123!@devlab.reka-wawasan.com:1521/ORCLPDB1

# Or from the remote server
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker exec -it oracle-graph-db sqlplus graphuser/GraphPass123!@ORCLPDB1'
```

### Test Graph Server API
```bash
curl http://devlab.reka-wawasan.com:7007/health
```

### Access Enterprise Manager
Open in browser: `https://devlab.reka-wawasan.com:5500/em`
- Username: `sys`
- Password: `Oracle123!`
- Connect as: `SYSDBA`

## Connection Details

| Service | URL | Credentials |
|---------|-----|-------------|
| Database | `devlab.reka-wawasan.com:1521/ORCLPDB1` | `graphuser/GraphPass123!` |
| Enterprise Manager | `https://devlab.reka-wawasan.com:5500/em` | `sys/Oracle123!` (as SYSDBA) |
| Graph Server | `http://devlab.reka-wawasan.com:7007` | REST API |

## Troubleshooting

### If deployment fails:
1. Check SSH connection: `ssh reka@devlab.reka-wawasan.com`
2. Check server resources: `ssh reka@devlab.reka-wawasan.com 'free -h && df -h'`
3. Check Docker status: `ssh reka@devlab.reka-wawasan.com 'sudo systemctl status docker'`

### If services don't start:
1. Check logs: `ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose logs'`
2. Restart services: `ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose restart'`

### If ports are not accessible:
1. Check firewall: `ssh reka@devlab.reka-wawasan.com 'sudo ufw status'`
2. Configure firewall: `ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && ./scripts/configure-firewall.sh'`

## Production Notes

1. **Security**: Change default passwords in production
2. **Backup**: Set up regular backups of `/opt/oracle/oradata`
3. **Monitoring**: Consider adding monitoring for database and services
4. **SSL**: Configure SSL certificates for production use
5. **Resources**: Monitor memory and disk usage regularly

## File Locations on Remote Server

- **Project Directory**: `/home/reka/oracle-graph/`
- **Database Data**: Docker volume `oracle-data`
- **Configuration**: `/home/reka/oracle-graph/config/`
- **Logs**: Docker logs via `docker-compose logs`
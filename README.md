# Oracle Graph Docker Environment

This Docker setup provides Oracle Database 23c (closest to 24c) with Oracle Graph features enabled, configured for deployment on `devlab.reka-wawasan.com`.

## Remote Deployment

### Prerequisites
- SSH access to `reka@devlab.reka-wawasan.com`
- SSH key authentication configured
- Target server with at least 8GB RAM and 50GB disk space

### Quick Remote Deployment

1. **Deploy to remote server:**
   ```bash
   ./remote-deploy.sh
   ```

   This script will:
   - Copy all files to the remote server
   - Install Docker and Docker Compose if needed
   - Configure and start the Oracle Graph Database
   - Set up firewall rules

2. **Test the deployment:**
   ```bash
   ./test-connection.sh
   ```

## Local Development

1. **Build and start the containers:**
   ```bash
   docker-compose up -d
   ```

2. **Check container status:**
   ```bash
   docker-compose ps
   ```

3. **View logs:**
   ```bash
   docker-compose logs -f oracle-db
   ```

## Connection Details

### Remote Server (devlab.reka-wawasan.com)
- **Host:** devlab.reka-wawasan.com
- **Port:** 1521
- **SID:** ORCL
- **PDB:** ORCLPDB1
- **System Password:** Oracle123!

### Local Development
- **Host:** localhost
- **Port:** 1521
- **SID:** ORCL
- **PDB:** ORCLPDB1
- **System Password:** Oracle123!

### Graph User
- **Username:** graphuser
- **Password:** GraphPass123!

### Graph Server
- **Remote URL:** http://devlab.reka-wawasan.com:7007
- **Local URL:** http://localhost:7007
- **REST API:** Available for Graph operations

### Enterprise Manager
- **Remote URL:** https://devlab.reka-wawasan.com:5500/em
- **Local URL:** https://localhost:5500/em
- **Username:** sys (as sysdba)
- **Password:** Oracle123!

## Features Included

- Oracle Database 23c with Graph capabilities
- Oracle Graph Server (PGX)
- Sample graph schema with vertices and edges
- Graph development tools (Python libraries)
- Persistent data storage
- Automatic Graph feature initialization

## Sample Graph Schema

The setup includes a sample graph with:
- **Vertices:** Person and Company nodes
- **Edges:** KNOWS and WORKS_FOR relationships
- **Properties:** JSON-based node and edge attributes

## Development

### Connect to Remote Database
```bash
sqlplus graphuser/GraphPass123!@devlab.reka-wawasan.com:1521/ORCLPDB1
```

### Connect to Local Database
```bash
docker exec -it oracle-graph-db sqlplus graphuser/GraphPass123!@ORCLPDB1
```

### Access Remote Container
```bash
ssh reka@devlab.reka-wawasan.com
cd /home/reka/oracle-graph
docker exec -it oracle-graph-db bash
```

### Access Local Container
```bash
docker exec -it oracle-graph-db bash
```

### Graph Queries (SQL)
```sql
-- Find all people
SELECT * FROM graphuser.vertices WHERE label = 'Person';

-- Find relationships
SELECT v1.properties as person, e.label as relationship, v2.properties as target
FROM graphuser.vertices v1
JOIN graphuser.edges e ON v1.id = e.source_id
JOIN graphuser.vertices v2 ON e.target_id = v2.id;
```

## Remote Management

### Check Status
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose ps'
```

### View Logs
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose logs -f'
```

### Stop Services
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose down'
```

### Start Services
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose up -d'
```

### Configure Firewall
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && ./scripts/configure-firewall.sh'
```

## Troubleshooting

### Remote Database not starting
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose logs oracle-db'
```

### Local Database not starting
```bash
docker-compose logs oracle-db
```

### Test Remote Connection
```bash
./test-connection.sh
```

### Reset Remote Everything
```bash
ssh reka@devlab.reka-wawasan.com 'cd /home/reka/oracle-graph && docker-compose down -v && docker-compose up -d'
```

### Reset Local Everything
```bash
docker-compose down -v
docker-compose up -d
```

### Check Remote Graph Server status
```bash
curl -s http://devlab.reka-wawasan.com:7007/health
```

### Check Local Graph Server status
```bash
docker exec -it oracle-graph-db curl -s http://localhost:7007/health
```

## Production Considerations

1. **Change default passwords** in production
2. **Configure proper backup strategy** for `/opt/oracle/oradata`
3. **Set up monitoring** for database and Graph Server
4. **Configure SSL/TLS** for secure connections
5. **Adjust memory settings** based on workload requirements

## File Structure

```
oracle_graph/
├── docker-compose.yml          # Main orchestration file
├── Dockerfile                  # Custom Oracle image with Graph
├── scripts/
│   ├── install-graph-server.sh # Graph Server installation
│   ├── setup/                  # Database setup scripts
│   │   ├── 01-setup-graph.sh   # Graph feature configuration
│   │   └── 02-install-tools.sh # Development tools
│   └── startup/                # Container startup scripts
│       └── 01-start-graph-server.sh
├── config/
│   └── graph/                  # Graph configuration files
│       ├── pgx.conf           # PGX server configuration
│       └── graph-env.sh       # Environment variables
└── README.md                  # This file
```
# Oracle Graph Environment Variables

# Oracle Database Configuration
export ORACLE_HOME=/opt/oracle/product/23c/dbhome_1
export ORACLE_SID=ORCL
export ORACLE_BASE=/opt/oracle
export PDB_NAME=ORCLPDB1

# Graph Server Configuration
export PGX_HOME=/opt/oracle/graph
export PGX_CONFIG_FILE=/opt/oracle/graph/config/pgx.conf
export GRAPH_SERVER_PORT=7007

# Java Configuration for Graph Server
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk
export JAVA_OPTS="-Xmx4g -Xms2g -XX:+UseG1GC"

# Python Path for Graph development
export PYTHONPATH=$PYTHONPATH:/opt/oracle/graph/python

# Add Graph binaries to PATH
export PATH=$PATH:$PGX_HOME/bin:$JAVA_HOME/bin
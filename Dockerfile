# Use Oracle Database 23c Free as base (closest available to 24c)
# Oracle Database 24c is not yet available in official Docker images
# This will use 23c with Graph features enabled
FROM container-registry.oracle.com/database/free:latest

# Set environment variables
ENV ORACLE_SID=ORCL \
    ORACLE_PDB=ORCLPDB1 \
    ORACLE_PWD=Oracle123! \
    ORACLE_EDITION=enterprise \
    ORACLE_CHARACTERSET=AL32UTF8

# Switch to root to install additional packages
USER root

# Install required packages for Graph Server
RUN microdnf update -y && \
    microdnf install -y \
    curl \
    wget \
    unzip \
    java-11-openjdk \
    python3 \
    python3-pip && \
    microdnf clean all

# Create directories for Graph Server
RUN mkdir -p /opt/oracle/graph/bin \
             /opt/oracle/graph/config \
             /opt/oracle/graph/logs \
             /opt/oracle/scripts/graph

# Download and install Graph Server (simulated - replace with actual download)
# Note: Actual Graph Server binaries would need to be downloaded from Oracle
COPY scripts/install-graph-server.sh /opt/oracle/scripts/
RUN chmod +x /opt/oracle/scripts/install-graph-server.sh

# Copy configuration files
COPY config/graph/ /opt/oracle/graph/config/
COPY scripts/setup/ /opt/oracle/scripts/setup/
COPY scripts/startup/ /opt/oracle/scripts/startup/

# Set permissions
RUN chown -R oracle:oinstall /opt/oracle/graph && \
    chown -R oracle:oinstall /opt/oracle/scripts && \
    chmod +x /opt/oracle/scripts/setup/*.sh && \
    chmod +x /opt/oracle/scripts/startup/*.sh

# Switch back to oracle user
USER oracle

# Expose additional ports for Graph Server
EXPOSE 1521 5500 7007

# The base image already has the correct ENTRYPOINT
# Our custom scripts will be executed via the setup and startup directories
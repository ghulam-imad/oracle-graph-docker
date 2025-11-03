#!/bin/bash
# Graph Server Installation Script
# This script installs Oracle Graph Server components

echo "Installing Oracle Graph Server..."

# Create graph user and schema
sqlplus / as sysdba <<EOF
-- Connect to PDB
ALTER SESSION SET CONTAINER = ORCLPDB1;

-- Create tablespace for Graph data
CREATE TABLESPACE GRAPH_TBS
DATAFILE '/opt/oracle/oradata/ORCL/ORCLPDB1/graph_tbs01.dbf'
SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Create Graph user
CREATE USER graphuser IDENTIFIED BY GraphPass123!
DEFAULT TABLESPACE GRAPH_TBS
QUOTA UNLIMITED ON GRAPH_TBS;

-- Grant necessary privileges
GRANT CONNECT, RESOURCE TO graphuser;
GRANT CREATE SESSION TO graphuser;
GRANT CREATE TABLE TO graphuser;
GRANT CREATE VIEW TO graphuser;
GRANT CREATE PROCEDURE TO graphuser;

-- Grant Graph-specific privileges
GRANT GRAPH_DEVELOPER TO graphuser;
GRANT PGX_SESSION_NEW_GRAPH TO graphuser;
GRANT PGX_SESSION_READ_MODEL TO graphuser;
GRANT PGX_SESSION_MODIFY_MODEL TO graphuser;

-- Enable Graph features
BEGIN
  -- Enable Oracle Graph in the database
  EXECUTE IMMEDIATE 'ALTER DATABASE ENABLE GRAPH';
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Graph may already be enabled or not available in this version');
END;
/

-- Create sample graph schema
CREATE TABLE graphuser.vertices (
    id NUMBER PRIMARY KEY,
    label VARCHAR2(100),
    properties CLOB CHECK (properties IS JSON)
);

CREATE TABLE graphuser.edges (
    id NUMBER PRIMARY KEY,
    source_id NUMBER,
    target_id NUMBER,
    label VARCHAR2(100),
    properties CLOB CHECK (properties IS JSON),
    FOREIGN KEY (source_id) REFERENCES graphuser.vertices(id),
    FOREIGN KEY (target_id) REFERENCES graphuser.vertices(id)
);

-- Insert sample data
INSERT INTO graphuser.vertices VALUES (1, 'Person', '{"name": "Alice", "age": 30}');
INSERT INTO graphuser.vertices VALUES (2, 'Person', '{"name": "Bob", "age": 25}');
INSERT INTO graphuser.vertices VALUES (3, 'Company', '{"name": "TechCorp", "industry": "Technology"}');

INSERT INTO graphuser.edges VALUES (1, 1, 2, 'KNOWS', '{"since": "2020"}');
INSERT INTO graphuser.edges VALUES (2, 1, 3, 'WORKS_FOR', '{"position": "Engineer"}');
INSERT INTO graphuser.edges VALUES (3, 2, 3, 'WORKS_FOR', '{"position": "Manager"}');

COMMIT;

EXIT;
EOF

echo "Graph Server installation completed!"
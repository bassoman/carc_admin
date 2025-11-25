#!/bin/bash
set -e

# Wait for OmniDB to be ready
echo "Waiting for OmniDB to initialize..."
sleep 10

# OmniDB database location
OMNIDB_DB="/etc/omnidb/omnidb.db"

# Check if connections already exist
CONNECTION_COUNT=$(sqlite3 $OMNIDB_DB "SELECT COUNT(*) FROM connections;" 2>/dev/null || echo "0")

if [ "$CONNECTION_COUNT" -eq "0" ]; then
    echo "Adding preconfigured MySQL connections to OmniDB..."
    
    # Add connections (adjust user_id as needed - default admin user is typically id 1)
    sqlite3 $OMNIDB_DB <<EOF
INSERT INTO connections (user_id, technology, server, port, service, user, password, alias)
VALUES 
(1, 'mysql', 'mysql', '3306', 'finance', 'carc_treasurer', 'secure123', 'Finance - Treasurer'),
(1, 'mysql', 'mysql', '3306', 'membership', 'carc_secretary', 'secure456', 'Membership - Secretary'),
(1, 'mysql', 'mysql', '3306', 'events', 'carc_events_manager', 'secure789', 'Events - Manager'),
(1, 'mysql', 'mysql', '3306', 'finance', 'carc_auditor', 'readonly999', 'Auditor - Read Only');
EOF
    
    echo "Connections added successfully!"
else
    echo "Connections already exist, skipping initialization."
fi

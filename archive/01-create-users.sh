#!/bin/bash
set -e

# Wait for MySQL to be ready
until mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" -e "SELECT 1" &> /dev/null; do
  echo "Waiting for MySQL to be ready..."
  sleep 2
done

# Create schemas
mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" <<-EOSQL
    CREATE DATABASE IF NOT EXISTS finance;
    CREATE DATABASE IF NOT EXISTS membership;
    CREATE DATABASE IF NOT EXISTS events;

    -- Directus admin user (full access to membership schema)
    CREATE USER IF NOT EXISTS 'directus'@'%' IDENTIFIED BY 'directus_pass';
    GRANT ALL PRIVILEGES ON membership.* TO 'directus'@'%';
    GRANT SELECT ON finance.* TO 'directus'@'%';
    GRANT SELECT ON events.* TO 'directus'@'%';

    -- Treasurer role
    CREATE USER IF NOT EXISTS '${TREASURER_USER}'@'%' IDENTIFIED BY '${TREASURER_PASS}';
    GRANT SELECT, INSERT, UPDATE, DELETE ON membership.* TO '${TREASURER_USER}'@'%';
    GRANT SELECT, INSERT, UPDATE, DELETE ON finance.* TO '${TREASURER_USER}'@'%';

    -- Secretary role
    CREATE USER IF NOT EXISTS '${SECRETARY_USER}'@'%' IDENTIFIED BY '${SECRETARY_PASS}';
    GRANT SELECT, INSERT, UPDATE ON membership.* TO '${SECRETARY_USER}'@'%';

    -- Events manager role
    CREATE USER IF NOT EXISTS '${EVENTS_USER}'@'%' IDENTIFIED BY '${EVENTS_PASS}';
    GRANT SELECT ON membership.* TO '${EVENTS_USER}'@'%';
    GRANT SELECT ON finance.* TO '${EVENTS_USER}'@'%';
    GRANT SELECT, INSERT, UPDATE, DELETE ON events.* TO '${EVENTS_USER}'@'%';

    -- Auditor role
    CREATE USER IF NOT EXISTS '${AUDITOR_USER}'@'%' IDENTIFIED BY '${AUDITOR_PASS}';
    GRANT SELECT ON finance.* TO '${AUDITOR_USER}'@'%';
    GRANT SELECT ON membership.* TO '${AUDITOR_USER}'@'%';
    GRANT SELECT ON events.* TO '${AUDITOR_USER}'@'%';

    FLUSH PRIVILEGES;
EOSQL

echo "Users and databases created successfully"

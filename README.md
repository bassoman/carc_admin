# CARC Admin Database System

Amateur radio club administration system with MySQL database and OmniDB web interface.

## Services

- **MySQL Database**: Port 33066 (host) / 3306 (internal)
- **OmniDB Web Interface**: http://localhost:8000

## Starting the System

```bash
docker-compose up -d
```

## Stopping the System

```bash
docker-compose down
```

## Reset Database (WARNING: Deletes all data)

```bash
docker-compose down -v
docker-compose up -d
```

## Database Schemas

### Membership Schema
- `addresses` - Physical addresses (supports multiple operators per address)
- `members` - Individual amateur radio operators with call signs
- `emergency_contacts` - Emergency contact information

### Finance Schema
- `funds` - Fund categories (General, Repeater, Digipeater, EOC)
- `transaction_types` - Types of transactions (Dues, Donations, Expenses)
- `transactions` - Financial transaction ledger
- `budget` - Budget planning by fund and fiscal year

## Connecting to OmniDB

1. Open http://localhost:8000 in your browser
2. Log in with default OmniDB credentials
3. Click "New Connection" (+) icon
4. Use these settings for each role:

### Treasurer Connection
- **Technology**: MySQL
- **Server**: `mysql`
- **Port**: `3306`
- **Database**: `finance`
- **User**: `carc_treasurer`
- **Password**: `secure123`

### Secretary Connection
- **Technology**: MySQL
- **Server**: `mysql`
- **Port**: `3306`
- **Database**: `membership`
- **User**: `carc_secretary`
- **Password**: `secure456`

### Events Manager Connection
- **Technology**: MySQL
- **Server**: `mysql`
- **Port**: `3306`
- **Database**: `events`
- **User**: `carc_events_manager`
- **Password**: `secure789`

### Auditor Connection (Read-Only)
- **Technology**: MySQL
- **Server**: `mysql`
- **Port**: `3306`
- **Database**: `finance` (or `membership` or `events`)
- **User**: `carc_auditor`
- **Password**: `readonly999`

## Connecting from Host Machine

Use port **33066** when connecting from your host machine (outside Docker):

```bash
mysql -h localhost -P 33066 -u carc_treasurer -psecure123 finance
```

## User Permissions

- **Treasurer**: Full access to membership and finance schemas
- **Secretary**: Read/write access to membership schema
- **Events Manager**: Read-only access to membership/finance, full access to events
- **Auditor**: Read-only access to all schemas

## Environment Variables

Edit `.env` file to change passwords and usernames:

```
MYSQL_ROOT_PASSWORD=supersecret
TREASURER_USER=carc_treasurer
TREASURER_PASS=secure123
SECRETARY_USER=carc_secretary
SECRETARY_PASS=secure456
EVENTS_USER=carc_events_manager
EVENTS_PASS=secure789
AUDITOR_USER=carc_auditor
AUDITOR_PASS=readonly999
```

After changing `.env`, restart with fresh volumes:
```bash
docker-compose down -v
docker-compose up -d
```

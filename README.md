# CARC Admin Database System

Amateur radio club administration system with MySQL database and Directus web interface.

## Services

- **MySQL Database**: Port 33066 (host) / 3306 (internal)
- **Directus Admin Interface**: http://localhost:8055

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

## First Time Setup

1. Start the services: `docker-compose up -d`
2. Wait about 30 seconds for Directus to initialize
3. Open http://localhost:8055
4. Log in with:
   - **Email**: `admin@example.com`
   - **Password**: `AdminPass123!`
   - may be bassoman@gmail.com qz..
5. Directus will automatically detect your database tables

## Database Schemas

### Membership Schema
- `addresses` - Physical addresses (supports multiple operators per address)
- `members` - Individual amateur radio operators with call signs
- `emergency_contacts` - Emergency contact information
- Views: `member_addresses`, `households`

### Finance Schema
- `funds` - Fund categories (General, Repeater, Digipeater, EOC)
- `transaction_types` - Types of transactions (Dues, Donations, Expenses)
- `transactions` - Financial transaction ledger
- `budget` - Budget planning by fund and fiscal year
- Views: `member_payment_history`, `fund_balances`, `member_dues_status`, `annual_summary`, `monthly_summary`

## Using Directus

### Accessing Collections (Tables)
1. Click **Content** in the sidebar
2. Select any collection (table) to view/edit data
3. Click **+** to add new records
4. Use filters and search to find specific data

### Creating User Roles
1. Go to **Settings** → **Roles & Permissions**
2. Create roles for: Treasurer, Secretary, Events Manager, Auditor
3. Configure permissions per collection

### Sample Role Permissions:
- **Treasurer**: Full access to `membership` and `finance` collections
- **Secretary**: Read/write access to `membership` collections
- **Events Manager**: Read-only on `membership`, full access to `events`
- **Auditor**: Read-only access to all collections

### Creating Forms and Layouts
1. Go to any collection
2. Click the **layout icon** (top right) to choose display format
3. Click **Settings** → **Data Model** to customize fields
4. Add field descriptions, validation rules, and display options

## Connecting from Host Machine

Use port **33066** when connecting from your host machine (outside Docker):

```bash
mysql -h localhost -P 33066 -u carc_treasurer -psecure123 membership
```

## MySQL User Permissions

- **Treasurer** (`carc_treasurer`): Full access to membership and finance schemas
- **Secretary** (`carc_secretary`): Read/write access to membership schema
- **Events Manager** (`carc_events_manager`): Read-only to membership/finance, full access to events
- **Auditor** (`carc_auditor`): Read-only access to all schemas

## Environment Variables

Edit `.env` file to change passwords and usernames:

```
MYSQL_ROOT_PASSWORD=supersecret
TREASURER_USER=carc_treasurer
TREASURER_PASS=secure123

DIRECTUS_ADMIN_EMAIL=admin@carc.local
DIRECTUS_ADMIN_PASSWORD=AdminPass123!
DIRECTUS_KEY=255d861b-5ea1-5996-9aa3-922530ec40b1
DIRECTUS_SECRET=6116487b-cda1-52c2-b5b5-c8022c45e263
```

**Important**: Change `DIRECTUS_KEY` and `DIRECTUS_SECRET` to random UUIDs for production use.

After changing `.env`, restart with fresh volumes:
```bash
docker-compose down -v
docker-compose up -d
```

## Backup and Restore

### Backup Database
```bash
docker exec carc_mysql_db mysqldump -u root -psupersecret --all-databases > backup.sql
```

### Restore Database
```bash
docker exec -i carc_mysql_db mysql -u root -psupersecret < backup.sql
```

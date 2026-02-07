# Database Safety Rules

## Shared PostgreSQL Host

`your-db-host.postgres.database.azure.com:5432`

## Project-Database Mapping

| Project | Database | DB User | Key Vault Secret |
|---------|----------|---------|------------------|
| Project Alpha | `alpha_db` | `alpha_app_user` | `Alpha-DbConnectionString` |
| Project Beta | `beta_db` | `beta_app_user` | `Beta-DbConnectionString` |
| Project Gamma | `gamma_db` | `gamma_app_user` | `Gamma-DbConnectionString` |

## Pre-Query Checklist (MANDATORY)

Before ANY database operation:
1. `pwd` - verify you are in the correct project directory
2. Verify connection string matches project (Key Vault, not hardcoded)
3. Query actual schema before writing SQL:

```sql
-- Step 1: Check columns exist
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = '<table>';

-- Step 2: Understand data shape
SELECT * FROM <table> LIMIT 5;

-- Step 3: Check cardinality (1 row per entity vs time-series?)
SELECT COUNT(*) FROM <table>;
```

## Hard Rules

- **NEVER** cross-database queries - each project has isolated DB user
- **NEVER** hardcode connection strings - use Key Vault references
- **NEVER** assume a column exists because a plan mentions it
- **NEVER** assume table shape without checking (lookup vs time-series)
- **NEVER** run destructive queries without WHERE verification
- **NEVER** modify schema on databases you don't own

## Safe Connection Pattern

```python
# GOOD: From environment / Key Vault
conn_string = os.environ.get("DATABASE_URL")
secret = keyvault_client.get_secret("ProjectName-DbConnectionString")

# BAD: Hardcoded or cross-project
conn_string = "postgresql://user:pass@host/db"  # NEVER
```

## Migration Safety

```bash
pwd                          # Verify directory
alembic current              # Check state
alembic upgrade head --sql   # Review SQL first
alembic upgrade head         # Apply
```

## Lesson: Schema-First Development

Origin: Jan 2026 -- 3 algorithms broke querying nonexistent columns in a production analytics system. One schema query before writing code prevents entire categories of silent failures.

## DDL vs DML Permissions

- App users (`*_app_user`) have DML only (SELECT, INSERT, UPDATE, DELETE)
- DDL operations (CREATE TABLE, ALTER, migrations) require admin user
- `az functionapp function list` returns 0 for consumption plan apps -- use health endpoint instead
- After deploy touching `shared/`: verify function count > 0 via health endpoint

## Cross-Project Data Safety

- NEVER export/copy data between project databases
- Each project has isolated DB user -- cross-database queries will fail silently
- Check `pwd` matches project before ANY database operation

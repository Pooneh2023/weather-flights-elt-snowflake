# Learnings: moving from PostgreSQL to Snowflake

Things that behaved differently from PostgreSQL while building this pipeline, and how the project handles them.

| Topic | PostgreSQL | Snowflake | What I did |
|---|---|---|---|
| `NUMERIC` without precision | keeps decimals | `NUMBER(38,0)`: 9.8 silently becomes 10 | `FLOAT` or `NUMBER(p,s)` everywhere |
| Constraints (PK, UNIQUE, FK) | enforced | not enforced, only `NOT NULL` | data quality belongs in dbt tests |
| Several statements in one `execute()` | allowed | refused by default | one statement per call |
| `CREATE` / `DROP` inside a transaction | can roll back | committed immediately | structure changes kept outside transactional logic |
| JSON | `JSON` + `->>` + `JSON_ARRAY_ELEMENTS` | `VARIANT` + `:` + `LATERAL FLATTEN`; keys are case-sensitive | raw JSON stored as `VARIANT`, unpacked in dbt staging |
| Durations | `INTERVAL` type | no `INTERVAL` type | durations kept in minutes |
| Time `24:00` in the flights data | valid | invalid | `TRY_TO_TIME` returns `NULL` instead of failing the model |
| Schema switching | `search_path` | schema in the connection, or `USE SCHEMA` | schema set in the connection |
| Who can see a new table | its owner | invisible to admins unless the role is granted to `SYSADMIN` | `GRANT ROLE ... TO ROLE SYSADMIN` for every custom role |
| Login | user + password | password-only logins are being phased out | key-pair login for both service users |

## Setup errors worth knowing

| Error | Cause |
|---|---|
| `404 Not Found: ... .snowflakecomputing.com` | placeholder or wrong account identifier |
| `JWT token is invalid` | wrong user name (e.g. an email instead of the service user), or public key and private key don't match |
| `pkcs8: incorrect password` | wrong passphrase for an encrypted private key |
| `does not exist or not authorized` | a typo in a name, or a missing grant: Snowflake deliberately doesn't say which |
| `Library not loaded: libpq.5.dylib` (Mac) | `psycopg2` instead of `psycopg2-binary` |
| `Could not read private key file` | relative key path, notebook runs in another folder: use an absolute path |
| `dbt init`: `unexpected argument` | the dbt Fusion engine shadows dbt Core on the laptop |

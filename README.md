# Weather vs Flights: an ELT pipeline on Snowflake and dbt

An end-to-end analytics engineering project: weather data from a REST API and flight data from PostgreSQL are loaded into **Snowflake**, modelled with **dbt**, and served as analysis-ready tables for **Tableau**.

![Pipeline](images/pipeline.png)

## What it does

- **Extract + Load** with Python: daily and hourly weather for three US airport stations (JFK, MIA, LAX) from the Meteostat API, plus flights, airports and regions from PostgreSQL
- **Store** everything raw in Snowflake first: the API's JSON as it arrives in a `VARIANT` column, the flights tables 1:1
- **Transform** inside Snowflake with dbt: staging models unpack the JSON and cast types, prep models add calendar features, seasons and day parts, and convert flight times and distances
- **Secure by design**: two service users with key-pair login, one role to load and one role to transform (least privilege)

## Tech stack

| Layer | Tools |
|---|---|
| Extract + Load | Python, `requests`, `pandas`, SQLAlchemy, Snowflake Python connector |
| Warehouse | Snowflake (AWS, Frankfurt) |
| Transform | dbt (dbt platform), SQL with CTEs, Jinja |
| Version control | Git, GitHub |
| BI | Tableau |

## Snowflake design

| Object | Name | Purpose |
|---|---|---|
| Warehouse | `LEARNING_WH` | X-Small compute, suspends after 60 s idle |
| Schema | `ANALYTICS.RAW` | raw weather JSON as `VARIANT` |
| Schema | `ANALYTICS.FLIGHTS` | flights, airports, regions copied from PostgreSQL |
| Schema | `ANALYTICS.DBT_<NAME>` | everything dbt builds |
| Role + user | `LOADER` / `PIPELINE_USER` | writes raw data |
| Role + user | `TRANSFORMER` / `DBT_USER` | reads raw data, builds models |

Why keep the raw JSON? The free Meteostat plan has a monthly request limit. With the raw data stored, a modelling mistake is fixed by re-running SQL, not by calling the API again.

## Repository structure

```
├── extract_load/
│   ├── 01_meteostat_daily_to_snowflake.ipynb    # API → RAW.WEATHER_DAILY_RAW
│   ├── 02_meteostat_hourly_to_snowflake.ipynb   # API → RAW.WEATHER_HOURLY_RAW (month by month)
│   └── 03_flights_postgres_to_snowflake.ipynb   # PostgreSQL → FLIGHTS.* (in chunks, with row-count check)
├── snowflake/
│   └── setup.sql                                # warehouse, schemas, roles, service users
├── dbt/
│   ├── dbt_project.yml
│   └── models/
│       ├── staging/                             # 1:1 with sources: unpack JSON, cast types
│       ├── prep/                                # calendar features, seasons, clean flight times
│       └── mart/                                # stakeholder tables (in progress)
├── docs/
│   └── learnings.md                             # PostgreSQL vs Snowflake: pitfalls and fixes
├── images/
├── .env_example
└── requirements.txt
```

## How to run it

1. **Snowflake**: create two key pairs (one per service user), paste the public keys into `snowflake/setup.sql` and run it in Snowsight.

    ```bash
    openssl genrsa 2048 | openssl pkcs8 -topk8 -inform PEM -out rsa_key.p8 -nocrypt
    openssl rsa -in rsa_key.p8 -pubout -out rsa_key.pub
    ```

2. **Python**: install the requirements and fill in your `.env` from `.env_example`.

    ```bash
    python -m venv .venv && source .venv/bin/activate
    pip install -r requirements.txt
    ```

3. **Extract + Load**: run the three notebooks in `extract_load/`.
4. **Transform**: connect the `dbt/` folder to the dbt platform (Snowflake connection, key pair for `DBT_USER`, role `TRANSFORMER`) and run `dbt run`.

## Learnings

Moving this pipeline from PostgreSQL to Snowflake surfaced a few surprises, for example:

- `NUMERIC` without precision has **zero decimals** in Snowflake: 9.8 silently becomes 10
- `PRIMARY KEY` and `UNIQUE` are **not enforced**, so data quality belongs in dbt tests
- Snowflake has no `INTERVAL` type, and `24:00` is not a valid time

The full list, with setup errors and their causes, is in [docs/learnings.md](docs/learnings.md).

## Next steps

- [ ] Mart models: airport stats, route stats, daily airport stats joined with weather, weekly weather
- [ ] dbt tests (`unique`, `not_null`, `relationships`) and documentation
- [ ] Incremental loads instead of full reloads
- [ ] Scheduling (dbt job or an orchestrator)
- [ ] Tableau dashboard on the marts

## Author

**Pooneh Nezamabadi**, Data Engineering trainer and analytics engineer, Berlin  
[LinkedIn](https://www.linkedin.com/in/pooneh-nezamabadi/) · [GitHub](https://github.com/Pooneh2023)

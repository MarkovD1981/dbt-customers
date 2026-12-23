# dbt-customers

Домен клиентов: staging → core → mart.

## Витрины

- `mart_customer_segments` — RFM-сегментация клиентов
- `mart_customer_cohorts` — когорты клиентов по месяцам

## Быстрый старт (dev)

```bash
cd ~/work/dbt-customers
cp .env.example .env
make install
source .venv/bin/activate
make deps
make run
make test
DWH — из ~/work/infra, порт 5440.

Конвенции
stg_<source>_<entity> — staging

dim_<entity> — измерения

fact_<entity> — факты

mart_<domain>_<entity> — витрины

text

---

## Запуск

```bash
cd ~/work/dbt-customers

# 1. .env
cp .env.example .env

# 2. venv + зависимости
make install
source .venv/bin/activate

# 3. dbt deps
make deps

# 4. Дать права (если ещё нет)
cd ~/work/infra
docker compose -f docker-compose.dev.yaml exec -T postgres \
  psql -U postgres -d dwh -c "GRANT CREATE ON DATABASE dwh TO dbt_customers;"
docker compose -f docker-compose.dev.yaml exec -T postgres \
  psql -U postgres -d dwh -c "GRANT SELECT ON ALL TABLES IN SCHEMA raw TO dbt_customers;"

# 5. Запустить
cd ~/work/dbt-customers
make run
make test

.PHONY: help install deps run test build lint sqlfluff ruff clean

-include .env
export

DBT = $(PWD)/.venv/bin/dbt
TARGET ?= dev

help:
	@echo "make install   — создать venv и установить зависимости"
	@echo "make deps      — dbt deps"
	@echo "make run       — dbt run --target $(TARGET)"
	@echo "make test      — dbt test --target $(TARGET)"
	@echo "make build     — dbt build --target $(TARGET)"
	@echo "make lint      — sqlfluff + ruff"
	@echo "make clean     — удалить target/logs/dbt_packages"

install:
	python3 -m venv .venv
	.venv/bin/pip install --upgrade pip
	.venv/bin/pip install -r requirements-dev.txt

deps:
	cd dbt && $(DBT) deps --profiles-dir .

run:
	cd dbt && $(DBT) run --profiles-dir . --target $(TARGET)

test:
	cd dbt && $(DBT) test --profiles-dir . --target $(TARGET)

build:
	cd dbt && $(DBT) build --profiles-dir . --target $(TARGET)

sqlfluff:
	sqlfluff lint dbt/models

ruff:
	ruff check .

lint: sqlfluff ruff

clean:
	rm -rf dbt/target dbt/logs dbt/dbt_packages dbt/package-lock.yml

freshness:
	cd dbt && $(DBT) source freshness --profiles-dir . --target $(TARGET)

docs:
	cd dbt && $(DBT) docs generate --profiles-dir . --target $(TARGET)

docs-serve:
	cd dbt && $(DBT) docs serve --profiles-dir . --target $(TARGET) --port 8083

vault-run:
	@DBT_CUSTOMERS_PASSWORD=$$(docker compose -f ../infra/docker-compose.dev.yaml exec -T -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault vault kv get -field=password secret/dwh/dbt-customers) \
		cd dbt && $(DBT) run --profiles-dir . --target $(TARGET)

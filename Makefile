CLICKHOUSE_URI="clickhousedb://default:@clickhouse-1:8123/data_marts"
DB_NAME="ClickHouse"

.PHONY: up down add_clickhouse import_dashboards start_all run_ddl_dml

up:
	docker compose up --build -d

down:
	docker compose down -v

add_clickhouse:
	docker compose exec -T superset superset set-database-uri \
		--database-name $(DB_NAME) \
		--uri $(CLICKHOUSE_URI)

run_ddl_dml:
	docker compose exec -T clickhouse-1 clickhouse-client --multiquery --queries-file '/home/queries/DDL.sql'
	docker compose exec -T clickhouse-1 clickhouse-client --multiquery --queries-file '/home/queries/DML.sql'

import_dashboards:
	docker compose exec -T superset superset import-directory -o superset_home/dashboards_to_import

start_all: 
	$(MAKE) up
	@echo "Waiting for superset-db"
	@sleep 15
	@echo "Adding ClickHouse dbs"
	$(MAKE) add_clickhouse
	@echo "Creating tables and generating fake data"
	$(MAKE) run_ddl_dml
	@sleep 5
	@echo "Importing dashboards"
	$(MAKE) import_dashboards
	@echo "Done"
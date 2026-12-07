DB_NAME ?= hemes
DB_USER ?= postgres

.PHONY: install db-init backend frontend test

install:
	cd apps/backend && npm install
	cd apps/web-client && npm install

db-init:
	psql -U $(DB_USER) -tc "SELECT 1 FROM pg_database WHERE datname = '$(DB_NAME)'" | grep -q 1 || psql -U $(DB_USER) -c "CREATE DATABASE $(DB_NAME)"
	psql -U $(DB_USER) -d $(DB_NAME) -f database/migrations/001_create_users.sql

backend:
	cd apps/backend && npm start

frontend:
	cd apps/web-client && npm run dev

test:
	./tools/development/integration-test.sh

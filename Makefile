ENV ?= dev

COMPOSE_FILE = docker-compose.$(ENV).yml
COMPOSE = docker compose -f $(COMPOSE_FILE)

.PHONY: up restart down logs clean shell db redis api docs package

help:
	@$(info Usage: make [target] [ENV=dev|prod])
	@$(info )
	@$(info Targets:)
	@$(info - up       Start the environment (default: dev))
	@$(info - down     Stop the environment)
	@$(info - restart  Restart the backend service)
	@$(info - logs     Logs for all services)
	@$(info - clean    Destroy containers and data volumes)
	@$(info - shell    Open an interactive shell in the backend)
	@$(info - db       Open a psql session)
	@$(info - deploy   Build and deploy to production)
	@:

up:
	$(COMPOSE) up --build -d

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart backend

logs:
	$(COMPOSE) logs -f

clean:
	$(COMPOSE) down -v --remove-orphans

shell:
	$(COMPOSE) exec backend /bin/sh

db:
	$(COMPOSE) exec database sh -c 'psql -U $$POSTGRES_USER -d $$POSTGRES_DB'

redis:
	$(COMPOSE) exec redis sh -c 'REDISCLI_AUTH=$$REDIS_PASSWORD redis-cli'

api:
	$(COMPOSE) up backend --build -d

docs:
	cd server && go run github.com/swaggo/swag/cmd/swag@latest init

package:
	docker compose -f docker-compose.prod.yml build
	docker save -o app_release.tar app-backend:latest app-frontend:latest postgres:17-alpine


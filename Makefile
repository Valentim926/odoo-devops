# ============================================================
# 🛠️  Makefile - Odoo Dockerized Environment
# Author: Fernando Carvalho Valentim
# ============================================================

COMPOSE     = docker compose
PROJECT     = odoo-devops
ODOO_CTR    = odoo_app
DB_CTR      = odoo_postgres
NGINX_CTR   = odoo_nginx

.PHONY: help up down restart logs shell db-shell build pull clean status health ps

# ── Default target ───────────────────────────────────────────
help: ## 📖 Show this help message
	@echo ""
	@echo "  🚀 Odoo DevOps - Available Commands"
	@echo "  ======================================"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""

# ── Environment ──────────────────────────────────────────────
check-env: ## 🔍 Check if .env file exists
	@test -f .env || (echo "❌ .env file not found. Copy .env.example to .env first." && exit 1)
	@echo "✅ .env file found"

# ── Lifecycle ────────────────────────────────────────────────
up: check-env ## ▶️  Start all services
	@echo "🚀 Starting Odoo environment..."
	$(COMPOSE) up -d --build
	@echo "✅ Environment started!"
	@echo "🌐 Odoo available at: http://localhost"

down: ## ⏹️  Stop all services
	@echo "🛑 Stopping Odoo environment..."
	$(COMPOSE) down
	@echo "✅ Environment stopped."

restart: ## 🔄 Restart all services
	$(COMPOSE) restart

build: ## 🏗️  Build Docker images
	$(COMPOSE) build --no-cache

pull: ## 📥 Pull latest base images
	$(COMPOSE) pull

# ── Monitoring ───────────────────────────────────────────────
logs: ## 📋 Show logs from all services
	$(COMPOSE) logs -f --tail=100

logs-odoo: ## 📋 Show Odoo logs only
	$(COMPOSE) logs -f --tail=100 odoo

logs-db: ## 📋 Show PostgreSQL logs only
	$(COMPOSE) logs -f --tail=100 db

logs-nginx: ## 📋 Show Nginx logs only
	$(COMPOSE) logs -f --tail=100 nginx

ps: ## 📊 Show running containers
	$(COMPOSE) ps

status: ## 🩺 Show health status of all services
	@echo ""
	@echo "  📊 Service Status"
	@echo "  ================="
	@docker inspect --format='  {{.Name}} → {{.State.Health.Status}}' \
		$(ODOO_CTR) $(DB_CTR) $(NGINX_CTR) 2>/dev/null || echo "  Some containers not running"
	@echo ""

health: ## 🏥 Check Odoo HTTP health endpoint
	@echo "🔍 Checking Odoo health..."
	@curl -sf http://localhost/web/health \
		&& echo "✅ Odoo is healthy!" \
		|| echo "❌ Odoo is not responding."

# ── Shell Access ─────────────────────────────────────────────
shell: ## 🐚 Open shell in Odoo container
	docker exec -it $(ODOO_CTR) /bin/bash

db-shell: ## 🐘 Open psql shell in PostgreSQL
	docker exec -it $(DB_CTR) psql -U $${POSTGRES_USER:-odoo} -d $${POSTGRES_DB:-odoo_db}

nginx-shell: ## 🌐 Open shell in Nginx container
	docker exec -it $(NGINX_CTR) /bin/sh

# ── Maintenance ──────────────────────────────────────────────
clean: ## 🧹 Remove containers, networks (keep volumes)
	$(COMPOSE) down --remove-orphans
	docker system prune -f

clean-all: ## ⚠️  Remove everything INCLUDING volumes (data loss!)
	@echo "⚠️  WARNING: This will DELETE all data volumes!"
	@read -p "Are you sure? [y/N] " ans && [ "$${ans}" = "y" ] || exit 1
	$(COMPOSE) down -v --remove-orphans
	docker system prune -f --volumes
	@echo "✅ Full cleanup done."

# ── Rollback ─────────────────────────────────────────────────
rollback: ## ⏪ Rollback to previous stable version
	@echo "⏪ Rolling back..."
	$(COMPOSE) down
	git stash
	$(COMPOSE) up -d --build
	@echo "✅ Rollback complete."

# ── CI/CD helpers ────────────────────────────────────────────
ci-build: ## 🏗️  CI: Build image (used in pipeline)
	$(COMPOSE) build

ci-test: ## 🧪 CI: Run health check test
	@echo "🧪 Running health check..."
	$(COMPOSE) up -d
	@sleep 60
	@curl -sf http://localhost/web \
		&& echo "✅ Test passed!" \
		|| (echo "❌ Test failed!" && $(COMPOSE) logs && exit 1)
	$(COMPOSE) down

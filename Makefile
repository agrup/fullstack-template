.DEFAULT_GOAL := help
BACK_DIR  := back
FRONT_DIR := front
INFRA_DIR := infra

# Override per machine without editing this file: make run API_PORT=8010
API_PORT ?= 8000

.PHONY: help
help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# ── Setup ────────────────────────────────────────────────────────────────────

.PHONY: install
install: ## Install back and front dependencies, copy .env examples if missing
	uv sync --directory $(BACK_DIR) --all-groups
	cd $(FRONT_DIR) && npm install
	@[ -f $(BACK_DIR)/.env ] || cp $(BACK_DIR)/.env.example $(BACK_DIR)/.env
	@[ -f $(FRONT_DIR)/.env ] || cp $(FRONT_DIR)/.env.example $(FRONT_DIR)/.env

.PHONY: hooks
hooks: ## Install pre-commit hooks
	uv run --project $(BACK_DIR) pre-commit install --install-hooks -c $(BACK_DIR)/.pre-commit-config.yaml

# ── Local services ───────────────────────────────────────────────────────────

.PHONY: up
up: ## Start Postgres + Firebase Auth emulator (waits until both answer)
	docker compose up -d --build --wait

.PHONY: down
down: ## Stop local services (keeps the database volume)
	docker compose down

.PHONY: logs
logs: ## Tail local service logs
	docker compose logs -f

# ── Run ──────────────────────────────────────────────────────────────────────

.PHONY: migrate
migrate: ## Apply Alembic migrations to the local database
	cd $(BACK_DIR)/src && uv run alembic upgrade head

.PHONY: makemigrations
makemigrations: ## New Alembic revision — make makemigrations m="add x to items"
	cd $(BACK_DIR)/src && uv run alembic revision --autogenerate -m "$(m)"

.PHONY: run
run: ## API with hot reload on API_PORT (default 8000)
	uv run --directory $(BACK_DIR) uvicorn src.main:app --reload --host 0.0.0.0 --port $(API_PORT)

.PHONY: front
front: ## Vite dev server on :5173
	cd $(FRONT_DIR) && npm run dev

.PHONY: token
token: ## Print a Firebase ID token from the emulator (for curl against the API)
	@FIREBASE_AUTH_EMULATOR_HOST=localhost:9099 bash $(BACK_DIR)/scripts/get_dev_token.sh

.PHONY: api-types
api-types: ## Regenerate front/src/types/api.ts from the running API's OpenAPI
	cd $(FRONT_DIR) && npm run api:types

# ── Quality ──────────────────────────────────────────────────────────────────

.PHONY: check
check: check-back check-front check-infra ## Lint + typecheck everything

.PHONY: check-back
check-back:
	cd $(BACK_DIR) && uv run ruff check . && uv run ruff format --check . && uv run pyright

.PHONY: check-front
check-front:
	cd $(FRONT_DIR) && npm run lint && npm run typecheck

.PHONY: check-infra
check-infra:
	terraform fmt -check -recursive $(INFRA_DIR)

.PHONY: test
test: test-back test-front ## Run back (needs `make up`) and front tests

.PHONY: test-back
test-back: ## Back tests: unit + integration against the app_test database
	cd $(BACK_DIR) && uv run pytest

.PHONY: test-front
test-front: ## Front unit tests (vitest)
	cd $(FRONT_DIR) && npm test

# ── Template ─────────────────────────────────────────────────────────────────

.PHONY: rename
rename: ## Rename the project — make rename name=acme
	bash scripts/rename-project.sh "$(name)"

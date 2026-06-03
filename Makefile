# MarketPlace - Makefile
# El proyecto Django vive en backend/. Usamos UV para el entorno virtual.

BACKEND := backend
UV := uv
RUN := $(UV) run --project $(BACKEND)
MANAGE := $(RUN) python $(BACKEND)/manage.py

.DEFAULT_GOAL := help
.PHONY: help install sync dev run migrate makemigrations migrations \
        superuser shell collectstatic test clean docker-up docker-down

help: ## Muestra esta ayuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

install: ## Crea el venv con UV e instala dependencias
	$(UV) sync --project $(BACKEND)

sync: install ## Alias de install

dev: install migrate ## Prepara el entorno y arranca el servidor de desarrollo
	$(MANAGE) runserver 0.0.0.0:8000

run: ## Arranca el servidor (sin sync ni migrate)
	$(MANAGE) runserver 0.0.0.0:8000

migrate: ## Aplica las migraciones de la base de datos
	$(MANAGE) migrate

makemigrations migrations: ## Genera nuevas migraciones
	$(MANAGE) makemigrations

superuser: ## Crea un superusuario de Django
	$(MANAGE) createsuperuser

shell: ## Abre la shell de Django
	$(MANAGE) shell

collectstatic: ## Recopila los archivos estáticos
	$(MANAGE) collectstatic --noinput

test: ## Ejecuta los tests
	$(MANAGE) test

clean: ## Elimina archivos de cache de Python
	find $(BACKEND) -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find $(BACKEND) -type f -name '*.pyc' -delete 2>/dev/null || true

docker-up: ## Levanta el proyecto con Docker Compose
	cd $(BACKEND) && docker compose up --build

docker-down: ## Detiene Docker Compose
	cd $(BACKEND) && docker compose down

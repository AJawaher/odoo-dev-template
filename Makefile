## Odoo dev environment — common tasks.
##
## Usage:
##   make up                      # start stack
##   make down                    # stop stack
##   make logs                    # tail Odoo logs
##   make shell                   # bash shell inside the Odoo container
##   make psql                    # psql shell inside the db container
##   make install MODULE=my_mod   # install/update a module on DB=$(DB)
##   make test    MODULE=my_mod   # run that module's tests with coverage
##   make lint                    # run pre-commit on all files
##   make coverage                # print the coverage report from last test run
##   make clean                   # down + remove volumes (destructive)
##
## The "install" and "test" targets drop the DB when it is simpler than
## migrating it, so point them at a disposable DB name.

SHELL := /bin/bash
COMPOSE ?= docker compose
DB ?= devdb
MODULE ?=

.PHONY: help up down logs shell psql install test lint coverage clean _require_module

help:
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

up:          ## Start Odoo + Postgres in the background
	$(COMPOSE) up -d
	@echo "Odoo on http://localhost:$${ODOO_PORT:-8069}"

down:        ## Stop containers (keep volumes)
	$(COMPOSE) down

logs:        ## Tail Odoo logs
	$(COMPOSE) logs -f --tail=200 odoo

shell:       ## Bash shell inside the Odoo container
	$(COMPOSE) exec odoo bash

psql:        ## psql shell inside the db container
	$(COMPOSE) exec db psql -U $${DB_USER:-odoo} -d $(DB)

_require_module:
	@if [ -z "$(MODULE)" ]; then \
	  echo "ERROR: pass MODULE=<name>, e.g. make install MODULE=document_expiry_tracker"; \
	  exit 2; \
	fi

install: _require_module  ## Install/update MODULE on DB (default devdb)
	$(COMPOSE) exec -T odoo odoo -c /etc/odoo/odoo.conf \
	  -d $(DB) -i $(MODULE) --stop-after-init --no-http

test: _require_module  ## Run MODULE tests with coverage on a fresh DB
	$(COMPOSE) exec -T odoo bash -lc '\
	  pip install --quiet coverage && \
	  dropdb --if-exists -h "$$HOST" -U "$$USER" test_$(MODULE) && \
	  createdb -h "$$HOST" -U "$$USER" test_$(MODULE) && \
	  coverage erase && \
	  coverage run --source=/mnt/extra-addons/$(MODULE) \
	    /usr/bin/odoo -c /etc/odoo/odoo.conf \
	    -d test_$(MODULE) -i $(MODULE) \
	    --test-enable --test-tags=/$(MODULE) \
	    --stop-after-init --no-http --log-level=info && \
	  coverage report -m && \
	  coverage xml -o /mnt/extra-addons/$(MODULE)/coverage.xml'

lint:        ## Run pre-commit on every tracked file
	pre-commit run --all-files

coverage:    ## Print the last coverage report
	@if [ -z "$(MODULE)" ]; then \
	  echo "ERROR: pass MODULE=<name>"; exit 2; \
	fi
	$(COMPOSE) exec -T odoo coverage report -m \
	  --data-file=/mnt/extra-addons/$(MODULE)/.coverage

clean:       ## Stop and remove volumes (destroys the dev DB)
	$(COMPOSE) down -v

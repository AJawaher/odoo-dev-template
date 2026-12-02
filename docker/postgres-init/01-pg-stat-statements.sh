#!/usr/bin/env bash
# Ensure pg_stat_statements is available in both the default postgres database
# and in any database Odoo creates. The extension is created in template1 so
# every newly created DB inherits it.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "template1" <<-'SQL'
    CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SQL

psql -v ON_ERROR_STOP=1 --username "${POSTGRES_USER}" --dbname "${POSTGRES_DB}" <<-'SQL'
    CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SQL

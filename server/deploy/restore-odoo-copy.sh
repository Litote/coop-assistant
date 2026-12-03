#!/usr/bin/env bash
# Restores an Odoo backup (a folder holding dump.sql and filestore/) as the copy the
# server reads, without ever exposing a half-loaded database:
#
#   1. load dump.sql into <db>_next, grant the server's read-only role;
#   2. refuse connections to <db>, end the open ones, swap the two databases;
#   3. replace the filestore folder the server reads.
#
# Usage: restore-odoo-copy.sh <backup folder>
# Environment: PGHOST/PGUSER/… for a superuser connection; ODOO_COPY_DB (default
# odoo_copy); ODOO_FILESTORE_DIR (the server's filestore folder; skipped if unset).
set -euo pipefail

backup=${1:?usage: restore-odoo-copy.sh <backup folder>}
db=${ODOO_COPY_DB:-odoo_copy}
next="${db}_next"
previous="${db}_previous"
here=$(cd "$(dirname "$0")" && pwd)
psql_admin=(psql -X -v ON_ERROR_STOP=1 -d postgres)

test -f "$backup/dump.sql" || { echo "No dump.sql in $backup" >&2; exit 1; }

"${psql_admin[@]}" -c "DROP DATABASE IF EXISTS \"$next\"" -c "CREATE DATABASE \"$next\""
# Not ON_ERROR_STOP: the dump's ALTER … OWNER TO statements name roles that may not exist here.
psql -X -q -d "$next" -f "$backup/dump.sql" > /dev/null
psql -X -v ON_ERROR_STOP=1 -d "$next" -c "SELECT 1 FROM ir_module_module WHERE name = 'base' AND latest_version LIKE '12.0.%'" \
    | grep -q '1 row' || { echo "$next is not an Odoo 12 database" >&2; exit 1; }
psql -X -v ON_ERROR_STOP=1 -d "$next" -f "$here/grant-readonly.sql"

"${psql_admin[@]}" <<SQL
DROP DATABASE IF EXISTS "$previous";
DO \$\$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_database WHERE datname = '$db') THEN
        -- The server reconnects at once: stop it from doing so before ending its connections.
        EXECUTE 'ALTER DATABASE "$db" ALLOW_CONNECTIONS false';
        PERFORM pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$db' AND pid <> pg_backend_pid();
        EXECUTE 'ALTER DATABASE "$db" RENAME TO "$previous"';
    END IF;
END \$\$;
ALTER DATABASE "$next" RENAME TO "$db";
SQL
"${psql_admin[@]}" -c "DROP DATABASE IF EXISTS \"$previous\""

if [[ -n "${ODOO_FILESTORE_DIR:-}" && -d "$backup/filestore" ]]; then
    mkdir -p "$ODOO_FILESTORE_DIR"
    rsync -a --delete "$backup/filestore/" "$ODOO_FILESTORE_DIR/"
fi
echo "Odoo copy $db restored from $backup"

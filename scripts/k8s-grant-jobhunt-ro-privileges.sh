#!/usr/bin/env bash
set -euo pipefail

# GRANT statements aren't expressible via CNPG's declarative spec.managed.roles,
# so this stays a one-off script. Safe to re-run. Read-only: SELECT on the jobhunt tables,
# including ones the jobhunt role creates later.
PRIMARY_POD=$(kubectl get pods -n default -l cnpg.io/cluster=homelab-postgres,role=primary -o jsonpath='{.items[0].metadata.name}')

kubectl exec -i -n default "$PRIMARY_POD" -c postgres -- psql -U postgres -d jobhunt -v ON_ERROR_STOP=1 <<'SQL'
GRANT CONNECT ON DATABASE jobhunt TO jobhunt_ro;
GRANT USAGE ON SCHEMA public TO jobhunt_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO jobhunt_ro;
ALTER DEFAULT PRIVILEGES FOR ROLE jobhunt IN SCHEMA public GRANT SELECT ON TABLES TO jobhunt_ro;
SQL

#!/usr/bin/env bash
set -euo pipefail

SECRETS_FILE="$(dirname "$0")/../secrets.yaml"

# Hex rather than base64: the password goes into a DSN URL, where / + = would need encoding.
if [[ -z "${jobhunt_ro_db_password:-}" ]]; then
  jobhunt_ro_db_password=$(openssl rand -hex 24)
  # --value-stdin keeps the plaintext password out of argv and shell history.
  printf '"%s"' "$jobhunt_ro_db_password" | sops set --value-stdin "$SECRETS_FILE" '["jobhunt_ro_db_password"]'
  echo "Generated new jobhunt_ro_db_password and stored it in secrets.yaml"
fi

# basic-auth with username/password keys is what CNPG's managed role passwordSecret expects.
kubectl create secret generic jobhunt-ro-db-password \
  --namespace default \
  --type=kubernetes.io/basic-auth \
  --from-literal=username=jobhunt_ro \
  --from-literal=password="$jobhunt_ro_db_password" \
  --dry-run=client -o yaml | kubectl apply -f -

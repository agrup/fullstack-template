#!/usr/bin/env bash
# Print a Firebase ID token from the local Auth emulator. Signs the user up first if needed.
#
# Usage:
#   ./scripts/get_dev_token.sh                          # dev@example.com / dev12345
#   ./scripts/get_dev_token.sh alice@example.com secret
#   TOKEN=$(./scripts/get_dev_token.sh) && curl -H "Authorization: Bearer $TOKEN" localhost:8000/api/v1/me
#
# Requires the emulator from the root docker-compose (`make up`).
set -euo pipefail

EMAIL="${1:-dev@example.com}"
PASSWORD="${2:-dev12345}"
AUTH_HOST="${FIREBASE_AUTH_EMULATOR_HOST:-localhost:9099}"
# The emulator accepts any API key.
BASE="http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts"
BODY="{\"email\":\"${EMAIL}\",\"password\":\"${PASSWORD}\",\"returnSecureToken\":true}"

extract_token() {
  python3 -c "import sys, json; print(json.load(sys.stdin).get('idToken', ''))" 2>/dev/null || true
}

response=$(curl -s -X POST "${BASE}:signInWithPassword?key=fake" -H 'Content-Type: application/json' -d "$BODY")
token=$(echo "$response" | extract_token)

if [ -z "$token" ]; then
  response=$(curl -s -X POST "${BASE}:signUp?key=fake" -H 'Content-Type: application/json' -d "$BODY")
  token=$(echo "$response" | extract_token)
fi

if [ -z "$token" ]; then
  echo "ERROR: could not get a token from the emulator at ${AUTH_HOST}. Response:" >&2
  echo "$response" >&2
  exit 1
fi

echo "$token"

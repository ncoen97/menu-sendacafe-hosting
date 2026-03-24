#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_ID="${1:-}"

if [[ -z "$PROJECT_ID" ]]; then
  PROJECT_ID="$(node -e 'const fs = require("fs"); const path = process.argv[1]; const data = JSON.parse(fs.readFileSync(path, "utf8")); process.stdout.write(data.projects?.default ?? "");' "$ROOT_DIR/.firebaserc" 2>/dev/null || true)"
fi

if [[ -z "$PROJECT_ID" ]]; then
  echo "error: missing Firebase project id. Pass one as first argument or set .firebaserc projects.default."
  exit 1
fi

BASE_URL="https://${PROJECT_ID}.web.app"
MISSING_PATH="/__codex_missing_${RANDOM}_${RANDOM}__"
REVIEW_URL="https://script.google.com/macros/s/AKfycbyPxEClc-JaQFEZBeI7UzoKTtcD0ZUZhfjEiglAnvzbb0g0lehmdV47qxTMXtk5ER2x/exec?page=review"

echo "Checking ${BASE_URL}"

ROOT_STATUS="$(curl -sS -o /dev/null -w "%{http_code}" "${BASE_URL}/")"
ROOT_LOCATION="$(curl -sSI "${BASE_URL}/" | awk -F': ' 'tolower($1) == "location" {print $2}' | tr -d '\r' | tail -n1)"

if [[ "$ROOT_STATUS" != "302" ]]; then
  echo "error: / expected HTTP 302, got ${ROOT_STATUS}"
  exit 1
fi

if [[ ! "$ROOT_LOCATION" =~ ^https://drive\.google\.com/file/d/[A-Za-z0-9_-]+/view([/?#].*)?$ ]]; then
  echo "error: / location header is not a valid Drive file URL: ${ROOT_LOCATION}"
  exit 1
fi

REVIEW_STATUS="$(curl -sS -o /dev/null -w "%{http_code}" "${BASE_URL}/review")"
REVIEW_LOCATION="$(curl -sSI "${BASE_URL}/review" | awk -F': ' 'tolower($1) == "location" {print $2}' | tr -d '\r' | tail -n1)"

if [[ "$REVIEW_STATUS" != "302" ]]; then
  echo "error: /review expected HTTP 302, got ${REVIEW_STATUS}"
  exit 1
fi

if [[ "$REVIEW_LOCATION" != "$REVIEW_URL" ]]; then
  echo "error: /review location header mismatch: ${REVIEW_LOCATION}"
  exit 1
fi

NOT_FOUND_STATUS="$(curl -sS -o /dev/null -w "%{http_code}" "${BASE_URL}${MISSING_PATH}")"

if [[ "$NOT_FOUND_STATUS" != "404" ]]; then
  echo "error: missing route expected HTTP 404, got ${NOT_FOUND_STATUS}"
  exit 1
fi

echo "ok: redirect + 404 checks passed for ${BASE_URL}"

#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIREBASE_JSON="${ROOT_DIR}/firebase.json"
INPUT="${1:-}"

if [[ -z "$INPUT" ]]; then
  echo "usage: $0 <drive_file_id_or_url>"
  exit 1
fi

FILE_ID="$INPUT"

if [[ "$INPUT" =~ ^https?:// ]]; then
  if [[ "$INPUT" =~ /file/d/([A-Za-z0-9_-]+) ]]; then
    FILE_ID="${BASH_REMATCH[1]}"
  elif [[ "$INPUT" =~ [\?\&]id=([A-Za-z0-9_-]+) ]]; then
    FILE_ID="${BASH_REMATCH[1]}"
  else
    echo "error: could not extract Drive file id from URL"
    exit 1
  fi
fi

if [[ ! "$FILE_ID" =~ ^[A-Za-z0-9_-]{10,}$ ]]; then
  echo "error: invalid Drive file id format"
  exit 1
fi

node - "$FIREBASE_JSON" "$FILE_ID" <<'NODE'
const fs = require("fs");

const firebaseFile = process.argv[2];
const fileId = process.argv[3];
const config = JSON.parse(fs.readFileSync(firebaseFile, "utf8"));

if (!config.hosting || !Array.isArray(config.hosting.redirects)) {
  throw new Error("hosting.redirects is missing in firebase.json");
}

const redirect = config.hosting.redirects.find((item) => item.source === "/");
if (!redirect) {
  throw new Error("redirect with source '/' not found in firebase.json");
}

redirect.destination = `https://drive.google.com/file/d/${fileId}/view`;
fs.writeFileSync(firebaseFile, `${JSON.stringify(config, null, 2)}\n`);
NODE

echo "updated firebase.json redirect destination with Drive file id: ${FILE_ID}"

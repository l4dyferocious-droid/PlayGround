#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/runner/work/PlayGround/PlayGround"
WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
PORT="${PORT:-3000}"

cd "$PROJECT_DIR"

/usr/bin/time -p mkdir -p "$WEB_DIR"
/usr/bin/time -p mkdir -p dist
/usr/bin/time -p rm -rf dist/*
/usr/bin/time -p cp -a public/. dist/

if [[ ! -f dist/index.html ]]; then
  echo "Build defect: dist/index.html was not created" >&2
  exit 1
fi

python3 - <<PY
import json
from pathlib import Path
web = Path("$WEB_DIR")
web.mkdir(parents=True, exist_ok=True)
(web / "deployment-output.json").write_text(json.dumps({
    "project": "$PROJECT_DIR",
    "directory": "$PROJECT_DIR/dist"
}), encoding="utf-8")
PY

cd dist
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0

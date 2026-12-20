#!/bin/sh
set -eu
ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
command -v xcodegen >/dev/null 2>&1 || {
  echo "Install XcodeGen to generate the standalone learning apps." >&2
  exit 1
}
cd "$ROOT_DIR"
for module in [0-9][0-9]-*; do
  [ -f "$ROOT_DIR/$module/project.yml" ] || continue
  (cd "$ROOT_DIR/$module" && xcodegen generate)
done

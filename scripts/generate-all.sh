#!/bin/sh
set -eu
ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
command -v xcodegen >/dev/null 2>&1 || {
  echo "Install XcodeGen to generate the standalone learning apps." >&2
  exit 1
}
for module in 01-DiscoverUI 02-Concurrency 03-DataStorage 04-Security 05-Encryption 06-HandsFreeAudio 07-Video 08-Timers-Background 09-Intelligence 10-iPhoneDuo 11-Widgets-LiveActivities 12-Camera-Scanning; do
  (cd "$ROOT_DIR/$module" && xcodegen generate)
done

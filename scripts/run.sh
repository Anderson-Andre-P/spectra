#!/usr/bin/env bash
# Runs the app. Extra arguments go straight to `flutter run` (e.g. -d <device>).
set -euo pipefail
cd "$(dirname "$0")/.."

exec flutter run "$@"

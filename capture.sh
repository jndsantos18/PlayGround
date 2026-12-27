#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an output directory outside the project.}"
cd "$PROJECT_DIR"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# The runtime capture opens CAPTURE_URL in headed Chromium, waits for visible content
# and loaded fonts, writes final-desktop.png/final-mobile.png, and closes its browser.
/usr/bin/time -p env CAPTURE_STRICT=1 CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-#encounter}" node "${RUNTIME_DIR:?}/scripts/default-capture.mjs"

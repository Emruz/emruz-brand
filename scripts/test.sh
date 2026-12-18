#!/usr/bin/env bash
# Local tests: repo checks (JSON parses, SVGs well-formed, asset paths exist,
# images carry no metadata) and the self-tests that prove they and the ship
# script's CHANGELOG rules refuse bad input.
#   scripts/test.sh
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
echo "== repo checks"
python3 scripts/check.py
echo "== check.py self-test"
scripts/test-check.sh
echo "== ship CHANGELOG rules self-test"
scripts/test-ship.sh
echo
echo "Tests PASSED"

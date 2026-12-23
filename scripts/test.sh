#!/usr/bin/env bash
# Local tests: repo checks (JSON parses, SVGs well-formed, asset paths exist,
# images carry no metadata), the image check over every committed image, and the
# self-tests that prove the checks, the review gate, the git hooks and the ship
# script refuse bad input. CI runs this on every pull request.
#   scripts/test.sh
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
echo "== repo checks"
python3 scripts/check.py
echo "== image and document metadata"
python3 scripts/attribution_check.py binaries
echo "== check.py self-test"
scripts/test-check.sh
echo "== image check self-test"
scripts/test-attribution-images.sh
echo "== review gate and git hooks self-test"
scripts/test-gate-hooks.sh
echo "== ship script self-test"
scripts/test-ship.sh
echo
echo "Tests PASSED"

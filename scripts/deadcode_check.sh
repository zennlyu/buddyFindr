#!/usr/bin/env bash
# Fail when deadcode reports production code outside the known test harness
# adapters. test/api/harness.go implements interfaces solely so tests can wire
# fakes; deadcode cannot see those interface calls.
set -euo pipefail
deadcode_bin="${DEADCODE:-deadcode}"
out="$("$deadcode_bin" -test ./...)"
filtered="$(printf '%s\n' "$out" | grep -v '^test/api/harness.go:' || true)"
if [ -n "$filtered" ]; then
  echo "$filtered"
  exit 1
fi
echo "deadcode: OK"

#!/bin/zsh
set -euo pipefail

songlich_project_dir="$(cd -- "$(dirname -- "$0")/.." && pwd)"
songlich_scratch_dir="$(mktemp -d "${TMPDIR:-/tmp}/songlich-check.XXXXXX")"
trap 'rm -rf -- "$songlich_scratch_dir"' EXIT

swiftc -O -parse-as-library -swift-version 5 \
  -module-cache-path "$songlich_scratch_dir/module-cache" \
  "$songlich_project_dir"/Sources/CalendarCore/*.swift \
  "$songlich_project_dir/Scripts/CoreChecks.swift" \
  -o "$songlich_scratch_dir/core-checks"

"$songlich_scratch_dir/core-checks"

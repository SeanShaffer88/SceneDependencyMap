#!/bin/sh
# Full gate for Scene Dependency Map. Usage: sh tests/run_tests.sh [godot-binary]
set -e
GODOT="${1:-godot}"
cd "$(dirname "$0")/.."
echo "== import (validates every demo scene/script parses in Godot) =="
"$GODOT" --headless --path . --import --quit-after 5
echo "== scanner test suite =="
"$GODOT" --headless --path . --script res://tests/test_scanner.gd
echo "== CLI scan (all formats) =="
"$GODOT" --headless --path . --script res://addons/scene_dependency_map/cli/sdm_cli.gd -- --out=res://dependency_reports
test -s dependency_reports/dependency_map.json
test -s dependency_reports/dependency_report.md
test -s dependency_reports/dependency_map.html
grep -q "old_enemy.tscn" dependency_reports/dependency_report.md
grep -q "ghost.svg" dependency_reports/dependency_map.json
echo "== CLI CI gate: --fail-on missing,cycles must exit 2 on the demo fixture =="
if "$GODOT" --headless --path . --script res://addons/scene_dependency_map/cli/sdm_cli.gd -- --fail-on=missing,cycles; then
  echo "FAIL: expected exit 2 from --fail-on gate"
  exit 1
else
  code=$?
  [ "$code" -eq 2 ] || { echo "FAIL: expected exit 2, got $code"; exit 1; }
fi
cli() {
  "$GODOT" --headless --path . --script res://addons/scene_dependency_map/cli/sdm_cli.gd -- "$@"
}
expect_failure() {
  expected="$1"
  shift
  if cli "$@"; then
    echo "FAIL: expected exit code $expected for $*"
    exit 1
  else
    code=$?
    [ "$code" -eq "$expected" ] || { echo "FAIL: expected $expected, got $code for $*"; exit 1; }
  fi
}
echo "== CLI rejects invalid options and failed exports =="
expect_failure 64 --format=csv
expect_failure 64 --fail-on=unknown
expect_failure 64 --deep=invalid
expect_failure 3 --out=res://dependency_reports/dependency_map.json --format=json
echo "ALL GATE CHECKS PASSED"

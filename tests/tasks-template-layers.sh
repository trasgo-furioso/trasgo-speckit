#!/bin/bash
# Verification: tasks-template.md has 3-layer phase structure consuming quickstart
FILE="preset/templates/tasks-template.md"
PASS=true

grep -qi "Acceptance Tests" "$FILE" || { echo "FAIL: missing Acceptance Tests layer"; PASS=false; }
grep -qi "Integration Tests" "$FILE" || { echo "FAIL: missing Integration Tests layer"; PASS=false; }
grep -qi "Unit Tests" "$FILE" || { echo "FAIL: missing Unit Tests layer"; PASS=false; }
grep -q "quickstart.md" "$FILE" || { echo "FAIL: missing quickstart.md reference"; PASS=false; }
grep -q "BDD Scenarios" "$FILE" || { echo "FAIL: missing BDD Scenarios consumption instruction"; PASS=false; }

if [ "$PASS" = true ]; then
  echo "PASS"
else
  exit 1
fi

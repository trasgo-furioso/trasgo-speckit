#!/bin/bash
# Verification: plan-template.md contains enriched quickstart section
FILE="preset/templates/plan-template.md"
PASS=true

grep -q "BDD Scenarios" "$FILE" || { echo "FAIL: missing 'BDD Scenarios' heading"; PASS=false; }
grep -q "Task Generation Pattern" "$FILE" || { echo "FAIL: missing 'Task Generation Pattern' heading"; PASS=false; }
grep -q "Dev/test seed" "$FILE" || { echo "FAIL: missing 'Dev/test seed' heading"; PASS=false; }
grep -q "Test File Map" "$FILE" || { echo "FAIL: missing 'Test File Map' heading"; PASS=false; }
grep -q "testing-patterns.md" "$FILE" || { echo "FAIL: missing testing-patterns.md reference"; PASS=false; }
grep -q "Feature:" "$FILE" || { echo "FAIL: missing Gherkin Feature keyword"; PASS=false; }
grep -q "Scenario:" "$FILE" || { echo "FAIL: missing Gherkin Scenario keyword"; PASS=false; }
grep -qi "Acceptance Tests" "$FILE" && grep -qi "Integration Tests" "$FILE" && grep -qi "Unit Tests" "$FILE" || { echo "FAIL: missing 3-layer ordering"; PASS=false; }

if [ "$PASS" = true ]; then
  echo "PASS"
else
  exit 1
fi

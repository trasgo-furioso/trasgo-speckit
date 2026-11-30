#!/bin/bash
# Verification: tasks command references quickstart as required and consumes BDD Scenarios
FILE="preset/commands/speckit.tasks.md"
PASS=true

grep -q "quickstart.md" "$FILE" || { echo "FAIL: missing quickstart.md reference"; PASS=false; }
grep "Required" "$FILE" | grep -q "quickstart" || { echo "FAIL: quickstart.md not in Required list"; PASS=false; }
grep -q "BDD Scenarios" "$FILE" || { echo "FAIL: missing BDD Scenarios consumption instruction"; PASS=false; }
grep -q "Task Generation Pattern" "$FILE" || { echo "FAIL: missing Task Generation Pattern reference"; PASS=false; }
grep -qi "Acceptance" "$FILE" || { echo "FAIL: missing Acceptance layer in phase rules"; PASS=false; }

if [ "$PASS" = true ]; then
  echo "PASS"
else
  exit 1
fi

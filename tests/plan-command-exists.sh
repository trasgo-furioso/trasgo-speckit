#!/bin/bash
# Verification: plan command override exists and has required content
CMD="preset/commands/speckit.plan.md"
YML="preset/preset.yml"
PASS=true

test -f "$CMD" || { echo "FAIL: $CMD does not exist"; PASS=false; }
grep -q "testing-patterns.md" "$CMD" 2>/dev/null || { echo "FAIL: command missing testing-patterns.md reference"; PASS=false; }
grep -q "quickstart" "$CMD" 2>/dev/null || { echo "FAIL: command missing quickstart reference"; PASS=false; }
grep -q "BDD Scenarios" "$CMD" 2>/dev/null || { echo "FAIL: command missing BDD Scenarios requirement"; PASS=false; }
grep -q "speckit.plan" "$YML" || { echo "FAIL: preset.yml missing speckit.plan entry"; PASS=false; }

if [ "$PASS" = true ]; then
  echo "PASS"
else
  exit 1
fi

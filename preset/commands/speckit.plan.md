---
description: Execute the implementation planning workflow using the plan template to generate design artifacts with enriched Gherkin-first quickstart.
handoffs:
  - label: Create Tasks
    agent: speckit.tasks
    prompt: Break the plan into tasks
    send: true
  - label: Create Checklist
    agent: speckit.checklist
    prompt: Create a checklist for the following domain...
scripts:
  sh: scripts/bash/setup-plan.sh --json
  ps: scripts/powershell/setup-plan.ps1 -Json
  py: scripts/python/setup_plan.py --json
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Pre-Execution Checks

**Check for extension hooks (before planning)**:
- Check if `.specify/extensions.yml` exists in the project root.
- If it exists, read it and look for entries under the `hooks.before_plan` key
- If the YAML cannot be parsed or is invalid, skip hook checking silently and continue normally
- Filter out hooks where `enabled` is explicitly `false`. Treat hooks without an `enabled` field as enabled by default.
- For each remaining hook, do **not** attempt to interpret or evaluate hook `condition` expressions:
  - If the hook has no `condition` field, or it is null/empty, treat the hook as executable
  - If the hook defines a non-empty `condition`, skip the hook and leave condition evaluation to the HookExecutor implementation
- When constructing command invocations from hook command names, replace dots (`.`) with hyphens (`-`). For example, `speckit.git.commit` → `/speckit-git-commit`.
- For each executable hook, output the following based on its `optional` flag:
  - **Optional hook** (`optional: true`):
    ```
    ## Extension Hooks

    **Optional Pre-Hook**: {extension}
    Command: `/{command}`
    Description: {description}

    Prompt: {prompt}
    To execute: `/{command}`
    ```
  - **Mandatory hook** (`optional: false`):
    ```
    ## Extension Hooks

    **Automatic Pre-Hook**: {extension}
    Executing: `/{command}`
    EXECUTE_COMMAND: {command}

    Wait for the result of the hook command before proceeding to the Outline.
    ```
    After emitting the block above you MUST actually invoke the hook and wait for it to finish before continuing.
- If no hooks are registered or `.specify/extensions.yml` does not exist, skip silently

## Outline

1. **Setup**: Run `{SCRIPT}` from repo root and parse JSON for FEATURE_SPEC, IMPL_PLAN, SPECS_DIR, BRANCH.

2. **Load context**:
   - Read FEATURE_SPEC and `/memory/constitution.md`
   - Load IMPL_PLAN template (already copied)
   - **IF EXISTS**: Read `docs/testing-patterns.md` from project root. This document defines the project's test framework conventions, directory structure, helper patterns, and step definition style. Its conventions MUST be applied when generating quickstart.md.

3. **Execute plan workflow**: Follow the structure in IMPL_PLAN template to:
   - Fill Technical Context (mark unknowns as "NEEDS CLARIFICATION")
   - Fill Constitution Check section from constitution
   - Evaluate gates (ERROR if violations unjustified)
   - Phase 0: Generate research.md (resolve all NEEDS CLARIFICATION)
   - Phase 1: Generate data-model.md, contracts/, quickstart.md
   - Re-evaluate Constitution Check post-design

## Mandatory Post-Execution Hooks

**You MUST complete this section before reporting completion to the user.**

Check if `.specify/extensions.yml` exists in the project root.
- If it does not exist, or no hooks are registered under `hooks.after_plan`, skip to the Completion Report.
- If it exists, read it and look for entries under the `hooks.after_plan` key.
- Same hook processing rules as Pre-Execution Checks.

## Completion Report

Command ends after Phase 1 design. Report branch, IMPL_PLAN path, and generated artifacts.

## Phases

### Phase 0: Outline & Research

1. **Extract unknowns from Technical Context** above:
   - For each NEEDS CLARIFICATION → research task
   - For each dependency → best practices task
   - For each integration → patterns task

2. **Generate and dispatch research agents**:

   ```text
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [what was chosen]
   - Rationale: [why chosen]
   - Alternatives considered: [what else evaluated]

**Output**: research.md with all NEEDS CLARIFICATION resolved

### Phase 1: Design & Contracts

**Prerequisites:** `research.md` complete

1. **Extract entities from feature spec** → `data-model.md`:
   - Entity name, fields, relationships
   - Validation rules from requirements
   - State transitions if applicable

2. **Define interface contracts** (if project has external interfaces) → `/contracts/`:
   - Identify what interfaces the project exposes to users or other systems
   - Document the contract format appropriate for the project type
   - Examples: public APIs for libraries, command schemas for CLI tools, endpoints for web services, grammars for parsers, UI contracts for applications
   - Skip if project is purely internal (build scripts, one-off tools, etc.)

3. **Generate quickstart.md** following the `<quickstart-guide>` section in the plan template:

   **MUST include ALL of the following sections** (see plan template for detailed instructions and examples):

   - **Dev/test seed table**: Entity → Seed → Notes, extracted from data-model.md and journey preconditions
   - **Task Generation Pattern**: The canonical 3-layer test architecture — Acceptance Tests (Gherkin .feature + step definitions) → Integration Tests (service-level, no HTTP) → Unit Tests (model/lib isolation) → Implementation (make green). Include a worked example for one journey.
   - **BDD Scenarios**: For each journey group, a complete Gherkin Feature block with Background, Scenarios, and step definitions. Steps are derived from journey contracts in plan.md. Every journey (J1, J2, ...) must appear in at least one Scenario.
   - **Step Definition Conventions**: How Gherkin steps connect to executable code. IF `docs/testing-patterns.md` was loaded in step 2, apply its framework conventions, helper patterns, and directory structure. IF absent, use stack-agnostic conceptual placeholders.
   - **Test File Map**: Markdown table mapping file paths to test layers (Acceptance, Integration, Unit) and journey IDs. Use conventions from `docs/testing-patterns.md` if loaded.

   **Quality gate**: Before completing quickstart.md, verify:
   - Every journey from spec.md appears in at least one Gherkin Scenario
   - Every Gherkin Scenario has observable Given/When/Then steps (not vague "it works")
   - The 3-layer pattern is fully described with ordering rules
   - The test file map covers all Gherkin features and journey-level tests

**Output**: data-model.md, /contracts/*, quickstart.md

## Key rules

- Use absolute paths for filesystem operations; use project-relative paths for references in documentation
- ERROR on gate failures or unresolved clarifications
- quickstart.md is the source of truth for task generation — it must be complete and self-contained

## Done When

- [ ] Plan workflow executed and design artifacts generated
- [ ] quickstart.md contains BDD Scenarios, Dev/test seed, Task Generation Pattern, Test File Map, Step Definition Conventions
- [ ] Every journey from spec.md appears in at least one Gherkin Scenario in quickstart.md
- [ ] Extension hooks dispatched or skipped according to the rules in Mandatory Post-Execution Hooks above
- [ ] Completion reported to user with branch, plan path, and generated artifacts

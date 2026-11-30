---
description: "Generate an actionable, dependency-ordered tasks.md with 3-layer test phases driven by quickstart BDD Scenarios."
argument-hint: "Optional task generation constraints"
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Pre-Execution Checks

**Check for extension hooks (before tasks generation)**:
- Check if `.specify/extensions.yml` exists in the project root.
- If it exists, read it and look for entries under the `hooks.before_tasks` key
- If the YAML cannot be parsed or is invalid, skip hook checking silently and continue normally
- Filter out hooks where `enabled` is explicitly `false`. Treat hooks without an `enabled` field as enabled by default.
- For each remaining hook, do **not** attempt to interpret or evaluate hook `condition` expressions:
  - If the hook has no `condition` field, or it is null/empty, treat the hook as executable
  - If the hook defines a non-empty `condition`, skip the hook
- When constructing command invocations from hook command names, replace dots (`.`) with hyphens (`-`).
- For each executable hook, output based on its `optional` flag (same pattern as speckit.specify).
  - **Mandatory hook**: emit `EXECUTE_COMMAND:` and wait for result before continuing.
  - **Optional hook**: display prompt and command.
- If no hooks are registered or `.specify/extensions.yml` does not exist, skip silently

## Outline

1. **Setup**: Run `.specify/scripts/bash/setup-tasks.sh --json` from repo root and parse FEATURE_DIR, TASKS_TEMPLATE, and AVAILABLE_DOCS list. `FEATURE_DIR` and `TASKS_TEMPLATE` must be absolute paths when provided. `AVAILABLE_DOCS` is a list of document names/relative paths available under `FEATURE_DIR` (for example `research.md` or `contracts/`).

2. **Load design documents** from FEATURE_DIR:
   - **Required**: plan.md (capability tree, journey contracts, architecture), spec.md (user journeys, assumptions), quickstart.md (BDD Scenarios, Task Generation Pattern, Dev/test seed, Test File Map, Step Definition Conventions)
   - **Optional** (from AVAILABLE_DOCS): research.md (decisions), data-model.md (entities), contracts/ (interface contracts)
   - **IF EXISTS**: Load `.specify/memory/constitution.md` for project principles and governance constraints
   - **IF EXISTS**: Load `docs/testing-patterns.md` for project-specific test conventions

3. **Execute task generation workflow**:

   a. **Extract from spec.md**: User Journeys (J1, J2, ...) and their given/when/then scenarios
   b. **Extract from plan.md**: Journey Contracts (tier, setup, action, assert), Capability Tree (features with Supports), Repository Structure
   c. **Extract from quickstart.md**: BDD Scenarios (Gherkin features per journey group), Task Generation Pattern (3-layer ordering), Dev/test seed table, Test File Map (file paths per layer and journey), Step Definition Conventions
   d. **Build dependency chain**: Map modules in dependency order, annotate each with which journeys (J1, J2, ...) it supports
   e. **Generate phases**: For each Gherkin Feature in quickstart.md's BDD Scenarios section, create one phase with 4 sub-sections following the Task Generation Pattern

4. **Generate tasks.md** using the tasks template structure:

   ### Dependency Chain
   - Foundation Layer, then dependent layers
   - Each module states dependencies and which journeys it supports

   ### Setup & Foundational Phases
   - Phase 1: Project skeleton, seed helpers, shared step definitions, test framework config
   - Phase 2: Data layer (migrations, models, factories) — BLOCKS all feature phases

   ### Feature Phases — each phase corresponds to one Gherkin Feature:

   For each Gherkin Feature in quickstart.md's BDD Scenarios:
   - **Journeys**: Which PRD journeys (J1, J2, ...) this feature covers
   - **Acceptance Tests** (Red): Copy Gherkin feature from quickstart.md → `.feature` file at path from Test File Map. Write step definitions connecting each Gherkin step to executable code.
   - **Integration Tests** (Red): For each journey in this feature, convert Given/When/Then from spec.md to arrange/act/assert at the service layer (no HTTP). File paths from Test File Map.
   - **Unit Tests** (Red): Find capability tree features in plan.md whose Supports includes this phase's journeys. Write model/lib specs from inputs/outputs/behavior. File paths from Test File Map.
   - **Implementation** (Green): Make all tests green, ordered by dependency: data → logic → interface → wiring.
   - **Checkpoint**: Runnable command that proves the feature is complete.

   ### Dependencies & Execution Order
   - Phase Dependencies (which phases block which)
   - Within Each Feature Phase (Acceptance → Integration → Unit → Implementation ordering)
   - Parallel Opportunities (which tasks can run concurrently)

   ### Test Strategy
   - 3-Layer Test Cycle description for this project
   - Test Conventions (file locations, frameworks, how to run per layer)
   - Edge Cases and Error Scenarios
   - Test Generation Guidelines

5. **Write tasks.md** to `FEATURE_DIR/tasks.md`.

## Phase Generation Rules

**Each feature phase MUST have**:
1. Journey references (J1, J2, ...)
2. Four sub-sections: Acceptance Tests, Integration Tests, Unit Tests, Implementation
3. Task IDs (T001, T002, ...) — sequential across all phases
4. [P] markers for parallelizable tasks (different files, no dependencies)
5. Exact file paths from the Test File Map
6. A runnable checkpoint command

**Acceptance task format**:
```
- [ ] T0XX Copy Gherkin from quickstart.md "[Feature Name]" → `[acceptance test path from Test File Map]`
- [ ] T0XX Write step definitions in `[step file path]`:
  - "[step text]" → [action description]
```

**Integration task format**:
```
- [ ] T0XX `[integration test path]` — J1: [arrange/act/assert description]
```

**Unit task format**:
```
- [ ] T0XX [P] `[unit test path]` — [what it tests: validations, methods, etc.]
```

**Checkpoint format** — must be a runnable command:
```
Checkpoint: `[runnable test command for this feature]`
```

**Bad examples** (do NOT produce these):
```
Checkpoint: Feature works correctly.
```
```
- [ ] Implement the service
```
(No test layer, no file path, no contract — agent won't know what to test)

## Mandatory Post-Execution Hooks

**You MUST complete this section before reporting completion to the user.**

Check if `.specify/extensions.yml` exists in the project root.
- If it does not exist, or no hooks are registered under `hooks.after_tasks`, skip to the Completion Report.
- If it exists, read it and look for entries under the `hooks.after_tasks` key.
- Same hook processing rules as Pre-Execution Checks.

## Completion Report

Report completion with:
- Tasks file path (`FEATURE_DIR/tasks.md`)
- Number of feature phases generated
- Journey coverage: which journeys (J1, J2, ...) have Acceptance Tests
- Number of tasks per phase (by layer: acceptance, integration, unit, implementation)
- All checkpoint commands listed

## Key Rules

- Every feature phase corresponds to one Gherkin Feature from quickstart.md's BDD Scenarios
- Every feature phase has 4 sub-sections: Acceptance → Integration → Unit → Implementation
- Task IDs are sequential (T001, T002, ...) across all phases
- [P] marks tasks that can run in parallel
- File paths come from quickstart.md's Test File Map
- Every checkpoint is a runnable command — never free text
- Phases follow topological order of the dependency chain
- The tasks.md should be immediately executable — each task must be specific enough that an AI agent can complete it without additional context

## Done When

- [ ] tasks.md generated with 3-layer phases for all Gherkin Features from quickstart.md
- [ ] Every feature phase has: journey references, Acceptance/Integration/Unit/Implementation sub-sections, runnable checkpoint
- [ ] All task IDs sequential, file paths from Test File Map, [P] markers where applicable
- [ ] Dependency chain includes journey references
- [ ] Test strategy section filled with project-specific conventions
- [ ] Extension hooks dispatched or skipped
- [ ] Completion reported to user

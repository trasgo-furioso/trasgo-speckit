<tasks-method>
# Tasks Template — Dependency Chain, Phases & Test Strategy

This template is extracted from the plan and contains the executable parts: dependency graph, development phases with concrete tasks, and test strategy. It references the parent `plan.md` for context (capabilities, architecture, risks).

## How to Use

1. Create `plan.md` first using `docs/plan-template.md`
2. **Read quickstart.md** — it is the source of truth for BDD scenarios, seed data, task generation patterns, and test file maps
3. Extract dependency chain, development phases, and test strategy into `tasks.md` using this template
4. Each task references capabilities and features from the plan
5. Task ordering follows the topological sort of the dependency graph
6. Each phase corresponds to a **Gherkin Feature** from quickstart.md's BDD Scenarios section
7. Within each phase, tasks follow the **3-layer test architecture**: Acceptance Tests → Integration Tests → Unit Tests → Implementation

## Format

- **Task IDs**: Sequential `T001`, `T002`, etc.
- **[P]**: Can run in parallel (different files, no dependencies)
- Include exact file paths in descriptions
</tasks-method>

---

**Prerequisites**: plan.md (required), spec.md (required for journeys), quickstart.md (required for BDD scenarios and test patterns), research.md, data-model.md, contracts/

<!--
  ============================================================================
  BEFORE GENERATING TASKS: Read quickstart.md from the feature's specs/ dir.

  quickstart.md defines:
  - Dev/test seed table → drives setup/foundational phase seed tasks
  - Task Generation Pattern → defines the three test layers per feature
  - BDD Scenarios (Gherkin) → copied as .feature files in acceptance tests
  - Test File Map → maps spec files to layers and journeys
  - Step definition conventions → how Gherkin steps connect to executable code

  The plan.md capability tree provides the unit test targets: for each
  feature phase, find capabilities whose Supports field includes the
  phase's journeys, then generate model/lib specs from their
  inputs, outputs, behavior, and validation rules.
  ============================================================================
-->

---

<dependency-graph>
<instruction>
This is THE CRITICAL SECTION for task execution ordering.

Define explicit dependencies between modules. This creates the topological order for task execution.

Rules:
1. List modules in dependency order (foundation first)
2. For each module, state what it depends on and which journeys (J1, J2, ...) it supports
3. Foundation modules should have NO dependencies
4. Every non-foundation module should depend on at least one other module
5. Think: "What must EXIST before I can build this module?"

<example type="good">
Foundation Layer (no dependencies):
  - error-handling: No dependencies
  - config-manager: No dependencies
  - base-types: No dependencies

Data Layer:
  - schema-validator: Depends on [base-types, error-handling]
  - data-ingestion: Depends on [schema-validator, config-manager]

Core Layer:
  - algorithm-engine: Depends on [base-types, error-handling]
  - pipeline-orchestrator: Depends on [algorithm-engine, data-ingestion]
</example>

<example type="bad">
- validation: Depends on API
- API: Depends on validation
(Problem: Circular dependency. This will cause build/runtime issues.)

- user-auth: Depends on everything
(Problem: Too many dependencies. Should be more focused.)
</example>
</instruction>

## Dependency Chain

### Foundation Layer (Phase 0)
No dependencies - these are built first.

- **[Module Name]**: [What it provides]
- **[Module Name]**: [What it provides]

### [Layer Name] (Phase 1)
- **[Module Name]**: Depends on [[module-from-phase-0], [module-from-phase-0]]
- **[Module Name]**: Depends on [[module-from-phase-0]]

### [Layer Name] (Phase 2)
- **[Module Name]**: Depends on [[module-from-phase-1], [module-from-foundation]]

[Continue building up layers...]

</dependency-graph>

---

<implementation-roadmap>
<instruction>
Turn the dependency graph into concrete development phases. Each phase corresponds to a **Gherkin Feature** from quickstart.md's BDD Scenarios section.

**CRITICAL**: Read quickstart.md BEFORE generating tasks. For each Gherkin Feature in quickstart's BDD Scenarios section, create one phase. The feature's Scenarios drive acceptance tasks, the journeys drive integration tasks, the capability tree features drive unit tasks.

Phase structure — each phase has 4 sub-sections following the Task Generation Pattern from quickstart.md:

1. **Acceptance Tests** (Red)
   - Copy the Gherkin feature from quickstart.md BDD Scenarios into a `.feature` file at the path from the Test File Map
   - Write step definitions that connect each Gherkin step to executable code (HTTP calls, service calls, assertions)
   - Steps use the conventions from quickstart.md Step Definition Conventions section

2. **Integration Tests** (Red)
   - For each journey (J1, J2...) covered by this feature, read the journey statement from spec.md
   - Convert Given/When/Then to arrange/act/assert
   - Test through service layer directly (no HTTP overhead)
   - File paths from the Test File Map

3. **Unit Tests** (Red)
   - Find capability tree features in plan.md whose Supports field includes this phase's journeys
   - For each: write model/lib specs from inputs, outputs, behavior, and validation rules
   - File paths from the Test File Map

4. **Implementation** (Green)
   - Make all tests green, ordered by dependency:
     a. Data layer (migrations, models)
     b. Business logic (services, libs)
     c. Interface layer (controllers, routes, serializers)
     d. Wiring (hooks, extensions, event subscriptions)

5. **Checkpoint** — Run all specs for this feature. All green → feature complete.

Phase ordering follows topological sort of dependency graph.

<example type="good">
Phase 3: Feature — Project Proposal (J1, J2, J4)

Goal: Members can propose projects that auto-generate reviews

Journeys: J1 (propose), J2 (view list), J4 (auto-review)

### 3a. Acceptance Tests (Red)

- [ ] T016 Copy Gherkin from quickstart.md "Feature: Project Proposal" → `test/acceptance/project_proposal.feature`
- [ ] T017 Write step definitions in `test/steps/project_steps`:
  - ":user creates a project :title in the :category category" → create via API
  - "the project should have status :status" → assert custom field

### 3b. Integration Tests (Red)

- [ ] T019 `test/integration/j1_project_proposal_test` — J1: arrange seed, act create_project!, assert proposed + auto-review
- [ ] T020 [P] `test/integration/j2_project_listing_test` — J2: arrange multiple projects, act query, assert visible with status

### 3c. Unit Tests (Red)

Capabilities: Project Creation, Project Listing (from plan.md)

- [ ] T022 [P] `test/models/review_test` — validations, associations, enums
- [ ] T023 [P] `test/lib/project_service_test` — .create_review(project): creates record with defaults

### 3d. Implementation (Green)

- [ ] T025 Implement project service — create_review, project_status
- [ ] T026 Wire creation hook to auto-create review
- [ ] T027 Add status to serializer

Checkpoint: `[runnable test command for this feature]`
</example>

<example type="bad">
Phase 1: Project Proposal
  Tasks:
    - Implement project service
    - Write tests
  Exit Criteria: Projects work correctly.
(Problem: No Gherkin reference. No 3-layer structure. No test contracts. Exit criteria is not a runnable command.)
</example>
</instruction>

## Development Phases

### Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project skeleton and shared test infrastructure

- [ ] T001 Create project structure per plan.md Project Structure
- [ ] T002 [P] Create seed helpers from quickstart.md Dev/test seed table
- [ ] T003 [P] Create shared step definitions from quickstart.md Step Definition Conventions
- [ ] T004 [P] Configure test framework and acceptance test runner

**Checkpoint**: Project loads, seed helpers work, acceptance runner executes empty features

---

### Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Database, models, fabricators/factories that ALL features depend on

**CRITICAL**: No feature work can begin until this phase is complete

- [ ] T005 Create data layer from data-model.md (migrations, models, validations)
- [ ] T006 [P] Create test factories/fabricators for all entities
- [ ] T007 [P] Create shared test helpers

**Checkpoint**: Models exist, factories work, shared helpers callable

---

<!--
  ============================================================================
  PHASE 3+: ONE PHASE PER GHERKIN FEATURE

  For each Gherkin feature in quickstart.md BDD Scenarios, create a phase.
  Within each phase, tasks follow this order:

  ┌─────────────────────────────────────────────────────────────────┐
  │ 1. ACCEPTANCE TESTS (Red)                                       │
  │    - Copy the Gherkin feature from quickstart.md BDD Scenarios  │
  │      into the acceptance test file from the Test File Map       │
  │    - Write step definitions that connect each Gherkin step to   │
  │      executable code (HTTP calls, service calls, assertions)    │
  │                                                                 │
  │ 2. INTEGRATION TESTS (Red)                                      │
  │    - For each journey (J1, J2...) covered by this feature,      │
  │      read the journey statement from spec.md                    │
  │    - Convert Given/When/Then to arrange/act/assert              │
  │    - Test through service layer directly (no HTTP)              │
  │                                                                 │
  │ 3. UNIT TESTS (Red)                                             │
  │    - Find capability tree features in plan.md whose Supports    │
  │      field includes this phase's journeys                       │
  │    - For each: write model/lib specs from inputs/outputs/       │
  │      behavior                                                   │
  │                                                                 │
  │ 4. IMPLEMENTATION (Green)                                       │
  │    - Make all tests green, ordered by dependency:               │
  │      a. Data layer (migrations, models)                         │
  │      b. Business logic (services, libs)                         │
  │      c. Interface layer (controllers, routes, serializers)      │
  │      d. Wiring (hooks, extensions, event subscriptions)         │
  │                                                                 │
  │ 5. CHECKPOINT                                                   │
  │    - Run all tests for this feature                             │
  │    - All green → feature complete                               │
  └─────────────────────────────────────────────────────────────────┘
  ============================================================================
-->

### Phase 3: Feature — [Name from Gherkin Feature] ([Journey IDs])

**Goal**: [One sentence describing what this feature enables]

**Journeys**: [J1 (description), J2 (description), ...]

#### 3a. Acceptance Tests (Red)

- [ ] T0XX Copy Gherkin from quickstart.md "[Feature Name]" → `[acceptance test path from Test File Map]`
- [ ] T0XX Write step definitions in `[step file path]`:
  - "[step text]" → [action description]
  - "[step text]" → [assertion description]

#### 3b. Integration Tests (Red)

- [ ] T0XX `[integration test path]` — J1: [Given/When/Then from spec.md → arrange/act/assert]
- [ ] T0XX [P] `[integration test path]` — J2: [Given/When/Then → arrange/act/assert]

#### 3c. Unit Tests (Red)

Capabilities: [Capability names from plan.md]

- [ ] T0XX [P] `[unit test path]` — [model/lib validations, associations, methods]
- [ ] T0XX [P] `[unit test path]` — [service method: inputs → outputs]

#### 3d. Implementation (Green)

- [ ] T0XX Implement [data layer]
- [ ] T0XX Implement [business logic]
- [ ] T0XX Wire [interface + hooks]

**Checkpoint**: `[runnable test command for this feature]`

---

[Continue with more feature phases...]

</implementation-roadmap>

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — BLOCKS all features
- **Phases 3+ (Features)**: All depend on Phase 2 completion
  - [Document inter-feature dependencies here]
- **Final Phase (Polish)**: Depends on all features complete

### Within Each Feature Phase

1. Acceptance tests (Red) — write `.feature` file + step definitions
2. Integration tests (Red) — write journey-level specs
3. Unit tests (Red) — write model/lib specs
4. Implementation (Green) — make all tests pass, ordered: data → logic → interface → wiring
5. Checkpoint — run all specs for this feature, all green

### Parallel Opportunities

- All [P] tasks within a phase can run in parallel (different files)
- Integration tests within a phase can run in parallel with each other
- Unit tests within a phase can run in parallel with each other
- Step definition files can be written in parallel (different step files)

---

<test-strategy>
<instruction>
The test strategy connects PRD journeys (what to verify) to Gherkin scenarios (how to verify) via three testing layers:

1. **Acceptance layer (per feature)**: Gherkin `.feature` files from quickstart.md BDD Scenarios, executed via acceptance test runner. Proves the full stack is wired.

2. **Integration layer (per journey)**: Journey-level tests at the service layer. Proves business logic without HTTP overhead.

3. **Unit layer (per capability)**: Model/lib specs from the capability tree. Proves each component in isolation.

Do NOT duplicate Gherkin scenarios here — they live in quickstart.md. This section defines:
- How the 3-layer cycle works for this project
- Project-specific test conventions (frameworks, patterns, file locations)
- Edge cases and error scenarios that individual task contracts should cover

<example type="good">
3-Layer Cycle:
  1. Phase starts → copy Gherkin from quickstart.md, write step definitions (Red)
  2. Write integration tests from journey Given/When/Then (Red)
  3. Write unit tests from capability tree (Red)
  4. Implement: data → logic → interface → wiring (Green)
  5. Checkpoint: run all feature tests, all green

Test conventions:
  - Acceptance tests: test/acceptance/ (.feature files + step definitions)
  - Integration tests: test/integration/j{N}_{name}
  - Unit tests: test/models/, test/lib/
  - Each checkpoint commit includes all 3 layers + implementation
</example>

<example type="bad">
Test Pyramid:
  Unit: 70%, Integration: 20%, E2E: 10%
Coverage Requirements:
  Line coverage: 80% minimum
(Problem: Abstract ratios and coverage percentages don't tell an agent what tests to write. The Gherkin scenarios and capability tree do.)
</example>
</instruction>

## 3-Layer Test Cycle

[Describe the concrete testing workflow for this project: what frameworks are used, where test files live, how to run them, and what constitutes a passing phase.]

## Test Conventions

- **Acceptance tests**: [File location, framework, how to run]
- **Integration tests**: [File location, framework, how to run]
- **Unit tests**: [File location, framework, how to run]
- **Mocking**: [What to mock, what libraries to use]
- **Commit cadence**: [Each checkpoint = one commit with all layers + implementation]

## Edge Cases and Error Scenarios

[List edge cases and error scenarios that task contracts should cover. These apply across multiple phases — not tied to a single journey.]

- [Edge case 1 — what happens when X]
- [Error scenario 1 — what happens when Y fails]

## Test Generation Guidelines

[Project-specific instructions for the agent writing tests: naming conventions, assertion patterns, test data setup, what to avoid.]

</test-strategy>

---

## Notes

- [P] tasks = different files, no dependencies
- Verify tests fail (Red) before implementing (Green)
- Commit after each completed sub-section (3a, 3b, 3c, 3d)
- Stop at any checkpoint to validate feature independently
- All Gherkin features are copied verbatim from quickstart.md BDD Scenarios
- Step definitions connect Gherkin to executable code
- Refer to `docs/testing-patterns.md` for project-specific test conventions

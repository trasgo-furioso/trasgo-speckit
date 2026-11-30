# Tasks: Gherkin Tasks Evolution

**Input**: Design documents from `/specs/003-gherkin-tasks-evolution/`

**Prerequisites**: plan.md (required), spec.md (required for journeys)

## Dependency Chain

### Foundation Layer (Phase 1)
No dependencies — built first.

- **plan-template**: Defines quickstart section structure with Gherkin, seed table, task generation pattern, test file map (supports J1, J2, J3, J4, J5, J7)

### Command Layer (Phase 2)
- **plan-command**: Depends on [plan-template]. Overrides default plan command to enforce Gherkin quickstart and read testing-patterns.md (supports J1, J2, J3, J4, J5)

### Consumption Layer (Phase 3)
- **tasks-template**: Depends on [plan-template]. Defines 3-layer phase structure consuming quickstart Gherkin (supports J6, J7)
- **tasks-command**: Depends on [tasks-template]. References quickstart as required input (supports J6, J7)

### Integration Layer (Phase 4)
- **preset-manifest**: Depends on [plan-command]. Registers new plan command in preset.yml (supports J1-J7)

---

## Development Phases

### Phase 1: Plan Template — Quickstart Section
**Journey**: J1 (Gherkin features in quickstart), J2 (seed table), J3 (task generation pattern), J5 (graceful degradation)

**Entry Criteria**: Current plan-template.md readable

**BDD**:
- [X] Write failing verification test `tests/plan-template-quickstart.sh`
      Contract: Read resolved plan-template.md → grep for quickstart section → assert contains "BDD Scenarios" heading, "Dev/test seed" heading, "Task Generation Pattern" heading, "Test File Map" heading; assert Gherkin instruction block with Feature/Scenario/Given/When/Then keywords; assert 3-layer ordering (acceptance → integration → unit)

**TDD**:
- [X] Add quickstart instruction block to plan-template.md Phase 1 section
      Contract: plan-template.md Phase 1 "Create quickstart" section → replaces 5-bullet thin instructions with structured quickstart requirements including: (1) Dev/test seed table, (2) Task Generation Pattern with 3-layer architecture, (3) BDD Scenarios with Gherkin .feature content per journey group, (4) Test File Map, (5) Step definition conventions section; instruction block must specify "read docs/testing-patterns.md if exists" and "use conceptual placeholders if absent"
- [X] Add Gherkin scenario generation instructions to quickstart section
      Contract: quickstart instruction block → contains explicit rule: "For each journey group, generate a Gherkin Feature block with Background (seed data loading), one Scenario per journey, Given/When/Then steps derived from journey contracts"; includes good/bad examples showing concrete Gherkin vs vague acceptance criteria
- [X] Add seed table generation instructions to quickstart section
      Contract: quickstart instruction block → contains rule: "Extract entities from data-model.md and journey preconditions; generate markdown table with Entity, Seed, Notes columns"; includes example table
- [X] Add task generation pattern instructions to quickstart section
      Contract: quickstart instruction block → contains the canonical 3-layer pattern definition: "Acceptance (Gherkin .feature + step definitions) → Integration (service-level, no HTTP) → Unit (model/lib isolation) → Implementation (make tests green)"; includes worked example showing one journey through all 4 layers
- [X] Add test file map instructions to quickstart section
      Contract: quickstart instruction block → contains rule: "Generate a markdown table mapping file paths to test layers and journey IDs"; includes example table with Layer, File, Covers columns
- [X] Add testing-patterns.md integration instructions
      Contract: quickstart instruction block → contains rule: "IF docs/testing-patterns.md exists, read it and apply its framework conventions, directory structure, and helper patterns to step definitions and file paths. IF absent, use stack-agnostic conceptual placeholders (e.g., 'test/acceptance/{feature}.feature' instead of 'spec/acceptance/{feature}.feature')"

**Exit**: `grep -q "BDD Scenarios" preset/templates/plan-template.md && grep -q "Task Generation Pattern" preset/templates/plan-template.md && grep -q "Dev/test seed" preset/templates/plan-template.md && grep -q "Test File Map" preset/templates/plan-template.md && grep -q "testing-patterns.md" preset/templates/plan-template.md && echo "PASS"`

---

### Phase 2: Plan Command Override
**Journey**: J1 (Gherkin features), J4 (testing patterns integration), J5 (graceful degradation)

**Entry Criteria**: Phase 1 complete (plan-template.md has quickstart section)

**BDD**:
- [X] Write failing verification test `tests/plan-command-exists.sh`
      Contract: Check preset/commands/speckit.plan.md exists → assert file present; grep for "testing-patterns.md" → assert command instructs agent to read it; grep for "quickstart" → assert command references quickstart generation with Gherkin requirement

**TDD**:
- [X] Create plan command override `preset/commands/speckit.plan.md`
      Contract: Start from spec-kit default plan command (templates/commands/plan.md) → add to Outline step 2 "Load context": instruction to read `docs/testing-patterns.md` if it exists; add to Phase 1 step 3 "Create quickstart": instruction to follow the enriched quickstart section in plan-template.md, enforce Gherkin scenario generation for every journey group, enforce 3-layer test architecture, apply testing-patterns.md conventions if loaded (conceptual placeholders if not)
- [X] Add quickstart enforcement to plan command Phase 1
      Contract: Plan command Phase 1 step 3 → replaces generic "Create quickstart validation guide" with explicit requirements: "Generate quickstart.md following the structure in the plan template's quickstart section. MUST include: BDD Scenarios (Gherkin .feature content), Dev/test seed table, Task Generation Pattern (3-layer), Test File Map, Step definition conventions. Apply conventions from docs/testing-patterns.md if loaded."
- [X] Register plan command in preset.yml
      Contract: preset.yml provides section → contains new entry with type "command", name "speckit.plan", file "commands/speckit.plan.md", replaces "speckit.plan"

**Exit**: `test -f preset/commands/speckit.plan.md && grep -q "testing-patterns.md" preset/commands/speckit.plan.md && grep -q "speckit.plan" preset/preset.yml && echo "PASS"`

---

### Phase 3: Tasks Template — 3-Layer Phase Structure
**Journey**: J6 (tasks consume quickstart Gherkin), J7 (test file path references)

**Entry Criteria**: Phase 1 complete (plan-template quickstart section defines the structure tasks will consume)

**BDD**:
- [X] Write failing verification test `tests/tasks-template-layers.sh`
      Contract: Read preset/templates/tasks-template.md → assert contains "Acceptance Tests" or "acceptance" layer instruction; assert contains "Integration Tests" or "integration" layer instruction; assert contains "Unit Tests" or "unit" layer instruction; assert contains instruction to read quickstart.md BDD Scenarios; assert phase structure shows 4 sub-sections per feature

**TDD**:
- [X] Rewrite tasks-template.md phase structure to 3-layer + implementation
      Contract: Current 2-layer BDD/TDD phase structure → replaced with 4-sub-section structure per feature phase: (a) Acceptance Tests — copy Gherkin from quickstart BDD Scenarios, write step definitions; (b) Integration Tests — convert journey Given/When/Then to arrange/act/assert at service level; (c) Unit Tests — write model/lib specs from capability tree features; (d) Implementation — make all tests green ordered by dependency
- [X] Add quickstart consumption instructions to tasks-template
      Contract: tasks-template.md instruction block → contains explicit rule: "Read quickstart.md BEFORE generating tasks. For each Gherkin Feature in quickstart's BDD Scenarios section, create one phase. The feature's Scenarios drive acceptance tasks, the journeys drive integration tasks, the capability tree features drive unit tasks."
- [X] Add task ID and parallel marker format
      Contract: tasks-template.md → defines format: sequential IDs (T001, T002...), [P] marker for parallelizable tasks (different files, no dependencies), exact file paths in descriptions
- [X] Add prerequisite reference to quickstart.md
      Contract: tasks-template.md Prerequisites line → lists quickstart.md as required (not optional): "plan.md (required), spec.md (required for journeys), quickstart.md (required for BDD scenarios and test patterns)"
- [X] Update dependency section format
      Contract: tasks-template.md dependency section → includes "Phase Dependencies" (which phases block which), "Within Each Feature Phase" (acceptance → integration → unit → implementation ordering), and "Parallel Opportunities" (which tasks across phases can run concurrently)

**Exit**: `grep -q "quickstart.md" preset/templates/tasks-template.md && grep -q "Acceptance" preset/templates/tasks-template.md && grep -q "Integration" preset/templates/tasks-template.md && grep -q "Unit" preset/templates/tasks-template.md && echo "PASS"`

---

### Phase 4: Tasks Command — Quickstart as Required Input
**Journey**: J6 (tasks consume quickstart), J7 (test file paths)

**Entry Criteria**: Phase 3 complete (tasks-template has 3-layer structure)

**BDD**:
- [X] Write failing verification test `tests/tasks-command-quickstart.sh`
      Contract: Read preset/commands/speckit.tasks.md → assert "quickstart.md" appears in Required documents (not Optional); assert command instructs agent to read quickstart BDD Scenarios and Task Generation Pattern; assert command instructs agent to generate one phase per Gherkin Feature

**TDD**:
- [X] Update tasks command to list quickstart.md as required
      Contract: speckit.tasks.md "Load design documents" section → moves quickstart.md from Optional to Required list: "Required: plan.md, spec.md, quickstart.md (BDD scenarios and test patterns)"
- [X] Add quickstart consumption workflow to tasks command
      Contract: speckit.tasks.md "Execute task generation workflow" section → adds steps: "Extract from quickstart.md: BDD Scenarios (Gherkin features), Task Generation Pattern (3-layer ordering), Dev/test seed table, Test File Map"; "For each Gherkin Feature in BDD Scenarios, create one phase with 4 sub-sections following the Task Generation Pattern"
- [X] Update phase generation rules for 3-layer structure
      Contract: speckit.tasks.md Phase Generation Rules → replaces BDD/TDD 2-layer rules with 4-sub-section rules: each phase has (a) Acceptance tasks — copy .feature, write step defs; (b) Integration tasks — journey-level service tests; (c) Unit tasks — model/lib specs from capability tree; (d) Implementation tasks — make green ordered by dependency; checkpoint command at end

**Exit**: `grep -q "Required.*quickstart" preset/commands/speckit.tasks.md && grep -q "BDD Scenarios" preset/commands/speckit.tasks.md && grep -q "Task Generation Pattern" preset/commands/speckit.tasks.md && echo "PASS"`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Plan Template)**: No dependencies — start immediately
- **Phase 2 (Plan Command)**: Depends on Phase 1 (needs enriched template to reference)
- **Phase 3 (Tasks Template)**: Depends on Phase 1 (needs to know quickstart structure to consume)
- **Phase 4 (Tasks Command)**: Depends on Phase 3 (needs 3-layer template structure)

**Note**: Phases 2 and 3 can proceed in parallel after Phase 1 completes.

### Within Each Phase

1. BDD verification script (Red) — write the check that proves the phase deliverable exists and has required content
2. TDD tasks (sequential) — each modifies the target file
3. Exit command — run verification, all green

### Parallel Opportunities

- Phase 2 (Plan Command) and Phase 3 (Tasks Template) are independent after Phase 1
- Within Phase 1, seed table and test file map TDD tasks are independent [P]

---

## Test Strategy

### BDD/TDD Cycle

This is a **preset project** — deliverables are markdown files, not application code. "Tests" are content verification scripts that grep for required sections and keywords.

1. Phase starts → write shell script that checks target file for required content (must fail initially)
2. TDD task → edit the target markdown file to add required section → verify grep passes
3. All TDD tasks done → run exit command → all greps pass
4. Phase complete

### Test Conventions

- **Verification scripts**: `tests/*.sh` — bash scripts using grep/test to verify file content
- **Template files**: `preset/templates/*.md` — markdown templates with instruction blocks
- **Command files**: `preset/commands/*.md` — skill definitions with YAML frontmatter
- **How to run**: `bash tests/<script>.sh` — returns "PASS" or non-zero exit

### Edge Cases and Error Scenarios

- Plan template must remain valid when appended to spec-kit base template (preset resolution stack)
- Tasks template must handle projects with only 1 journey group (single phase)
- Quickstart section must work when data-model.md doesn't exist (seed table uses journey preconditions only)
- Plan command must not error when docs/testing-patterns.md is absent

### Test Generation Guidelines

- Verify section presence by heading text, not line numbers (templates change)
- Use `grep -q` for boolean checks, `grep -c` for count checks
- Chain with `&&` for all-must-pass, use descriptive echo on success

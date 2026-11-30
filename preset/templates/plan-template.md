# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]

**Input**: Feature specification from `/specs/[###-feature-name]/spec.md`

**Note**: This template is filled in by the `__SPECKIT_COMMAND_PLAN__` command; its definition describes the execution workflow.

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]

**Primary Dependencies**: [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]

**Storage**: [if applicable, e.g., PostgreSQL, CoreData, files or N/A]

**Testing**: [e.g., pytest, XCTest, cargo test or NEEDS CLARIFICATION]

**Target Platform**: [e.g., Linux server, iOS 15+, WASM or NEEDS CLARIFICATION]

**Project Type**: [e.g., library/cli/web-service/mobile-app/compiler/desktop-app or NEEDS CLARIFICATION]

**Performance Goals**: [domain-specific, e.g., 1000 req/s, 10k lines/sec, 60 fps or NEEDS CLARIFICATION]

**Constraints**: [domain-specific, e.g., <200ms p95, <100MB memory, offline-capable or NEEDS CLARIFICATION]

**Scale/Scope**: [domain-specific, e.g., 10k users, 1M LOC, 50 screens or NEEDS CLARIFICATION]

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

[Gates determined based on constitution file]

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (__SPECKIT_COMMAND_PLAN__ command output)
├── research.md          # Phase 0 output (__SPECKIT_COMMAND_PLAN__ command)
├── data-model.md        # Phase 1 output (__SPECKIT_COMMAND_PLAN__ command)
├── quickstart.md        # Phase 1 output (__SPECKIT_COMMAND_PLAN__ command)
├── contracts/           # Phase 1 output (__SPECKIT_COMMAND_PLAN__ command)
└── tasks.md             # Phase 2 output (__SPECKIT_COMMAND_TASKS__ command - NOT created by __SPECKIT_COMMAND_PLAN__)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |

---

<functional-decomposition>
<instruction>
Now think about CAPABILITIES (what the system DOES), not code structure yet.

Step 1: Identify high-level capability domains
- Think: "What major things does this system do?"
- Examples: Data Management, Core Processing, Presentation Layer

Step 2: For each capability, enumerate specific features
- Use explore-exploit strategy:
  * Exploit: What features are REQUIRED for core value?
  * Explore: What features make this domain COMPLETE?

Step 3: For each feature, define:
- Description: What it does in one sentence
- Inputs: What data/context it needs
- Outputs: What it produces/returns
- Behavior: Key logic or transformations
- Supports: Which PRD journey IDs (J1, J2, ...) this feature helps satisfy. Every feature must reference at least one journey. If a feature supports no journey, question whether it's needed.

<example type="good">
Capability: Data Validation
  Feature: Schema validation
    - Description: Validate JSON payloads against defined schemas
    - Inputs: JSON object, schema definition
    - Outputs: Validation result (pass/fail) + error details
    - Behavior: Iterate fields, check types, enforce constraints

  Feature: Business rule validation
    - Description: Apply domain-specific validation rules
    - Inputs: Validated data object, rule set
    - Outputs: Boolean + list of violated rules
    - Behavior: Execute rules sequentially, short-circuit on failure
</example>

<example type="bad">
Capability: validation.js
  (Problem: This is a FILE, not a CAPABILITY. Mixing structure into functional thinking.)

Capability: Validation
  Feature: Make sure data is good
  (Problem: Too vague. No inputs/outputs. Not actionable.)
</example>
</instruction>

## Capability Tree

### Capability: [Name]
[Brief description of what this capability domain covers]

#### Feature: [Name]
- **Description**: [One sentence]
- **Inputs**: [What it needs]
- **Outputs**: [What it produces]
- **Behavior**: [Key logic]
- **Supports**: [J1, J2 — PRD journey IDs this feature helps satisfy]

#### Feature: [Name]
- **Description**:
- **Inputs**:
- **Outputs**:
- **Behavior**:
- **Supports**: [Journey IDs]

### Capability: [Name]
...

</functional-decomposition>

---

<journey-contracts>
<instruction>
Map each PRD user journey (J1, J2, ...) to a testable contract. This bridges the PRD's user-facing scenarios to concrete test specifications that the tasks template will expand into executable tests.

For each journey, define:
- **Tier**: API (headless integration test) or Playwright (browser-based E2E test)
- **Setup**: Preconditions that must exist before the test runs (data, state)
- **Action**: The HTTP request or browser interaction that triggers the behavior
- **Assert**: The observable result — status code + response shape, or DOM state

The contract must be specific enough for an agent to write a test skeleton, but not so detailed that it prescribes implementation. It answers: "what do I assert against?"

<example type="good">
### J1: Uploaded content survives deploy
- **Tier**: API (RSpec request spec)
- **Setup**: Create account, upload avatar via POST /api/v1/profile with image
- **Action**: GET /rails/active_storage/blobs/redirect/{signed_id}/{filename}
- **Assert**: Response 302, Location header points to storage URL (not /app/login)

### J2: Upload routes to partner's storage
- **Tier**: API (RSpec request spec)
- **Setup**: Create PlatformApp with bucket, create account linked to it
- **Action**: Upload attachment via POST /api/v1/accounts/{id}/conversations/{id}/messages with file
- **Assert**: Blob service_name == 'clara_spaces', storage PUT to correct bucket with storage/ prefix
</example>

<example type="bad">
### J1: Uploads work
- **Tier**: API
- **Assert**: It works
(Problem: No setup, no action, no concrete assertion. An agent can't write a test from this.)

### J1: Uploaded content survives deploy
- **Tier**: API
- **Setup**: Seed the test database with fixtures, configure MultiTenantStorageService with mock S3 client, stub PlatformAppExtension.bucket_for...
(Problem: Too implementation-heavy. The contract defines WHAT to assert, not HOW to set up mocks. Leave setup details to the tasks.)
</example>
</instruction>

## Journey Contracts

### J1: [Journey title from PRD]
- **Tier**: [API / Playwright]
- **Setup**: [Preconditions — data and state]
- **Action**: [Request or interaction]
- **Assert**: [Observable result — status, response shape, or DOM state]

### J2: [Journey title from PRD]
- **Tier**:
- **Setup**:
- **Action**:
- **Assert**:

</journey-contracts>

---

<structural-decomposition>
<instruction>
NOW think about code organization. Map capabilities to actual file/folder structure.

Rules:
1. Each capability maps to a module (folder or file)
2. Features within a capability map to functions/classes
3. Use clear module boundaries - each module has ONE responsibility
4. Define what each module exports (public interface)

The goal: Create a clear mapping between "what it does" (functional) and "where it lives" (structural).

<example type="good">
Capability: Data Validation
  → Maps to: src/validation/
    ├── schema-validator.js      (Schema validation feature)
    ├── rule-validator.js         (Business rule validation feature)
    └── index.js                  (Public exports)

Exports:
  - validateSchema(data, schema)
  - validateRules(data, rules)
</example>

<example type="bad">
Capability: Data Validation
  → Maps to: src/utils.js
  (Problem: "utils" is not a clear module boundary. Where do I find validation logic?)

Capability: Data Validation
  → Maps to: src/validation/everything.js
  (Problem: One giant file. Features should map to separate files for maintainability.)
</example>
</instruction>

## Repository Structure

```
project-root/
├── src/
│   ├── [module-name]/       # Maps to: [Capability Name]
│   │   ├── [file].js        # Maps to: [Feature Name]
│   │   └── index.js         # Public exports
│   └── [module-name]/
├── tests/
└── docs/
```

## Module Definitions

### Module: [Name]
- **Maps to capability**: [Capability from functional decomposition]
- **Responsibility**: [Single clear purpose]
- **File structure**:
  ```
  module-name/
  ├── feature1.js
  ├── feature2.js
  └── index.js
  ```
- **Exports**:
  - `functionName()` - [what it does]
  - `ClassName` - [what it does]

</structural-decomposition>

---

<quickstart-guide>
<instruction>
Generate quickstart.md as the executable validation guide AND the source of truth for task generation. This is NOT a thin prerequisites-and-run document — it defines the BDD scenarios, seed data, test architecture, and file map that the tasks command consumes directly.

**IMPORTANT**: IF `docs/testing-patterns.md` exists in the project root, read it FIRST. Apply its framework conventions, directory structure, helper patterns, and step definition style to all sections below. IF it does not exist, use stack-agnostic conceptual placeholders (e.g., `test/acceptance/{feature}.feature` instead of framework-specific paths).

The quickstart MUST contain ALL of the following sections:

### 1. Dev/test seed

Generate a markdown table mapping entities to test fixtures. Extract entities from data-model.md (if available) and journey preconditions from spec.md.

| Entity | Seed | Notes |
|--------|------|-------|
| [Entity name] | [Test value or fixture] | [Why needed] |

<example type="good">
| Entity | Seed | Notes |
|--------|------|-------|
| Site setting | `feature_enabled: true` | Plugin feature flag |
| Category | "Projects" | Topics here are treated as projects |
| User | `admin` (admin role) | Manager — can promote, archive |
| User | `alice` (regular) | Regular member |
</example>

### 2. Task Generation Pattern

Define the canonical 3-layer test architecture. This section tells the tasks command HOW to structure phases.

For each journey group (Gherkin Feature), tasks follow this order:

1. **Acceptance Tests** (Red) — Copy the Gherkin feature from BDD Scenarios below into a `.feature` file. Write step definitions that connect each Gherkin step to executable code (HTTP calls, service calls, assertions).

2. **Integration Tests** (Red) — For each journey (J1, J2...) covered by this feature, read the journey statement from spec.md. Convert Given/When/Then to arrange/act/assert. Test through the service layer directly (no HTTP overhead).

3. **Unit Tests** (Red) — Find capability tree features in plan.md whose Supports field includes this phase's journeys. For each: write model/lib specs from inputs, outputs, behavior, and validation rules.

4. **Implementation** (Green) — Make all tests green, ordered by dependency: data layer → business logic → interface layer → wiring.

5. **Checkpoint** — Run all specs for this feature. All green → feature complete.

<example type="good">
For J1 — Member proposes a project:

**Supporting capability** from plan.md:
> Feature: Project Creation (Supports: J1, J4)
> - Inputs: Title, body, user
> - Outputs: Record with status "proposed", auto-created review
> - Behavior: On creation, set status, create review record

**Acceptance**: Copy Gherkin feature → write step definitions (HTTP calls + assertions)
**Integration**: `test/integration/j1_project_proposal_test` — arrange seed, act via service, assert state
**Unit**: `test/models/project_test` — validations, associations, enums
**Implementation**: Migration → model → service → controller → wiring
</example>

### 3. BDD Scenarios

For each journey group, generate a Gherkin Feature block. These are the executable acceptance test specifications.

Rules:
- Group related journeys into Features (e.g., J1+J2+J4 if they share a workflow)
- Each Feature has a Background (seed data loading) and one Scenario per journey
- Given/When/Then steps are derived from journey contracts in plan.md
- Steps must be specific enough for an agent to write step definitions
- Use domain language, not implementation language

<example type="good">
### Feature: Project Proposal (J1, J2, J4)

```gherkin
Feature: Project proposal
  As a community member
  I want to propose a project
  So that it enters a visible decision-making process

  Background:
    Given the seed data is loaded

  Scenario: Creating a project auto-generates a review
    Given alice is logged in
    When alice creates a project "Build a garden" in the "Projects" category
      with body "We need green space in the courtyard"
    Then the project should have status "proposed"
    And a review record should exist with status "open"

  Scenario: Projects appear in the category with status badges
    Given a project "Build a garden" with status "proposed"
    And a project "Hire coach" with status "approved"
    When bob views the "Projects" category
    Then he should see both projects with their status labels
```
</example>

<example type="bad">
### Feature: Project stuff

```gherkin
Feature: Projects
  Scenario: It works
    Given the system is set up
    When a user does something
    Then it should work
```
(Problem: No specific steps, no domain language, no observable assertions. An agent can't write step definitions from this.)
</example>

### 4. Step Definition Conventions

Document how Gherkin steps connect to executable code. IF docs/testing-patterns.md exists, apply its conventions here. IF absent, use conceptual placeholders.

```
# Conceptual step definition pattern (replace with framework-specific syntax)
step "the seed data is loaded" → call seed helper function
step ":user is logged in" → authenticate as user
step ":user creates a [entity] :title" → create via API or service call, store reference
step "the [entity] should have [field] :value" → reload entity, assert field equals value
step "a [related entity] should exist with [field] :value" → find record, assert
step "the request should be rejected with :code" → assert error response
```

### 5. Test File Map

Generate a markdown table mapping test files to layers and journey coverage.

| File | Layer | Covers |
|------|-------|--------|
| `test/acceptance/{feature_name}.feature` | Acceptance | J1, J2, J4 |
| `test/integration/j1_{name}_test` | Integration | J1 |
| `test/integration/j2_{name}_test` | Integration | J2 |
| `test/models/{entity}_test` | Unit | J1, J4 |
| `test/lib/{service}_test` | Unit | J1, J2 |

Adjust paths based on docs/testing-patterns.md conventions if available.

</instruction>

## Quickstart Validation Guide

[Generated by the plan command following the structure above]

</quickstart-guide>

<prd-method>
# Problem Requirements Document (PRD) Template

This template teaches you (AI or human) how to capture the **problem space** before jumping to solutions. It produces a structured PRD that feeds into `docs/plan-template.md` for solution design.

## Core Principles

1. **Problem before solution**: Describe WHAT hurts and WHO it hurts — never HOW to fix it
2. **Specificity over generality**: Concrete pain points, named personas, measurable outcomes
3. **Challenge vagueness**: Push back on "all users", "better experience", "and more" — demand specifics
4. **Jobs to Be Done**: Frame everything as user motivations, not system features

## Document Pipeline

```
prd.md (this template)     → Problem space: pain, personas, outcomes, testable journeys
  ↓
plan.md (plan-template)    → Solution space: capabilities, journey contracts, architecture, risks
  ↓
tasks.md (tasks-template)  → Execution: BDD phases (journey tests), TDD tasks (unit contracts)
```
</prd-method>

---

## Problem Statement

**Pain Point**: The plan command generates a thin quickstart (prerequisites, setup commands, expected outcomes) that lacks the structure the tasks template needs. The tasks template expects quickstart to be the source of truth for Gherkin acceptance scenarios, seed data, task generation patterns, and test file maps. When `/speckit-plan` runs today, the quickstart it produces does not contain Gherkin `.feature` files, does not define the 3-layer test architecture (acceptance → integration → unit), and does not provide a task generation pattern. This forces manual crafting of quickstart before `/speckit-tasks` can generate properly structured task phases.

---

**Who**:
- **Preset author** (sole maintainer of trasgo-speckit) — must manually rewrite quickstart after every `/speckit-plan` run to add Gherkin scenarios, seed tables, step definitions, and task generation patterns before `/speckit-tasks` can produce usable output

---

**Current Alternatives**: Manually craft the quickstart with Gherkin scenarios and task generation patterns after `/speckit-plan` generates the thin default version, then rewrite the tasks template to consume it. This was done for the `decide` project and took significant iteration to get right.

---

**Desired Outcome**: When `/speckit-plan` completes, the quickstart it generates contains everything the tasks command needs — Gherkin `.feature` files for every journey group, seed data tables, a task generation pattern defining the 3-layer test order, and a test file map — without manual editing. The quickstart structure is stack-agnostic; project-specific conventions come from `docs/testing-patterns.md` when available.

---

## Jobs to Be Done

- When I run `/speckit-plan` on a new feature, I want the quickstart to always contain Gherkin `.feature` files with concrete scenarios for every journey group in the spec, so the tasks command has executable acceptance tests to work from.
- When I run `/speckit-plan`, I want the quickstart to include actionable step definitions, seed data tables, and a task generation pattern, so the tasks command knows how to structure phases and what test infrastructure to build first.
- When I run `/speckit-plan`, I want the quickstart to enforce the 3-layer test architecture (acceptance via Gherkin, integration via service-level tests, unit via model/lib tests) regardless of tech stack, so every project follows the same testing methodology.
- When my project has `docs/testing-patterns.md`, I want the plan command to read it and apply its conventions to the step definitions and test architecture, so the generated quickstart matches established project patterns.
- When I run `/speckit-tasks` after planning, I want it to consume the quickstart's Gherkin scenarios and task generation pattern directly, so the generated tasks follow the 3-layer structure automatically.

---

## User Journeys

- **J1**: Given a spec with multiple user journeys (J1-JN), when `/speckit-plan` generates quickstart, then quickstart contains a Gherkin `.feature` file for each journey group with Background, Scenarios, and step placeholders.
- **J2**: Given a spec with journeys and entities, when `/speckit-plan` generates quickstart, then quickstart contains a seed data table mapping entities to test fixtures.
- **J3**: Given a spec with journeys, when `/speckit-plan` generates quickstart, then quickstart contains a task generation pattern section defining the 3-layer order: acceptance (Gherkin) → integration → unit → implementation.
- **J4**: Given `docs/testing-patterns.md` exists in the project, when `/speckit-plan` generates quickstart, then the step definitions and test file paths in quickstart follow the conventions from that document.
- **J5**: Given `docs/testing-patterns.md` does not exist, when `/speckit-plan` generates quickstart, then the Gherkin scenarios and 3-layer structure are still present, with stack-agnostic step placeholders.
- **J6**: Given a quickstart with Gherkin features and task generation pattern, when `/speckit-tasks` runs, then tasks.md contains one phase per Gherkin feature with acceptance tests first, followed by integration and unit tasks.
- **J7**: Given a quickstart with a test file map, when `/speckit-tasks` runs, then each task references specific test file paths from the map.

---

## Assumptions

1. The preset can override the plan command by adding a `speckit.plan` command to the preset's `commands/` directory — this would be new; the preset currently does not provide one and relies on the spec-kit default
2. Both the plan template and the plan command need changes — the template needs a richer quickstart section, and the command needs to enforce Gherkin + 3-layer output and read `docs/testing-patterns.md`
3. The tasks command is already a preset override and can be updated alongside the tasks template without affecting spec-kit defaults
4. When `docs/testing-patterns.md` does not exist, the quickstart degrades gracefully — Gherkin and 3-layer structure are still present but with conceptual, abstract instructions instead of stack-specific conventions
5. The vanilla plan command produced a rich quickstart in `decide` only because the plan template (with preset-appended sections) gave the agent enough context — this is not reliably reproducible without explicit instructions

---

# PRD Quality Checklist

Before finalizing, verify:

- [x] **Pain Point** describes a user-visible problem, not a solution
- [x] **Who** names specific personas with concrete impacts — not "all users"
- [x] **Current Alternatives** is honest — workarounds, nothing, or first occurrence
- [x] **Desired Outcome** is observable and measurable — no implementation language
- [x] **Jobs to Be Done** use the When/Want/So format with independent statements
- [x] **User Journeys** use Given/When/Then with observable "then" clauses
- [x] **User Journeys** are numbered (J1, J2, ...) and each is independent
- [x] **User Journeys** contain no implementation language (no endpoints, class names, config files)
- [x] **Assumptions** are falsifiable and relevant to scope decisions
- [x] No solution language leaked into any section (no class names, config files, or API endpoints)
- [x] A reader who knows nothing about the codebase can understand the problem

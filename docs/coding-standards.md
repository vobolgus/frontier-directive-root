# Coding standards

## Main rule

Optimize for **clarity and refactoring speed**, not cleverness.

## GDScript style

- Use **static typing** where practical.
- Use `snake_case` for variables and functions.
- Use `PascalCase` for class names.
- Use `SCREAMING_SNAKE_CASE` for constants.
- Keep one file focused on one concept.

## File organization

### Scripts

- `scripts/core/` for plain data-ish gameplay objects
- `scripts/managers/` for orchestration systems
- `scripts/bootstrap/` for startup scene logic
- `autoload/` only for truly global services

### Scenes

Each scene should have one clear purpose.

Bad:

- a giant `Main.tscn` with all logic embedded.

Good:

- scene root for composition,
- script files for logic,
- managers as separate nodes or scripts.

## Function rules

### Keep functions small and named by intent

Good examples:

- `get_best_task_for_colonist()`
- `can_claim_task()`
- `build_task_reason_string()`

Bad examples:

- `do_logic()`
- `update_everything()`

### Prefer pure helper functions when possible

Scoring, validation, and formatting helpers should avoid hidden side effects.

## State rules

- Make ownership clear.
- Avoid duplicated authoritative state.
- When in doubt, decide which system owns the truth.

Examples:

- `TaskManager` owns task state.
- `GameState` owns run-level state.
- a colonist owns only its current local status.

## Event rules

Use signals / event bus for broad notifications, not for every tiny call.

Good use:

- task completed,
- run ended,
- emergency started.

Bad use:

- every single internal helper step.

## Debugging standards

Every major system should expose human-readable debug info.

At minimum:

- current colonist task name,
- last failed task claim reason,
- open tasks by category,
- and last emergency trigger.

## Comment rules

Comment **why**, not **what**.

Good:

- why emergency tasks ignore normal travel penalties.

Bad:

- add 1 to score.

## Data rules

- Keep IDs lowercase and stable.
- Keep balancing data easy to diff.
- Avoid magic strings scattered across scripts.
- Prefer enums or constants for task states and job families.

## Refactor trigger

Refactor when:

- one script exceeds its purpose,
- the same logic appears in three places,
- or a feature cannot explain its own decisions in UI.

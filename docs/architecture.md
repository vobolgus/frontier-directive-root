# Architecture

## Architecture goal

Keep the project centered on one loop:

**designation -> task creation -> colonist choice -> movement/work -> delivery/result -> player response**

Everything else should support that loop.

## Immediate architecture target

The current repo already has data objects for `Colonist` and `ColonyTask`, but it still lacks a visible world.

The next implementation step is to connect:

- **world objects** that can be selected and designated,
- **colonist pawns** that move and animate in-world,
- **managers** that coordinate the simulation,
- **UI panels** that explain the simulation.

## Recommended scene layout for the next slice

```text
Main
├── WorldRoot
│   ├── Ground
│   ├── ResourceRoot
│   ├── BuildingRoot
│   ├── ColonistRoot
│   ├── EffectRoot
│   └── InputController
├── UIRoot
│   ├── TopBar
│   ├── BuildPalette
│   ├── ColonistRoster
│   ├── InspectorPanel
│   └── PauseMenu
└── Managers
    ├── TaskManager
    ├── ColonistManager
    ├── WorldManager (optional early helper)
    └── RunDirector
```

## Ownership rules

### `GameState`

Owns:

- global run resources
- selection ids
- alert state
- simple run flags

Do not let `GameState` become the place where all gameplay logic hides.

### `TaskManager`

Owns:

- task creation
- task state
- task scoring
- task claims
- task completion and cancellation hooks

### `ColonistManager`

Owns:

- colonist registry
- periodic task evaluation
- high-level need checks
- interrupt rules

### `RunDirector`

Add this when the world loop exists.

Owns:

- run timer
- phase changes
- storm countdown and activation
- win/loss checks

### `World objects`

Examples:

- resource nodes
- blueprints
- buildings
- beacon

World objects should:

- expose state visually,
- know how to create or invalidate tasks,
- and react to completion.

They should **not** perform colony-wide task selection logic.

## Colonist representation

Use a two-layer model:

- **Colonist data** for stats, needs, priorities, ids
- **Colonist pawn/node** for position, movement, animation, selection feedback

That keeps simulation readable without burying world logic inside pure data objects.

## Task lifecycle

```mermaid
stateDiagram-v2
    [*] --> Open
    Open --> Claimed: colonist reserves task
    Claimed --> InProgress: colonist reaches target and starts work
    InProgress --> Delivering: work produces a carried result
    Delivering --> Complete: result reaches stockpile or target
    Claimed --> Open: colonist drops claim
    InProgress --> Cancelled: target invalid / danger / interruption
    Open --> Cancelled: designation removed or target gone
```

## Immediate technical priorities

### Build now

- clickable resource nodes
- small colonist pawn scene
- task claim and movement loop
- simple stockpile delivery
- top bar and inspector
- run timer / storm countdown

### Delay until after the first fun run

- robust save/load
- complex pathfinding systems
- production queue breadth
- generalized building framework
- deep policy systems

## Data model guidance

### `ColonyTask`

Keep or extend fields such as:

- `id`
- `job_family`
- `target_id`
- `target_name`
- `urgency`
- `base_priority`
- `travel_cost`
- `danger_cost`
- `reserved_by`
- `state`
- `work_remaining`
- `reward_preview`
- `debug_reason`

### `Colonist`

Keep or extend fields such as:

- `id`
- `display_name`
- `work_priorities`
- `hunger`
- `rest`
- `safety`
- `current_task_id`
- `forced_task_id`
- `status_text`

## Selection and UI contract

The UI should always be able to ask:

- what is selected,
- what task each colonist is doing,
- why that task was chosen,
- and what threat is active or incoming.

If a system cannot answer those questions cleanly, simplify the system.

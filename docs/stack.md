# Stack choice

## Decision summary

**Chosen stack:**

- **Engine:** Godot 4.6.x
- **Language:** GDScript with static typing
- **Game type:** 2D colony / management sim
- **Target platforms:** desktop first, web later if the build stays smooth
- **Data format:** simple JSON for early content tables; migrate selected systems to Godot Resources later if needed
- **Version control:** Git + GitHub

## Why this stack

### 1. The project is UI-heavy and systems-heavy, not graphics-heavy

This game lives or dies on:

- work-priority UI,
- readable colonist state,
- quick iteration on tasks and economy,
- and a fast loop for trying new rules.

A 2D-first engine with good editor iteration speed is the right fit.

### 2. Typed GDScript is fast enough to iterate with and easy to read

This repo should optimize for:

- small-file iteration,
- readable gameplay code,
- low setup cost,
- and the ability to refactor quickly during pre-production.

### 3. Desktop-first removes avoidable scope risk

MVP should not worry about:

- touch input,
- controller-first UX,
- mobile battery / memory constraints,
- or console certification style concerns.

Build a strong PC prototype first.

## Constraints

### Lock the engine for the semester

Do not casually upgrade engine versions mid-course unless:

- a blocker bug forces it,
- a teammate confirms migration cost,
- and the repo is backed up first.

### Keep dependencies minimal

Avoid external plugins until the first playable exists.

Good rule:

- **Zero plugins** before vertical slice unless they solve a real blocker.

### Prefer simple project data

For the first version:

- keep jobs, resources, and buildings in readable data files,
- keep balancing visible,
- and do not hide critical numbers in deeply nested scenes.

## Folder expectations

- `autoload/` — globally available state and signals
- `scripts/core/` — plain gameplay data models
- `scripts/managers/` — orchestration systems
- `scenes/` — Godot scenes and UI
- `data/` — early-game content data
- `docs/` — source of truth for design and decisions

## Technical scope rules

### Do now

- simple pathfinding
- task queues
- priority grid UI
- designation tools
- resource accounting
- save / load later in the MVP

### Do later

- visual polish
- content breadth
- long tech tree
- advanced AI behaviors
- offline / idle progress while closed

### Do not do for MVP

- multiplayer
- ECS rewrite
- modding support
- simulation at huge map scales
- large combat encounters
- procedural world generation beyond a tiny map

## Quality bar for the stack

The stack is working for us if it lets us ship these milestones quickly:

1. one colonist can accept and finish one task,
2. multiple colonists can choose between tasks by priority,
3. the UI can explain task choice,
4. the colony can survive one crisis,
5. a run can end and award permanent progression.

# Frontier Directive

A small-scope **top-down incremental colony sim** about **assigning work, setting priorities, and keeping a fragile crew alive long enough to extract valuable archives**.

The player does not swing the axe directly. The player decides:

- what the crew should do,
- who should do it first,
- which jobs matter right now,
- what to build before the storm hits,
- and when to abandon normal work for emergency survival.

## Current project truth

The current repository is a **broad playable prototype shell**, not yet a fun or polished game.

What exists today:

- a real world scene with 3 visible colonists
- clickable food, wood, scrap, and data nodes
- task claiming, hauling, building, direct orders, and zone control
- shelter, campfire, stockpile, storm repair, and Archive Beacon objectives
- top bar, build palette, roster, inspector, pause menu, and result overlays
- placeholder sprites, hover/selection feedback, progress bars, and floating gains
- storm countdown, storm penalties, fail states, and beacon completion gates

What does **not** exist yet:

- a properly balanced or well-validated run
- strong visual cohesion beyond placeholder art
- enough toy value and threat clarity to reliably feel good
- a cleanly refactored architecture behind the prototype shell
- the confidence that the current loop creates "one more run" tension

The next job is to turn the current shell into a **small but genuinely fun run**.

## Locked direction

- **Camera:** top-down
- **Target run length:** 10–15 minutes
- **Genre target:** colony-management toy first, incremental run second
- **Tone:** harsh but readable survival extraction
- **Differentiator:** readable worker priorities plus direct intervention under pressure

## Active playable loop

The near-term version of the game should feel like this:

1. Land with 3 colonists and a few nearby resource nodes.
2. Designate bushes, trees, and scrap for collection.
3. Watch colonists claim work based on priorities and direct orders.
4. Haul materials into a stockpile.
5. Build a shelter and campfire before a visible storm arrives.
6. Survive the storm by reprioritizing labor.
7. Bank enough data and charge the Archive Beacon.
8. Extract and end the run.

If this loop is not fun, do not expand the game.

## Core pillars

1. **Colonists do the work**
2. **Priorities are the main strategy**
3. **Threats force reprioritization**
4. **The world must be readable at a glance**
5. **Scope stays student-sized**

## Immediate build order

Read these in order:

1. [docs/current-state-audit.md](docs/current-state-audit.md)
2. [docs/current-plan.md](docs/current-plan.md)
3. [docs/design.md](docs/design.md)
4. [docs/architecture.md](docs/architecture.md)
5. [docs/ui-guidelines.md](docs/ui-guidelines.md)
6. [TODO.md](TODO.md)
7. [AGENTS.md](AGENTS.md)

## Repo layout

```text
frontier_directive_root/
├── AGENTS.md
├── README.md
├── TODO.md
├── project.godot
├── autoload/
├── data/
├── docs/
│   ├── agents/
│   ├── architecture.md
│   ├── backlog.md
│   ├── current-plan.md
│   ├── current-state-audit.md
│   ├── design.md
│   ├── roadmap.md
│   ├── testing.md
│   └── ui-guidelines.md
├── scenes/
├── scripts/
└── tests/
```

## First success criteria

The first version worth showing should let a player say:

> I clicked resources, my colonists chose tasks for understandable reasons, I built the right things before the storm, and I barely escaped.

## What not to do yet

Do **not** spend time on these before the first fun run exists:

- large combat systems
- deep social simulation
- long tech trees
- multiple biomes
- save/load polish
- meta progression breadth
- procedural world maps
- content expansion for its own sake

## Build link

- Playable build: `TODO`

## Notes

This repo should now be treated as a **recovery-and-focus** project. The important work is no longer planning broad features. It is building one small, readable, high-pressure loop that proves the fantasy.

# AGENTS.md

This project uses a small set of specialized agents to keep the game moving toward **one fun, readable, student-sized colony run**.

## Project truth

The heart of **Frontier Directive** is:

> assign work, set priorities, survive visible pressure, and escape by making the right colony decisions.

## Current directive

The repo is no longer in broad ideation.

The current objective is to ship **one 10–15 minute top-down run** with this structure:

1. gather nearby resources,
2. stockpile them,
3. build shelter and campfire,
4. survive one visible storm,
5. repair or charge the beacon,
6. extract.

If a task does not help that loop, postpone it.

## Agent roster

- **Initiator** — [docs/agents/my-agent-initiator.md](docs/agents/my-agent-initiator.md)
- **Diagnostician** — [docs/agents/my-agent-diagnostician.md](docs/agents/my-agent-diagnostician.md)
- **Establisher** — [docs/agents/my-agent-establisher.md](docs/agents/my-agent-establisher.md)
- **Actor** — [docs/agents/my-agent-actor.md](docs/agents/my-agent-actor.md)
- **Learner** — [docs/agents/my-agent-learner.md](docs/agents/my-agent-learner.md)

Workflow overview: [docs/agents/workflow.md](docs/agents/workflow.md)

## Shared rules for every agent

1. Protect the **colonist task loop** first.
2. Prefer **clarity over realism**.
3. Prefer **one readable threat** over several weak ones.
4. Prefer **visible world feedback** over debug-only text.
5. Prefer **one finished menu** over four placeholder menus.
6. Do not add meta progression until a single run is fun.
7. Do not silently change scope without updating `docs/current-plan.md`, `TODO.md`, and `docs/backlog.md`.

## Current priority order

When trade-offs appear, preserve value in this order:

1. Colonist task clarity
2. Player control of priorities and direct orders
3. Reachable survival pressure
4. A complete run arc with an ending
5. Readable UI and visual feedback
6. Production depth and content breadth
7. Meta progression

## Required artifacts every cycle

Every slice should update these files when relevant:

- `docs/current-plan.md`
- `TODO.md`
- `docs/backlog.md`
- `docs/testing.md`

## Definition of done for the current milestone

A milestone is only done when:

- the build runs,
- the new feature is visible in the world,
- the player can understand why colonists behave that way,
- the feature supports the gather -> build -> survive -> escape loop,
- and the Learner can state what to test next.

## Default cycle

- **Initiator:** protects the loop and rejects drift
- **Diagnostician:** names the biggest fun/readability risk
- **Establisher:** turns the goal into concrete file-level tasks
- **Actor:** implements the smallest visible improvement
- **Learner:** playtests, ranks problems, and feeds them back

## Do not let the project drift into

- a direct-control action game,
- a passive idle game with invisible workers,
- a generic city-builder,
- or an over-scoped RimWorld clone.

This project should stay in the overlap of **worker management**, **readable survival pressure**, and **short-run colony extraction**.

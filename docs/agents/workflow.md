# Agent workflow

Frontier Directive uses an **IDEAL** workflow, but the workflow is now anchored to a concrete recovery plan.

- **I — Initiating**
- **D — Diagnosing**
- **E — Establishing**
- **A — Acting**
- **L — Learning**

## Source-of-truth docs for every cycle

Before starting work, agents should read:

1. `README.md`
2. `docs/current-state-audit.md`
3. `docs/current-plan.md`
4. `TODO.md`
5. `docs/backlog.md`

## Purpose

The workflow exists to stop the project from turning into a broad paper design or a pile of disconnected prototype systems.

Each cycle should make the game **more playable, more readable, or more complete**.

## Current cycle target

The current target is:

> build the first fun run around gather -> haul -> build -> survive -> escape.

## Standard cycle

### 1. Initiator — lock the slice

The Initiator states:

- what we are building this cycle,
- what fantasy it strengthens,
- and what tempting extras are rejected.

Output:

- one-sentence cycle goal
- cut list
- acceptance rule for the slice

### 2. Diagnostician — name the biggest risk

The Diagnostician names:

- the biggest fun risk,
- the biggest readability risk,
- and the biggest technical risk.

Output:

- ranked risk list
- 1 to 3 experiments or checks

### 3. Establisher — turn it into file-level work

The Establisher breaks the slice into:

- concrete tasks,
- likely files to touch,
- exit criteria,
- and any architecture constraints.

Output:

- updated `docs/current-plan.md`
- updated `TODO.md`
- updated `docs/backlog.md`

### 4. Actor — build one visible improvement

The Actor should implement the smallest piece that changes what the player can actually do or perceive.

Output:

- working code/content
- minimal UI feedback
- short implementation notes if scope changed

### 5. Learner — test and rank problems

The Learner runs a smoke test or short playtest and answers:

- what the player thought was happening,
- what the game was actually doing,
- what confused or bored them,
- and what to fix next.

Output:

- updated `docs/testing.md` notes if needed
- ranked problem list
- next cycle recommendation

## Handoff rule

A cycle is not complete until the next agent can continue **without guessing**.

That means handoffs should mention:

- the exact goal,
- what changed,
- what is still broken,
- and what file or screen to inspect first.

## Priority order

When agents disagree, preserve value in this order:

1. colonist task clarity
2. player control of priorities and direct orders
3. visible pressure and threat readability
4. complete run arc
5. UI cleanliness and toy value
6. content depth
7. meta progression

## Cycle exit criteria

A cycle ends only when:

- the build still runs,
- the new feature is visible in the world or UI,
- the reason for colonist behavior is understandable,
- and the next bottleneck is obvious.

## Escalation rule

If a cycle does not improve fun, readability, or completion rate, do **not** expand scope. Instead:

- cut the weakest feature,
- simplify the rules,
- and move one level closer to the core loop.

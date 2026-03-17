# Design guidelines

## Golden rule

**Do not add a feature unless it makes the colonist-management fantasy clearer, deeper, or more replayable.**

## Player-facing design rules

### 1. Colonists must feel visible

Every important resource change should come from a visible colonist action.

Bad:

- resource numbers increasing invisibly.

Good:

- a colonist hauling wood to storage,
- a colonist cooking meals,
- a colonist repairing the generator.

### 2. Priorities must matter more than clicking speed

The fun should come from planning labor, not from spamming commands.

### 3. The UI must explain the simulation

Players should be able to inspect:

- what a colonist is doing,
- what they wanted to do,
- what blocked them,
- and how to change the result.

### 4. Crises should create labor puzzles

Threats should ask:

- who should work on this,
- what should be postponed,
- which priority must rise now,
- and which zone or policy must change.

Avoid threats that are only about twitch reactions.

### 5. Readability beats realism

This project should not try to simulate every tiny detail of life. Simplify aggressively whenever realism hurts clarity.

## Scope rules

### For MVP, keep it small

- 1 biome
- 1 map size
- 3 to 4 starting colonists
- 6 to 8 job families
- 8 to 12 buildings
- 1 threat family
- 1 end-of-run milestone

### Hard cap early complexity

If a system needs more than one full page to explain before the first playable exists, it is probably too big.

## System-specific guidelines

### Colonists

Use a few strong stats instead of many weak stats.

Recommended MVP set:

- Labor
- Craft
- Tech
- Grit

### Needs

Needs exist to create interruptions and planning pressure.

Use only:

- Hunger
- Rest
- Safety
- Morale

### Jobs

Prefer broad job families.

Recommended job families:

- Emergency
- Survival
- Gather
- Haul
- Build
- Craft
- Research
- Defend

### Resources

Start with a tiny economy.

Recommended MVP resources:

- Wood
- Food
- Scrap or ore
- Planks or parts
- Research points

### Buildings

Every building should answer one clear question:

- what problem does it solve,
- what task does it create,
- what resource loop does it connect to?

## Progression guidelines

### In-run growth

The player should feel stronger because:

- jobs become more organized,
- bottlenecks shrink,
- automation reduces friction,
- and colonists specialize.

### Meta progression

Permanent progression should unlock:

- new policies,
- stronger starts,
- small automation helpers,
- or better emergency tools.

Do **not** let meta progression trivialize the core labor puzzle.

## Failure guidelines

Failure should teach something.

Good failure says:

- you ignored hauling,
- you overbuilt before stabilizing food,
- or you forgot to reserve a repair colonist.

Bad failure feels random or hidden.

## Feature test

Before adding any feature, answer these questions:

1. Does it improve task gameplay?
2. Does it create a new interesting labor decision?
3. Can the player understand it from UI feedback?
4. Can it fit inside the current scope?
5. Is it more important than polishing the core loop?

If the answer is mostly no, postpone it.

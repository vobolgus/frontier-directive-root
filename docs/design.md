# Frontier Directive — Design document

## High concept

**Frontier Directive** is a top-down short-run colony extraction game about turning player intent into colonist action.

The player does not directly gather, craft, or build. Instead, the player:

- designates work,
- sets priorities,
- gives occasional direct orders,
- places a few critical blueprints,
- and reacts to visible threats.

Colonists then carry out that work according to their skills, needs, and the player's instructions.

## Current design direction

This project is now focused on **one complete 10–15 minute run**.

The first fun version should be small, readable, and tense.

The player fantasy is:

> I am not micromanaging every animation. I am organizing a desperate little crew well enough to survive the storm and get out.

## Core pillars

1. **Colonists do the work**
2. **Priorities are the main strategy**
3. **Threats force reprioritization**
4. **The world is readable at a glance**
5. **The run ends before it becomes bloated**

## Target run structure

### Phase 1 — Landing scramble

The player begins with:

- 3 colonists
- a small map
- a few berry bushes, trees, and scrap piles
- no stable shelter
- a visible storm countdown already running

The early game is about quickly deciding what matters first.

### Phase 2 — Stabilize and build

The player must:

- keep food coming,
- haul useful materials,
- create a stockpile,
- build shelter,
- build a campfire,
- and avoid wasting time on low-value jobs.

### Phase 3 — Survive the threat

A dust storm arrives mid-run.

The player must:

- reprioritize work,
- limit dangerous outside labor,
- rely on shelter and prepared resources,
- and decide whether to risk last-second gathering.

### Phase 4 — Finish the beacon

After or during the storm, the player must:

- gather missing materials,
- repair or charge the Archive Beacon,
- and trigger extraction before the colony collapses.

## Core gameplay loop

### 1. Designate work

The player selects resource nodes or blueprints and issues work orders.

### 2. Colonists choose tasks

Colonists evaluate available tasks using priorities, needs, and reachability.

### 3. Colonists execute visible labor

They move, work, haul, and build in the world.

### 4. The colony becomes safer or stronger

Resources enter the stockpile, buildings appear, and survival odds improve.

### 5. Pressure rises

Hunger and the storm make old priorities wrong.

### 6. The player reprioritizes and pushes for escape

This is the main emotional payoff of the run.

## Colonists

Each colonist has:

- a name,
- a visible pawn in the world,
- a few core stats,
- basic needs,
- work priorities,
- a current task,
- and a readable reason string for task choice.

### MVP stats

- **Labor** — gathering and hauling speed
- **Craft** — building and repair speed
- **Tech** — beacon work and advanced tasks
- **Grit** — resistance to storm safety loss and breakdown pressure

### MVP needs

- Hunger
- Rest
- Safety

Morale can exist later, but it does not need to block the first fun run.

## Colonist control system

This is the heart of the game.

### Job priorities

Each colonist has a simple per-job priority list.

Recommended MVP job families:

- Survival
- Gather
- Haul
- Build
- Repair
- Research/Tech
- Emergency

Keep values simple:

- `1` = highest
- `2` = medium
- `3` = low
- blank = do not perform

### Direct orders

The player can tell one colonist to do one thing immediately.

This should exist early because it strongly supports the RimWorld-inspired fantasy.

### Task choice rule

Colonists choose in this order:

1. forced direct order
2. emergency task
3. critical self-preservation
4. highest valid job family
5. best reachable task in that family

Within one family, use a readable score such as:

`score = urgency + player_priority + skill_bonus - travel_cost - danger_cost`

The chosen reason must be visible in UI.

## Resources

Keep the starting economy tiny.

### MVP resources

- **Food**
- **Wood**
- **Scrap**

Optional later resource:

- **Archive Data** or **Power**

### Resource flow

- berries -> food
- trees -> wood
- scrap piles -> scrap
- food + campfire -> better meals or stronger survival value
- wood + scrap -> shelter / campfire / beacon progress

## Buildings

For the first complete run, only these are required.

### Stockpile

Purpose:

- defines where resources count as secured,
- creates hauling value,
- makes the colony feel organized.

### Shelter

Purpose:

- protects from storm danger,
- gives a survival reason to build before the crisis.

### Campfire

Purpose:

- improves food efficiency or survival,
- gives a meaningful mid-game investment.

### Archive Beacon

Purpose:

- defines the end goal,
- gives the run a clean ending.

## Threat design

Use exactly one threat for the first fun run.

### Dust storm

Desired behavior:

- announced before it starts,
- visually obvious in the world,
- dangerous but survivable,
- strong enough to force reprioritization,
- not so lethal that the run feels random.

Possible storm effects:

- outside work speed penalty
- safety drain outside
- interruption risk on fragile tasks
- stronger need for shelter

The player should feel:

> I should have built earlier, but maybe I can still recover if I change priorities now.

## Menus and HUD

### Top bar

Show:

- timer
- phase
- food / wood / scrap
- threat countdown
- alert state

### Right roster

Show for each colonist:

- name
- current task
- warning icons
- selected state

### Left build palette

Show only the small required structure set.

### Bottom inspector

Use it for:

- object info,
- colonist info,
- task reasons,
- build costs,
- and direct-order actions.

## Visual direction

The first pass should not aim for polish. It should aim for **toy value** and readability.

### Required visual feedback

- distinct resource node sprites/icons
- visible colonists
- selection highlights
- designation markers
- work progress indicator
- floating resource gains
- storm overlay / tint
- alert icons

Simple 32x32 placeholder textures are enough for now.

## What makes the game engaging

The game becomes engaging when all of these happen together:

- the player can see colonists obeying a plan,
- resources arrive because of visible labor,
- a looming threat makes priorities meaningful,
- buildings solve real problems,
- and the run has a clean finish.

## Scope boundaries

Do not add before the first fun run exists:

- combat
- raids
- relationships
- deep research trees
- multi-biome content
- broad meta progression
- advanced crafting chains
- long-term story generation

## Success test

The design is working when a new player can say:

> I understand what my colonists are doing, I understand why the storm is scary, and I can see how my decisions helped or hurt the run.

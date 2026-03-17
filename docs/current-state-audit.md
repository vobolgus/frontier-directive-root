# Current state audit

## Honest summary

The repository now contains a **broad first-playable prototype shell**, not a satisfying game.

That is enough to stop calling it "just a scaffold", but not enough to call it fun. The next work should focus on **pressure, readability, and tuning**, not more breadth.

## What exists now

### Working foundation

- Godot project boots into a real world scene
- 3 visible colonists run a readable task loop with priorities and direct orders
- harvest, haul, build, craft, research, and emergency work all exist in-world
- stockpile, shelter, campfire, crisis repair, and Archive Beacon loops are playable
- the storm arrives on a visible timer and can fail the run
- the HUD now has a top bar, build palette, roster, inspector, pause menu, and result overlay
- placeholder sprites, hover/selection feedback, progress bars, and floating gains are in place
- save/load, research, and meta systems also exist, even though they are not where the fun problem is

### Missing for a real game

- a pressure curve that consistently forces tradeoffs
- enough balance confidence to say the full run is good
- a cleaner separation between player-facing UI and dev/debug leftovers
- a more coherent placeholder art direction
- refactoring of oversized controller scripts once the run loop stabilizes

## Current code reality

### What the current main scene does

`scenes/bootstrap/Main.tscn` now boots a real run: world, colonists, HUD, storm timer, building placement, and run restart/load hooks.

### What the current task logic can do

`TaskManager` is no longer just a seed. It creates, scores, claims, cancels, and completes tasks that are visible in the world and surfaced in the HUD.

### Main architectural gap

The current game does have the bridge between data and play, but it is still too centralized:

- `world.gd` carries too much interaction and persistence logic
- `hud.gd` carries too much UI state and overlay behavior
- some newer systems exist before the core loop is fully tuned

## Current fun risks

1. **Pressure is still under-validated**
   - the run may function, but the storm, food, and beacon timing still need real playtest proof.

2. **Too much debug-board energy remains**
   - the game is more readable than before, but it still leans on labels and panels more than toy-like world feedback.

3. **Architecture debt is waiting behind the prototype**
   - adding broad new features now would make the current shell harder to tune and harder to trust.

## Current design risk

The biggest risk is still adding breadth before the first fun loop is convincingly fun.

The correct move is to build one small loop that already feels like the final fantasy:

**designate -> colonists act -> stockpile grows -> storm approaches -> priorities change -> beacon escape**

## Recovery rule

Until that loop works, every task should be judged by one question:

> does this directly help the first complete run become playable and enjoyable?

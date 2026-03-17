# TODO

## North star

Ship one **10–15 minute top-down playable run** with this arc:

**designate -> gather -> haul -> build -> survive storm -> charge beacon -> extract**

## Milestone A — turn the scaffold into a world

### Required

- [x] Replace the label-only bootstrap scene with a playable world root
- [x] Add a fixed small map area the player can read at a glance
- [x] Spawn 3 visible colonists in-world
- [x] Add at least 3 resource node types: berries, trees, scrap
- [x] Add selection and hover feedback
- [x] Add click designation for gather tasks
- [x] Show open tasks somewhere in UI

### Files likely touched

- [x] `scenes/bootstrap/Main.tscn`
- [x] `scripts/bootstrap/main.gd`
- [x] `scenes/world/` new scenes
- [x] `scripts/world/` new scripts
- [x] `scripts/core/colonist.gd`
- [x] `scripts/managers/task_manager.gd`

### Exit test

- [x] A player can click a bush or tree and create a visible task in the world

## Milestone B — make colonists actually work

### Required

- [x] Give colonists a visible idle / moving / working state
- [x] Make colonists choose tasks based on work priorities
- [x] Show a readable reason string for chosen work
- [x] Move colonists to targets before work starts
- [x] Show work progress on the target or colonist
- [x] Complete work and spawn or award a real result
- [x] Haul gathered items to one stockpile zone

### Files likely touched

- [x] `scripts/core/colonist.gd`
- [x] `scripts/managers/task_manager.gd`
- [ ] `scripts/managers/colonist_manager.gd`
- [x] `autoload/game_state.gd`
- [x] `scripts/ui/` new scripts

### Exit test

- [ ] A player can predict which colonist will take which job most of the time in a manual playtest
- [ ] A completed gather job visibly increases stocked resources in a manual playtest

## Milestone C — add the first survival decision

### Required

- [x] Add hunger drain
- [x] Add one stockpile building or zone that matters
- [x] Add shelter blueprint with build cost
- [x] Add campfire blueprint with build cost
- [x] Make campfire improve food value or storm survival
- [x] Add a simple day/storm countdown visible from the start

### Exit test

- [ ] The player must choose whether to gather more, haul faster, or build sooner

## Milestone D — add the first real threat

### Required

- [x] Add one reachable mid-run threat: dust storm or cold snap
- [x] Warn the player at least 60–90 seconds before impact
- [x] Make outdoor work worse or dangerous during the threat
- [x] Make shelter clearly useful during the threat
- [x] Add a loss condition or collapse state if the player ignores it

### Exit test

- [ ] The player must reprioritize labor to survive

## Milestone E — complete the run

### Required

- [x] Add Archive Beacon placement or repair objective
- [x] Gate beacon completion behind materials, data, and surviving the threat
- [x] Add a simple success screen
- [x] Add a simple failure screen
- [x] Show run summary: time, stocked resources, colonist survival

### Exit test

- [ ] The game has a beginning, middle, crisis, and end inside 10–15 minutes

## UI and menus

- [x] Top bar with timer, phase, resources, threat countdown
- [x] Right-side colonist roster with current task and need warnings
- [x] Left build palette with Shelter, Campfire, Stockpile, Beacon
- [x] Bottom inspector panel for selected colonist / node / blueprint
- [x] Pause menu with Resume, Restart Run, Quit
- [x] Result screen after win or loss

## Art and feedback

- [x] Use temporary 32x32 placeholder sprites instead of empty shapes where possible
- [x] Add different icons or textures for berries, wood, scrap, shelter, campfire, beacon
- [x] Add selection outline or tint
- [x] Add task designation marker
- [x] Add work progress ring or bar
- [x] Add floating resource gain text
- [x] Add storm warning overlay or world tint

## Freeze further breadth before the first fun run is validated

- Do not deepen the existing meta upgrade tree yet.
- Do not deepen the research system yet.
- Do not add combat or raids.
- Do not add relationships or social drama.
- Do not add multiple maps or biomes.
- Do not spend time on save/load polish.
- Do not add procedural world generation.

## Remaining project focus

- [ ] Balance the current run so food, storm timing, and beacon pressure create real tradeoffs
- [ ] Improve visual cohesion so the game stops reading like a debug board
- [ ] Manually playtest the full run arc and tune the boring or low-stakes parts
- [ ] Refactor oversized scripts once the loop is fun enough to preserve

## Documentation

- [x] Keep `docs/current-plan.md` aligned with the real next slice
- [x] Keep `docs/backlog.md` prioritized, not aspirational
- [x] Keep `docs/testing.md` aligned with the latest milestone tests
- [ ] Log any major architecture decision in `docs/decisions/`

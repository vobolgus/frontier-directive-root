# Testing

## Testing philosophy

This game lives or dies on two questions:

1. **Does the colony actually function?**
2. **Can the player understand and enjoy that function?**

## Current milestone smoke tests

### Milestone A — World interaction

- [x] Headless boot passes into the current playable project scene
- [ ] 3 colonists appear in the world in a manual run
- [ ] Berry, tree, and scrap nodes are visible in a manual run
- [ ] Colonists, nodes, and structures render placeholder sprites instead of only bare polygons
- [ ] Food, wood, scrap, and data nodes use distinct placeholder silhouettes or icon tags
- [ ] Hover and selection feedback works on nodes, structures, beacons, and the work zone
- [ ] Selected nodes and structures show a stronger tint or outline than idle ones
- [ ] Idle world labels stay quieter than selected, hovered, designated, or damaged objects
- [ ] Clicking a resource creates a designation or task
- [ ] Designated harvest nodes show a visible marker in the world

### Milestone B — Visible worker loop

- [ ] At least one colonist claims a task in a manual run
- [ ] The colonist moves to the target
- [ ] The colonist visibly works over time
- [ ] Colonist body/ring color changes between idle, moving, working, and recovery states
- [ ] Colonists with urgent hunger, exhaustion, or storm danger show an in-world warning tag
- [ ] Colonists show a readable in-world job tag while gathering, hauling, building, repairing, cooking, or recovering
- [ ] Colonist nameplates stay mostly quiet and only appear when work, warnings, or direct orders make them useful
- [ ] Colonist world tags read as small chip-style overlays instead of bare floating text
- [ ] A visible progress bar appears under a colonist while working or recovering
- [ ] The colonist delivers or applies the result
- [ ] Resource-producing work shows floating gain text in the world
- [ ] Floating resource gains use the same compact chip-style treatment as the other world overlays
- [ ] The UI shows current task and reason text
- [ ] World icon tags and repair alerts use the same compact chip-style treatment as the other overlays
- [ ] Contextual world status labels use the same compact chip-style treatment as the other overlays
- [ ] Work zone and stockpile use the same icon-tag language as the other persistent world objects
- [ ] World icon tags brighten on hover/selection like the rest of the focus feedback
- [ ] Starter stockpile participates in hover/selection focus instead of reading like untouchable backdrop
- [ ] Starter stockpile label stays quiet until hover or selection instead of sitting full-time on the map
- [ ] Archive Beacon label stays quiet until hover/selection, except while charging or online
- [ ] The right-side crew roster shows each colonist's task, needs, and warning state
- [ ] The right-side crew roster shows needs as readable bars instead of dense H/R/S/M telemetry text
- [ ] The right-side crew roster reads as compact per-colonist cards rather than one wrapped debug text block
- [ ] The right-side crew roster cards use clear state tinting for warnings and active direct orders
- [ ] The right-side crew roster uses the same icon-backed header treatment as the rest of the HUD
- [ ] The right-side crew roster header icon changes with crew pressure or active direct-order focus
- [ ] The side panels and bottom inspector avoid filler text like always-on helper blurbs or `No recent action`
- [ ] World object labels read as quieter support text rather than dominating the scene
- [ ] World object labels use a consistent palette for focus, idle, and emergency states
- [ ] The bottom inspector shows selected target status and a relevant primary action
- [ ] The bottom inspector uses the same icon-backed header treatment as the rest of the HUD
- [ ] The bottom inspector primary action uses a contextual icon instead of text alone
- [ ] The bottom inspector header icon changes with the current mode or target type
- [ ] The HUD side panels fit comfortably on smaller windows without crowding the map as much
- [ ] The Overview popup roster reads as a concise colony summary rather than a raw debug dump
- [ ] Labor and research panels use short helper copy instead of long instructional blurbs
- [ ] Overview and Labor section headers use icons so the panel layout feels visually unified
- [ ] Inspect popup section headers use the same icon-backed treatment as the other player-facing panels
- [ ] Pause and result overlays use the same icon-backed header treatment as the rest of the HUD
- [ ] Popup title rows use the same icon-backed treatment as the rest of the HUD
- [ ] Debug popup section headers use the same icon-backed treatment as the rest of the HUD
- [ ] Top menu buttons use the same icon-backed treatment as the rest of the HUD
- [ ] Inspect popup avoids always-on filler action text when there is no recent action

### Milestone C — Survival pressure

- [ ] Hunger changes during a run
- [ ] Shelter can be placed and built
- [ ] Campfire can be placed and built
- [ ] Left build palette can queue Shelter, Campfire, and Stockpile without hotkeys
- [ ] Left build palette uses readable placeholder icons instead of text-only build buttons
- [ ] The left build palette uses the same icon-backed header treatment as the rest of the HUD
- [ ] The left build palette header icon changes with the active build or beacon state
- [ ] Build costs are real
- [ ] Cooked meals restore colonists more strongly than raw food
- [ ] The player can lose time or safety by delaying survival work
- [ ] The top bar shows a visible threat countdown before the crisis starts

### Milestone D — Threat and ending

- [ ] Storm countdown appears before impact
- [ ] Top bar shows timer, phase, resources, and a dedicated threat readout
- [ ] Top bar task/threat text reads as short HUD telemetry instead of full debug-style sentences
- [ ] Top bar uses timer / alert / resource iconography instead of text-only rows
- [ ] Top bar run/task icons change with phase and current task pressure
- [ ] Top bar alert icon changes with stable, low-food, emergency, and completion states
- [ ] Top bar threat icon changes with idle, countdown, active crisis, and cleared states
- [ ] Top bar resource rows dim empty stocks and warn on low food
- [ ] Meals inherit the food-pressure emphasis when they are the colony's remaining edible stock
- [ ] Storm changes the world or worker safety visibly
- [ ] The player can survive with good priorities
- [ ] The player can fail by ignoring the threat
- [ ] The damaged crisis target is visually obvious in-world without relying only on HUD text
- [ ] Colonists exposed outside shelter during the storm are visually obvious in-world
- [ ] The player can complete the beacon and end the run
- [ ] The Archive Beacon requires banked data as well as materials once unlocked
- [ ] Shelter, campfire, stockpile, and beacon use distinct placeholder silhouettes or icon tags
- [ ] Archive Beacon appears in the build palette once the storm gate is active
- [ ] The Archive Beacon remains locked until the active threat is cleared
- [ ] Active storm shows a visible fail timer in the top bar
- [ ] Colonists outside shelter during the storm move/work slower than before impact
- [ ] Win and failure overlays both show time, stocked resources, and crew summary
- [ ] Esc opens a pause menu with Resume, Restart Run, and Quit

## Current automated coverage

- [x] Headless Godot boot is the current automated smoke check
- [ ] No automated gameplay assertions exist yet for the run loop

## Regression priorities

The most dangerous regressions are:

- tasks that appear but cannot be completed,
- colonists going idle for hidden reasons,
- resources increasing without visible labor,
- threat state not matching what the UI claims,
- and result screens triggering at the wrong time.

## Playtest prompts

Ask testers:

- What are you trying to do first?
- What do you think this colonist is doing right now?
- Why did they choose that task?
- What do you think will happen when the storm arrives?
- What would you build next, and why?
- What felt boring, unclear, or unfair?

## Success criteria for the first playable

A new player should be able to:

- designate a resource,
- watch a colonist complete visible work,
- understand one reason for task choice,
- feel pressure from the coming storm,
- and finish or fail the run with a clear cause.

## Instrumentation to add early

- open task count
- claimed task count in the Debug popup
- idle colonist count in the Debug popup
- exposed colonist count in the Debug popup
- critical-need colonist count in the Debug popup
- last task reason per colonist in the Debug popup
- per-colonist pressure flags in the Debug popup
- current run phase in the Debug popup
- current crisis target in the Debug popup
- time until storm / fail in the Debug popup threat line
- food pressure timing in the Debug popup
- Archive Beacon gate state in the Debug popup
- run time remaining in the Debug popup

## Bug labeling recommendation

- `core-loop`
- `task-ai`
- `ui-readability`
- `threat`
- `economy`
- `polish`

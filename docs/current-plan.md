# Current plan

## One-sentence goal

Build the first fun, readable 10–15 minute run for Frontier Directive.

## Active design direction

Frontier Directive should now be developed as a **top-down colony extraction game** with one strong mid-run threat.

The near-term player story is:

> We crash-land, gather enough food and salvage, build just enough safety, survive the storm, and get the Archive Beacon online before the run collapses.

## Exact run arc

### Phase 1 — Landing scramble (0–3 min)

Player actions:

- inspect the map,
- designate berries, trees, and scrap,
- optionally direct-order one urgent task,
- place first stockpile or shelter blueprint.

Game pressure:

- low starting supplies,
- visible storm countdown already on screen,
- only a few safe nearby resources.

### Phase 2 — Stabilize and invest (3–6 min)

Player actions:

- haul materials,
- build shelter,
- build campfire,
- keep colonists fed,
- decide whether to push scrap or secure food.

Game pressure:

- hunger starts to matter,
- cooked meals now matter because colonists recover better from them than raw food,
- time pressure rises,
- unfinished shelter becomes dangerous.

### Phase 3 — Storm crisis (6–9 min)

Player actions:

- reprioritize labor,
- get people inside or keep one worker on emergency repair,
- pause non-essential jobs,
- protect food and survival.

Game pressure:

- outside work becomes slower or unsafe,
- shelter becomes necessary because exposed colonists lose safety outside it,
- the damaged storm target must be repaired before a visible fail timer runs out,
- bad planning leads to collapse.

### Phase 4 — Final push (9–15 min)

Player actions:

- repair or charge the Archive Beacon,
- gather any missing wood, scrap, or data,
- decide whether to risk outdoor work,
- finish extraction.

Game pressure:

- resources are tight,
- colonists are stressed,
- the colony cannot keep everything running forever,
- and the Archive Beacon stays locked until the first threat is fully cleared.

## Core gameplay cycle

### Action

- click or drag to designate work,
- set priorities,
- direct-order a colonist when needed,
- place a few key blueprints.

Hover feedback now previews harvest nodes, structures, the Archive Beacon, and the work zone before click.

### Reward

- colonists visibly gather and haul,
- the stockpile grows,
- buildings appear in the world,
- the colony becomes safer and more efficient.

### Expansion

- the player unlocks the ability to survive the storm,
- then gains access to beacon completion once enough materials and data are banked,
- then reaches extraction.

## First-fun-run feature set

### Must have

- 3 colonists
- berries, trees, scrap nodes
- gather tasks
- hauling to stockpile
- shelter building
- campfire building
- hunger pressure
- one visible storm
- beacon finish condition
- win/loss screen

### Must be visible

- selected object highlight
- task designation marker
- current colonist task
- reason string for task choice
- work progress
- resource gain feedback
- threat countdown
- alert state

### Must be controllable

- click designation
- work priority changes
- direct order for at least one colonist
- build placement for 3 to 4 structures
- pause / restart

## Menus and HUD already in place

### Top bar

The top bar now shows:

- run timer
- current phase
- food / meals / data / wood / scrap / archive
- storm countdown and fail timer
- alert state
- placeholder timer / threat / alert / resource icons
- a contextual alert icon so food pressure, emergencies, and completion read faster at a glance
- a contextual threat icon so countdown, active crisis, and cleared states read faster at a glance
- contextual run/task icons so phase and current task pressure read faster at a glance
- resource rows that dim empty stocks and warn on low food so scarcity reads faster at a glance
- meals now inherit the food-pressure emphasis when they are the colony's remaining edible stock

### Right roster

The visible right-side crew roster is now in place with:

- colonist name
- current task text
- need bars
- warning summary
- direct-order marker
- compact per-colonist cards instead of one debug-style text block
- subtle card-state tinting so warnings and active direct orders stand out faster
- an icon-backed header so the persistent crew panel matches the rest of the HUD language
- a contextual header icon so crew pressure or active direct-order focus reads faster at a glance

### Left build palette

The visible build palette is now in place for:

- shelter
- campfire
- stockpile
- beacon when unlocked
- an icon-backed header so the persistent build panel matches the rest of the HUD language
- a contextual header icon so the active build or beacon state reads faster at a glance

### Bottom inspector

The visible bottom inspector is now in place for the current selection or mode, with:

- name
- status
- one relevant primary action
- directive / requirement text
- last action feedback
- an icon-backed header so it matches the rest of the HUD language
- a contextual action-button icon so the primary verb reads faster at a glance
- a contextual header icon so the current mode or target type reads faster at a glance

## Current next slices

The next work is no longer "add the missing HUD."

It is:

1. balance the run so the storm, food, and beacon race create real tradeoffs
2. manually validate the full 10–15 minute arc in-editor
3. improve visual cohesion so the world reads less like a debug board
4. refactor oversized scripts only after the loop proves worth preserving

## Art plan for the next slice

Do not wait for a final art pass.

Use a small, readable placeholder set:

- 32x32 colonist sprite or icon
- berry bush sprite
- tree sprite
- scrap pile sprite
- stockpile marker
- shelter sprite
- campfire sprite
- beacon sprite
- storm overlay / tint
- task and alert icons

The goal is not beauty yet. The goal is **readable toy value**.

The current placeholder pass now includes:

- distinct resource silhouettes and icon tags for food, wood, scrap, and data nodes
- distinct structure silhouettes and icon tags for shelter, campfire, stockpile, and the Archive Beacon
- world-space placeholder sprites on colonists, harvest nodes, structures, stockpiles, and crisis anchors
- top-bar timer, threat, alert, and resource icons using the existing placeholder asset set
- build-palette buttons that now use the same placeholder icon language as the world objects
- contextual world labels so idle nodes and structures stop flooding the screen with text
- a quieter player HUD with less filler helper text in the side panels and inspector
- shorter top-bar telemetry copy so task and threat readouts behave more like HUD chips than debug sentences
- tighter side-panel sizing and title scale so the HUD fits smaller windows with less crowding
- an Overview popup roster that now summarizes the colony instead of echoing the raw debug dump
- shorter labor/research helper copy so the control panels read more like tools and less like documentation
- icon-backed section headers in Overview/Labor so those panels feel like one UI language instead of stacked plain labels
- icon-backed Inspect popup headers so the last player-facing side panel matches the same UI language
- icon-backed pause/result headers so the modal overlays match the same UI language too
- icon-backed popup title rows so the main menu shells themselves match the same visual language
- icon-backed Debug popup section headers so the whole HUD now shares the same header language
- icon-backed top menu buttons so the primary HUD controls match the same placeholder language too
- the Inspect popup now stays quiet when there is no real recent action to report
- contextual colonist nameplates so the map only surfaces names during work, warnings, or direct orders
- quieter world-label sizing so object names read as support text instead of the dominant visual layer
- a more unified world-label palette so hover, selection, and emergency objects stop feeling color-random
- in-world colonist warning tags for urgent hunger, exhaustion, and storm exposure
- in-world colonist job tags for gather, haul, build, repair, cooking, and self-care states
- pulsing in-world alert treatment on the active crisis repair target
- pulsing exposure rings on colonists caught outside shelter during the active storm
- chip-style backplates behind contextual colonist name, warning, and job tags so those overlays read as one visual language instead of loose text
- chip-style floating resource gains so work rewards match the same world-overlay language
- chip-style backplates behind world icon tags and repair alerts so map readouts share the same overlay language too
- chip-style backplates behind the remaining contextual world status labels so selected or hovered objects stop mixing bare text with chip overlays
- icon-tag treatment on the work zone and starter stockpile so those persistent map areas stop feeling like separate UI species
- world icon tags now brighten on hover/selection so the icon layer matches the same focus cues as labels and rings
- the starter stockpile now participates in the same hover/selection focus system as the other persistent world objects
- the starter stockpile label now stays contextual instead of sitting on the map full-time
- the Archive Beacon label now stays contextual too, while still remaining visible during charging and completion

What is still missing is coherence:

- a tighter shared visual language
- less label-heavy presentation
- and stronger playtest-backed confidence that the threat/reward loop feels good

## Threat design

Use one threat only for the first complete run:

### Dust storm

Effects:

- outside work speed penalty
- safety drain outside shelter
- possible build/repair interruption
- stronger need for shelter
- fail state if the repair target stays broken too long

Requirements:

- announced early
- visible countdown
- visible world change when it starts
- survivable with correct priorities
- punishing if ignored

## Sequencing rule

Build in this order:

1. world interaction
2. visible colonist execution
3. stockpile and building loop
4. hunger pressure
5. storm threat
6. beacon finish
7. UI cleanup and art pass

Do not reorder this unless a blocker forces it.

# UI guidelines

This project is a management game. UI is not decoration. UI **is** gameplay.

## Top-level UI goals

1. Show what matters now
2. Show why the colony behaves the way it does
3. Surface the coming threat early
4. Let the player change priorities quickly
5. Keep the world readable underneath the UI

## Current target layout

### Top bar

Always visible:

- run timer
- current phase label
- food / wood / scrap totals
- storm countdown
- alert state
- pause button

### Right roster

One row per colonist:

- name
- current task
- status icon: idle / moving / working / danger
- hunger or safety warning
- selection button or highlight

### Left build palette

Buttons for:

- Stockpile
- Shelter
- Campfire
- Archive Beacon when unlocked

### Bottom inspector

Changes based on selection:

#### Colonist selected

Show:

- name
- current task
- task reason
- work priorities shortcut
- direct-order controls if available

#### Resource node selected

Show:

- node type
- remaining amount
- designate / cancel buttons

#### Blueprint selected

Show:

- build cost
- progress
- missing materials
- cancel button

## Current menu plan

### Pause menu

Must include:

- Resume
- Restart Run
- Quit to desktop or title

### Result screens

Need two versions:

- success summary
- failure summary

Show at minimum:

- survived time
- major resources gathered
- structures built
- whether the beacon was completed

## Feedback rules

### Every important click should answer visually

Examples:

- node highlight on hover
- designation icon on click
- blueprint ghost on placement
- active selection outline

### Every important task should answer visually

Examples:

- move animation or motion
- work progress ring/bar
- carrying icon or bundle
- floating `+1` resource text on delivery

### Every threat should answer visually

Examples:

- storm countdown in top bar
- warning banner before impact
- world tint or particles during storm
- danger icon over exposed colonists

## Priority panel rules

The priority panel is a signature feature, but it does **not** need to be the first menu built.

For the early playable:

- start with a compact inspector-based priority editor,
- keep values simple: `1 / 2 / 3 / blank`,
- show locked or disabled jobs clearly,
- and avoid opening a giant spreadsheet UI too early.

## Debug-first rule

Keep debug overlays available, but do not let them become the main player-facing interface.

Debug panels should support development, not replace the real HUD.

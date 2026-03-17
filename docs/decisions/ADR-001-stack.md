# ADR-001 — Choose Godot 4 + typed GDScript

## Status

Accepted.

## Context

The project is a small-scope 2D management game with a heavy focus on:

- UI,
- iteration speed,
- and readable gameplay scripting.

## Decision

Use:

- Godot 4.6.x
- typed GDScript
- desktop-first deployment

## Consequences

### Positive

- low setup overhead
- strong fit for 2D prototype work
- simple repo structure
- fast script iteration

### Negative

- some later performance work may require optimization discipline
- toolchain changes mid-project should be avoided
- web export should be treated as a later goal, not a promise

## Follow-up

Revisit only if:

- the engine becomes a blocker for the task loop,
- or course requirements force a different stack.

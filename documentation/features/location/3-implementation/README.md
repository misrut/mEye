# Location Feature — Implementation Details

This section covers the real state shapes, event flows, and known deviations from the initial design.

## Files

- **blocs-and-state.md** — State structures and event/transition tables for both blocs
- **deviations-from-plan.md** — Why two blocs exist; gotchas and architectural notes

## Context

The location feature was designed with dual blocs but is currently partially dormant: only ILocationRepository is fully active. The commented-out bloc code serves as architectural reference.

This section documents:
1. What the state shapes look like (from the code)
2. What the event flow would be if blocs were active
3. Why the current approach (repositories only) differs from the original design

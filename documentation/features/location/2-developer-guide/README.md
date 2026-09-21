# Location Feature — Developer Guide

This section covers implementation patterns and how to extend the feature.

## Files to read first

- **architecture.md** — How the dual-bloc design works; what ILocationRepository and IDeliveryRepository do
- **extending.md** — How to add a new location-driven feature or delivery state

## Quick lookup

| Task | File |
|------|------|
| Understand permission/service flow | architecture.md |
| Add a new delivery action | extending.md |
| See state shapes and events | [../3-implementation/blocs-and-state.md](../3-implementation/blocs-and-state.md) |
| Learn why two blocs exist | [../3-implementation/deviations-from-plan.md](../3-implementation/deviations-from-plan.md) |

## Key entry points

- `ILocationRepository` — GPS and permission abstraction
- `IDeliveryRepository` — Order lifecycle and background emission
- Actions: `CaptureLocationAction`, `AcceptOrderAction`, `MarkAsDeliveredAction`, `CheckLocationStatusAction`, `PickLocationAction`

## Testing setup

The feature uses abstract repositories, making it mockable. See test/AGENTS.md for patterns.

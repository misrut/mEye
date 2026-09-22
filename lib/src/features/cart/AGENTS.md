# Cart Feature

Load when: editing cart actions or UI (lib/src/features/cart/).

Shopping cart system for order management: tracks items, quantities, options, and batch selections. Integrates with JSON-driven UI via `CartCubit` (extends `ChatCubit`), which registers 12 cart actions and the `CartAddButton` component.

## Conventions

**CartCubit registration pattern:** All cart actions are registered in `getAdditionalChatActionProcessors()` (a Map<String, MiAction>) by their static `actionType` constant as key. The component builder `CartAddButtonBuilder` is registered in `getAdditionalChatBuilders()` with componentName `"cartAddButton"`.

**12 cart actions** (documented in documentation/features/cart.md):
- CartAction (router, dispatches by actionName)
- CreateCartAction, UpdateCartAction, ReviewCartAction, SaveCartAction
- IncrementCartAction, DecrementCartAction, EditCartAction
- SetProductCartMapAction, SetCartItemsAction
- ShowOptionsSheetAction, ShowBatchSelectionSheetAction

**CartAddButton:** JSON-registered component for product menu ordering.

## Sync-set

**When you add a new cart action, update:**

1. Create the action class: extend `MiAction` in `lib/src/features/cart/actions/NewActionName.dart`, add a static `const actionType = "cartAction_..."` property
2. Register in CartCubit: open `lib/src/features/cart/cubit/CartCubit.dart`, add to the Map returned by `getAdditionalChatActionProcessors()` at line 24–39: `NewAction.actionType: const NewAction(),`
3. Document: add an entry to documentation/features/cart.md (Actions section) with Location, actionType key, params, and Gotchas

Verify the registration by grepping CartCubit.dart for `getAdditionalChatActionProcessors()` to confirm the exact Map construction.

## Reference docs

documentation/features/cart.md — comprehensive action/component specs, state keys, utilities.

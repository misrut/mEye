# JSON Authoring Guide

How to write a mEye page config. Every fact below is verified against the actual dispatch source
(`MiFactory.dart`, `MiCubit.dart`, `MiAction.dart`, `DataUtil.dart`, `ConditionalsUtil.dart`) — not
inferred from example JSON in a consuming app. Apps that embed mEye (host apps) should link here for
the DSL grammar rather than re-deriving or re-explaining it.

## There is no single fixed envelope

`"component"` selects a widget/layout by its registered `componentName` (see `MiFactory.dart`'s
builder maps). **The set of top-level keys a page understands is whatever `Param<>` fields that
specific component declares** — it is not a fixed schema shared by every page. `defaultPageLayout`,
`nestedListPageLayout`, `listPageLayout`, `filterPageLayout`, `orderingPageLayout`, and
`purchaseOrderingPageLayout` are all valid top-level page components and each accepts a **different**
set of keys. See [features/page-layouts.md](./features/page-layouts.md) for the per-type breakdown —
do not assume `defaultPageLayout`'s shape (`header`/`body`/`buttons`/...) applies to the others.

There is also a second, generic path: `{"component": "page", "pageLayout": "<typeValue>", ...}`
(`PageLayout.dart`) switches on a `typeValue` string (e.g. `default`, `nestedList`, `list`, `filter`,
`ordering`, `purchaseOrdering` — **not the same string as the componentName**, e.g. `nestedList` vs.
`nestedListPageLayout`) to the same underlying widgets. In practice, apps observed so far use the
direct `componentName` form (e.g. `"component": "defaultPageLayout"`), not this indirection — but both
are real, registered dispatch paths.

Every component (page-level or not) also inherits the base `MiStatelessWidget`/`MiStatefulWidget`
shape params: `color`, `width`, `height`, `padding`, `margin`, `alignment` — see
[core/ui-components/INDEX.md](./core/ui-components/INDEX.md).

## Data binding: `${...}`

Implemented in `lib/src/core/utils/DataUtil.dart` (`_placeholderPattern = RegExp(r'\${(.*?)}')`).

- A string that is **entirely** one placeholder (`"${cartBaseData.CUST_ORDER_ID}"`) resolves to the
  raw value at that path — any type (Map, List, number, null, ...).
- A string with a placeholder **mixed with other text** (`"Hello ${name}!"`) does string
  interpolation — each placeholder is replaced with `.toString()` of its resolved value.
- The path inside `${...}` is dot/bracket notation: `a.b[0].c` → resolved by splitting on `.` and
  `[`/`]` and walking the data tree key by key (`_separateKey` + `_resolveKey`).
- Two special path segments: `this` (returns the current data/scope as-is) and `length` (returns
  `(data as List).length`).

**Path prefixes** (checked before the plain dot-path walk):
| Prefix | Resolves against |
|---|---|
| `global.user.<key>` (+ optional `.<a>.<b>…`) | `IUserRepository.user[<key>]`, then the rest of the path (e.g. `global.user.MY_PRIVILEGES.ORG.inventory.access`); a missing leaf is `null` |
| `global.<key>` (not `user`) (+ optional `.<a>.<b>…`) | `AppBloc.state.globalData[<key>]`, then the rest of the path |
| `storage.<key>` | `StorageRepository.readSync(key: <key>)` |
| `root` (alone) | the entire current `data` map |
| `root.<key>` | `<key>` resolved against the current `data` map (skips widgetArgs scoping below) |
| anything else | resolved against `data`, WITH widgetArgs scoping applied first (below) |

**List/widgetArgs scoping:** inside a list item template (e.g. a card rendered per row by
`NestedListPageLayout`/`MiReorderList`/etc.), `widgetArgs['keys']` carries the accumulated index path
(built by `DataUtil.updateWidgetArgs`, e.g. `${items}` + `${[2]}`). Any `${...}` lookup that doesn't
start with `global.`/`storage.`/`root.` gets that accumulated path prepended automatically — so a
card template can write `${name}` and have it resolve to `items[2].name` for that row, without knowing
its own index. This is how the same card JSON is reused across every row/group.
A list whose `listKey` is `${root.X}` starts that path again from the page data (`X` + `${[i]}`, the
outer scope is dropped), so its rows' `${name}` still resolve — also in a bottom sheet opened from
another list's row, which inherits that row's scope.

**Writing values** (`DataUtil.updateValue`, used by actions like `updateData`) follows the same prefix
rules — `${global.xxx}` writes back through `updateGlobalValue` (special-cased for `global.user`),
`${root.xxx}` writes directly to the page's data map, everything else gets the same widgetArgs-scoped
prefix as reads.

## Conditionals

Implemented in `lib/src/core/utils/ConditionalsUtil.dart`. Shape:
```json
{ "condition": ["<operator>", <operand>, ...], "true": <value>, "false": <value> }
```
Operands that are strings are resolved as `${...}`-style values first; the branch is evaluated and,
if the chosen branch (`true`/`false`) is itself a condition map, it's resolved recursively.

**Operators** (exact set — `_getResultOfCondition`): `equalsTo`, `notEqualsTo`, `smallerThan`,
`greaterThan`, `in` (params\[1\].contains(params\[0\])), `isEmpty`, `isNotEmpty`, `isNull`, `isNotNull`,
`platform` (`"mobile"`, `"web"`, `"android"`, `"ios"`, `"macos"`, `"windows"`).

**Combinators:** `"and"` / `"or"` take a list of nested condition arrays (not maps) and evaluate each
before combining. `"match"` is a switch: `["match", <value>]` looks up `conditionMap[value.toString()]`,
falling back to `conditionMap['default']`.

A condition map can appear anywhere a value is expected — inside `action` (see below), inside a
component's config value, wherever `resolve(..., deep: true)` or `MiCubit.resolveAction` walks the
tree.

## Locked components

Cards (`smallCard`, `largeCard`, `groupCard`), buttons (`button`) and drawer/sidebar tiles accept two
optional keys so a feature can be shown as locked instead of hidden ("lock, don't hide"):

- `locked` — `true`/`false`, or a condition map (same grammar as above). When it resolves to true the
  component is faded, all its taps are blocked, and a lock icon is shown (top-right corner on cards,
  right end of the row on tiles, in place of the button's own icon on buttons).
- `lockedAction` — any action (string, map or list). It runs when the user taps the locked component
  instead of the normal action or navigation. Drawer/sidebar tiles still close the drawer first. With no
  `lockedAction`, taps on a locked card do nothing.

When `locked` is absent or false the component renders exactly as before. mEye has no default message;
the host app supplies it through `lockedAction`:

```json
{
  "component": "smallCard",
  "line1": "Inventory",
  "locked": {
    "condition": ["notEqualsTo", "${global.access.ORG.inventory.access}", true],
    "true": true,
    "false": false
  },
  "lockedAction": {
    "actionType": "showPopup",
    "popup": {
      "title": "Locked",
      "bodyText": "Upgrade your plan to use inventory.",
      "required": true,
      "saveButtonLabel": "OK",
      "saveButtonAction": { "actionType": "hidePopup" }
    }
  }
}
```

`required: true` stops MiPopup from adding its automatic Cancel button, so the popup has one OK button.

## Actions: sequences, named actions, and dispatch priority

Implemented in `MiCubit.invokeAction`/`resolveAction`/`executeAction` (`lib/src/core/cubit/MiCubit.dart`).

- `cubit.invokeAction(action: ...)` accepts a **String**, a **Map**, or a **List**:
  - String `"foo"` is wrapped as `{"actionType": "foo"}`.
  - List → each item is resolved **in sequence**, threading the `data` map through (later actions see
    earlier actions' updates).
  - Map with `"condition"` → resolved via ConditionalsUtil first, then re-dispatched.
  - Map with `"actionType"` → dispatch (see priority below).
- **Dispatch priority for `actionType: "foo"`:**
  1. If the page's own JSON has a **named entry** `uiConfig.actions.foo` (i.e. a top-level `"actions"`
     map on the page with a `"foo"` key), that entry's value is resolved/executed **instead** — this
     is how `"actions": {"init": [...], "placeOrder": [...]}` sequences work. A button's `action` is
     just `{"actionType": "placeOrder"}` or the bare string `"placeOrder"`.
  2. Otherwise, if `"foo"` matches a registered `MiAction` subclass's `actionType` (see
     [core/actions.md](./core/actions.md) for the ~30 built-in ones, or an app's own custom actions),
     that class's `execute()` runs.
  3. Otherwise, falls through to `MiCubit.invokeCustomAction()` (a per-app override point).
  - **Gotcha:** a page-level named action **shadows** a built-in `actionType` of the same name — e.g.
    defining `"actions": {"navigate": [...]}` on a page overrides the built-in navigate action for
    that page.
- `"init"` is invoked automatically by `MiCubit.init()` on page load (and again on pull-to-refresh /
  notification, depending on the layout).
- `action['passData'] == false` strips `widgetArgs` before this specific action runs (avoids leaking
  list-scoping context into an action that doesn't need it).
- `action['condition']` on an action map is resolved before dispatch, same grammar as above.
- Loading UI: `MiCubit.onExecuteStart` auto-shows a loading state for `apiCall` and `captureLocation`
  actions unless `"showLoader": false` is set.

## The `apiCall` action

The most common action in real page configs. See its full param list in
[core/actions.md](./core/actions.md#apicallaction) (`path`, `data`, `stateKey`, `innerKey`,
`customHeaders`, `errorHandling`). `errorHandling` maps a status code string to another action
(name or inline) — dispatched the same way as any other action, including named-sequence lookup.

## Where to go next

- [core/actions.md](./core/actions.md) — every built-in registered action.
- [core/ui-components/INDEX.md](./core/ui-components/INDEX.md) — every registered non-layout widget.
- [features/page-layouts.md](./features/page-layouts.md) — the page-level layout components
  (`defaultPageLayout`, `nestedListPageLayout`, etc.) and each one's actual top-level shape.
- [architecture.md](./architecture.md) — the dispatch classes (`MiFactory`/`MiProcessor`/`MiAction`)
  this guide's mechanisms live in.

A host app's own docs should describe only what's specific to that app (its own custom actions, its
own data conventions, which of the above it actually uses) and link here for the grammar itself —
not restate it.

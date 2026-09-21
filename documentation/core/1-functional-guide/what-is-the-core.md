# What is the Core?

← [Functional guide](README.md) · [Core hub](../INDEX.md)

This page describes **what mEye's core dispatch layer does in this codebase**—not Flutter or JSON theory in general.

---

## What mEye Does

mEye is a **JSON-driven widget framework**. Instead of writing Flutter code for every page, you write a JSON config describing what to show and what happens when users interact with it. The core layer turns that JSON into real widgets and behavior.

**Example:** You write:

```json
{
  "component": "MiText",
  "text": "Hello",
  "onTap": {
    "actionType": "navigate",
    "pageName": "home"
  }
}
```

The core layer:
1. **Recognizes** the component name (`MiText`) and finds its builder
2. **Resolves** the text from JSON or state
3. **Executes** the action when tapped (navigate to "home")

---

## Three-Part Dispatch

The core has three main pieces:

| Piece | Job | Location |
|-------|-----|----------|
| **MiFactory** | Recognizes component names; builds widgets | `lib/src/core/MiFactory.dart` |
| **MiProcessor** | Transforms data before passing to factory (optional) | `lib/src/core/MiProcessor.dart` |
| **MiAction** | Executes user actions (navigate, update state, API call) | `lib/src/core/MiAction.dart` |

Plus **MiCubit**, which orchestrates the cycle: load data → show UI → handle taps → run actions → update state → rebuild.

---

## Why This Matters

**Without the core:** Every page needs Dart code—layouts, state, buttons, API calls, error handling. That's 500+ lines per page.

**With the core:** One JSON config + reusable actions. Config-driven pages are:
- **Easier to maintain:** Change the JSON, push to production without rebuilding.
- **Faster to build:** No boilerplate; focus on business logic.
- **Testable:** Actions are unit-testable; UI is declarative.

---

## How It Works End-to-End

1. **Load JSON** — Page config (hardcoded or from API) arrives at a cubit
2. **Resolve values** — Template strings like `${userName}` → actual data
3. **Run actions** — User taps a button → action matching `actionType` → `execute()`
4. **Update state** — Action may change data, call API, navigate
5. **Rebuild UI** — MiFactory rebuilds widgets with new state
6. Repeat from step 2

---

## For This Repo

- **Data model:** See [Concepts](concepts.md)
- **Action list & dispatch:** [actions.md](../actions.md)
- **Builder registry & resolution:** Developer guide [architecture.md](../2-developer-guide/architecture.md)
- **Real code:** Check imports in `lib/src/core/` (MiFactory, MiProcessor, MiAction classes)

← Back to [Functional guide](README.md)

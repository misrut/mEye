# Deviations & Known Limitations

← [Implementation reference](README.md) · [Core hub](../INDEX.md)

Real inconsistencies, TODOs, and gaps between the conceptual model and current implementation.

---

## Dual Builder Styles

**Issue:** MiFactory maintains two parallel builder registries:

- `_coreBuilders` — legacy IMiWidgetBuilder style
- `_coreNewBuilders` — modern Function(ComponentConfig) style

**Impact:**
- Lookup priority: new style first (ignores legacy if same key exists)
- Code duplication — component may be registered in both places
- Inconsistency — legacy builders follow different contract

**Status:** New components use modern style; legacy builders not removed for backward compatibility.

**Migration path:** Gradually migrate legacy builders to Function style; remove IMiWidgetBuilder references when no longer used.

---

## ParamDeprecated Not Removed

**Issue:** `ParamDeprecated` in `lib/src/core/models/ParamDeprecated.dart` scheduled for removal by end February 2025 but still in codebase.

**Impact:** New code uses `Param<T, E>` but old code may reference deprecated class.

**Status:** Removal is overdue; needs cleanup pass.

---

## MiProcessor Rarely Used

**Issue:** `MiProcessor.process()` abstract method exists but few cubits actually call it.

**Impact:** Optional data transformation is optional in practice (most configs skip directly to MiFactory).

**Status:** Code still exists but underutilized. Consider removing if no active uses found.

---

## CaptureUserAgentMobile No-op

**Issue:** `CaptureUserAgentMobile` action references disabled `FkUserAgent` plugin.

**Location:** `lib/src/core/actions/CaptureUserAgentMobile.dart`

**Impact:** Action fires but returns empty map; no user agent captured on mobile.

**Status:** Plugin disabled due to maintenance issues. Consider alternative or remove action.

---

## Timer Lifecycle Not Managed

**Issue:** `TimerActions` doesn't auto-cancel timer on cubit cleanup.

**Location:** `lib/src/core/actions/TimerActions.dart`

**Impact:** Timer may continue counting if page is popped; affects resource usage.

**Status:** Manual cancellation required or timer waits until end.

**Fix:** Hook timer.cancel() in MiCubit.close() or add timeout.

---

## Template String Lookup Ambiguity

**Issue:** `DataUtil.resolveValue()` resolves `${key}` with multiple sources:

- Local state data
- Global state (AppBloc.globalData)
- Storage (encrypted storage)
- Hardcoded (root, global, storage prefixes)

**Impact:** Unexpected resolution if multiple sources define same key.

**Status:** Prefix convention (`${global.x}`, `${storage.x}`) mitigates but not enforced.

---

## Conditional Expression Syntax Inconsistency

**Issue:** Conditional maps support both string operators and nested conditions, but nesting depth not validated.

**Location:** `lib/src/core/utils/ConditionalsUtil.dart`

**Impact:** Deep nesting (3+ levels) may cause stack overflow or unpredictable evaluation.

**Status:** No maximum depth enforced; users should avoid deep nesting.

---

## Error Handling in ApiCallAction

**Issue:** `ApiCallAction` checks `exceptionHandler.successCode` against response status, but if status not 2xx, action still throws `SnackbarException`.

**Location:** `lib/src/core/actions/ApiCallAction.dart`

**Impact:** Error branch actions run, then exception thrown (double handling).

**Status:** Intended flow; not a bug. Error branch can modify state or throw DoNothingException to halt.

---

## Missing Tests for Core Actions

**Issue:** Core action classes lack comprehensive unit tests.

**Impact:** Regressions may slip through; hard to validate parameter combinations.

**Status:** Test suite exists but incomplete. Add coverage for all 35+ actions.

---

## No Action Validation Before Dispatch

**Issue:** `MiCubit.invokeAction()` doesn't validate action map schema before passing to handler.

**Impact:** Invalid parameter names are silently ignored; no early feedback.

**Status:** Runtime errors in action provide some feedback; consider JSON schema validation.

---

## Builder Lookup Returns Null Silently

**Issue:** `MiFactory.build()` and `resolve()` return `null` if component key not found.

**Impact:** Widget tree has gaps; no error logged; hard to debug typos.

**Status:** Silent failure by design; consider debug warning.

---

## Context Required in MiCubit Constructor

**Issue:** MiCubit constructor requires `BuildContext` to read repositories via `context.read()`.

**Impact:** Cubit tightly coupled to UI context; can't instantiate outside widget tree.

**Status:** By design; allows repository injection. Workaround: use explicit constructor params instead.

---

## StorageRepository Async Interface, Sync Cache

**Issue:** `StorageRepository.readSync()` returns cached value (no I/O), but cache only populated at `init()`.

**Impact:** Writes via `write()` are async; sync reads return stale data until app restart.

**Status:** Intentional trade-off for performance. Call `init()` after write if sync read needed.

---

## No Built-in Retry Logic for ApiCallAction

**Issue:** API failures in `ApiCallAction` don't retry; error action runs once.

**Impact:** Network transients cause permanent failure; app must implement retry as separate action.

**Status:** Retry logic deferred to application layer.

---

## Exception Handler Not Customizable Per Action

**Issue:** `IMiExceptionHandler` is cubit-wide; can't override error handling per action call.

**Impact:** All API calls use same status code / error message keys.

**Status:** Custom cubits can override `handleError()` for page-specific logic.

---

## TODO: Logging

**Issue:** No centralized action logging; hard to trace action dispatch.

**Location:** `MiCubit.invokeAction()`, `MiFactory.resolve()`

**Impact:** Debugging data flow requires print statements or breakpoints.

**Status:** Consider adding debug logging with flag for production builds.

---

## TODO: Performance

**Issue:** Deep template string resolution or large list iteration may be slow.

**Location:** `DataUtil.resolveValue()`, `IterateListAction`

**Impact:** Janky UI on large datasets; no built-in batching or debouncing.

**Status:** Optimize in application layer (e.g., paginate lists, batch API calls).

---

## Summary

mEye core is production-ready for typical JSON-driven pages. Known gaps:

- Dual builder styles need consolidation
- Deprecated code needs removal
- Timer lifecycle management needs formalization
- Performance optimization deferred to app layer
- Enhanced logging and error handling would improve DX

← Back to [Implementation reference](README.md)

# Tests — rules

Load when: adding or editing tests.

## Running Tests

```bash
flutter test                          # All tests
flutter test test/data_util_test.dart # Single file
flutter test test/orderFlow.dart
flutter test test/meye_test.dart
```

## Test Files

### orderFlow.dart

Action flow fixture; defines order action response structure with nested actions (init, messageFlow, etc.). Not actively tested; serves as data reference for understanding mEye's action chaining. Defines ActionType enum for common action types.

**Location:** `test/orderFlow.dart`

### data_util_test.dart

Tests for DataUtil nested map operations (mentioned in documentation/testing.md but currently does not exist; flagged as stale).

**Location:** `test/data_util_test.dart`

### responsive_sidebar_test.dart

Covers `ResponsiveBuilder.hasRoomForPermanentSidebar`, the shared predicate deciding permanent side nav vs. modal drawer. Guards the regression where a landscape phone (wide but short) read as a tablet and pinned the nav open with no way to dismiss it.

**Location:** `test/responsive_sidebar_test.dart`

### meye_test.dart

Placeholder test file; currently holds a single trivial `expect(true, isTrue)` test reserved for future mEye core package tests.

**Location:** `test/meye_test.dart`

## Conventions

- Use `flutter_test` for test harness and matchers
- Test files live directly under test/ (no subdirs)
- Focus on utility/data model tests (core mEye runtime is tested downstream in host apps)
- See documentation/testing.md for full details

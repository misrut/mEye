# Testing

Three unit test files covering utility functions and placeholder tests.

## Running Tests

Run all tests with:

```bash
flutter test
```

Or run a specific test file:

```bash
flutter test test/data_util_test.dart
flutter test test/orderFlow.dart
flutter test test/meye_test.dart
```

---

## Test Files

### orderFlow.dart

Test fixture for order action flow.

**Location:** `test/orderFlow.dart`

- Defines `response` map with action list (init, messageFlow, etc.)
- Action types: actionList, navigate, api, setSuggestions, addMessage, removeMessage, refreshUI, setData
- No test functions; serves as data reference for flow validation
- Used to verify action chain execution (not actively tested)

### data_util_test.dart

Tests for DataUtil nested map operations.

**Location:** `test/data_util_test.dart`

- Uses flutter_test
- **Test 1:** `updateValue()` creates nested maps when intermediate keys are null; asserts `data['a']['b']['c'] == 42`
- **Test 2:** `updateValue()` creates cartBaseData container; asserts `data['cartBaseData']['ITEMS'] == []`
- **Test 3:** `updateValue()` preserves sibling keys (e.g., MERCH_ID) when updating nested values
- Confirms DataUtil handles deep object creation in dynamic maps

### meye_test.dart

Smoke test for the public entry points.

**Location:** `test/meye_test.dart`

- Both barrels (`meye.dart`, `meye_extend.dart`) load together and `MiDataKeys.defaults` is populated
- A fresh `MiExtensionRegistry` has no actions, builders, page layouts, cubits or hooks installed

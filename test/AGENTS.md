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

### data_util_root_list_key_test.dart

Covers `DataUtil.updateWidgetArgs` with a `${root.X}` list key: rows read and write their own fields (`${USED_IN}`, `${PICKED}`), also inside a sheet opened from another list's row. Guards the regression where every row of such a list resolved to null (item page photo sheet showed "Not used yet" for all photos).

**Location:** `test/data_util_root_list_key_test.dart`

### meye_test.dart

Smoke test for the public entry points: `meye.dart` and `meye_extend.dart` load together, `MiDataKeys.defaults` is populated, and a fresh `MiExtensionRegistry` has nothing installed.

**Location:** `test/meye_test.dart`

### mi_data_keys_test.dart

Pins the `MiDataKeys` defaults to the Misrut literals (`USER_ID`, `MERCH_ID`, `TOKEN`, `DATA`, `user`/`getUserDetails`) and keeps the secure-storage keys stable: changing `userStorageKey`/`tokenStorageKey` logs every installed user out.

**Location:** `test/mi_data_keys_test.dart`

### user_model_test.dart

Covers `User` reading identity fields through `MiDataKeys` (default and custom keys), `merchantType`, and `User.empty`.

**Location:** `test/user_model_test.dart`

### user_repository_test.dart

Covers `IUserRepository.setUser` (assigns the base `user` field, writes `userStorageKey`) and `clear()`, using `implements` + `noSuchMethod` fakes.

**Location:** `test/user_repository_test.dart`

### extension_registry_test.dart

Covers `MiExtensionRegistry`: `install` merges extensions (later wins, hooks concatenated), is idempotent, `setting()` and `reset()`.

**Location:** `test/extension_registry_test.dart`

### image_compression_preset_test.dart

Covers `ImageCompressionPreset.resolve`: null, empty, unknown, non-string and unresolved-template values fall back to `high`; case and whitespace are ignored; `high` equals the original recipe (quality 65, 500x800, inSampleSize 2, JPEG pass, camera cap 1000); only `none` skips; quality and minWidth increase `high` < `medium` < `low`.

**Location:** `test/image_compression_preset_test.dart`

### text_field_sync_test.dart

Covers `TextFieldSync.nextText`: the first build never overwrites; a sheet reopened for another record, or data reset to empty or null, replaces the controller text; typing is left alone until the data catches up; number fields keep `1.` / `1.50` while the data holds `1.0` / `1.5`. Guards the regression where a reopened bottom sheet showed the previous record's text.

**Location:** `test/text_field_sync_test.dart`

### no_domain_literals_test.dart

Guard that walks `lib/` and fails on Misrut/Foodla domain literals (identity/order keys, `/gl`-style routes, hard-coded hosts, brand names) outside the allowlist (`MiDataKeys.dart`, `Constants.dart`). Reports `file:line:literal`.

**Location:** `test/no_domain_literals_test.dart`

## Conventions

- Use `flutter_test` for test harness and matchers
- Test files live directly under test/ (no subdirs)
- Focus on utility/data model tests (core mEye runtime is tested downstream in host apps)
- See documentation/testing.md for full details

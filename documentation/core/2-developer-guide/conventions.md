# Conventions

← [Developer guide](README.md) · [Core hub](../INDEX.md)

Naming, folder layout, and registration patterns in mEye core.

---

## Folder Layout

```
lib/src/core/
├── MiFactory.dart           # Component builder registry
├── MiProcessor.dart         # Data transformation interface
├── MiAction.dart            # Action base class
├── actions/                 # Concrete action classes (~35 files)
│   ├── NavigationAction.dart
│   ├── ApiCallAction.dart
│   ├── UpdateDataAction.dart
│   └── ... (30+ more)
├── bloc/                    # Page-level state (AppBloc, AppStatus, etc.)
│   └── AppBloc/
├── cubit/
│   ├── MiCubit.dart         # Abstract base for page cubits
│   └── MiState.dart         # Immutable state container
├── exception/               # Exception hierarchy
│   ├── MiExceptionHandler.dart
│   ├── ValidationException.dart
│   ├── SnackbarException.dart
│   └── DoNothingException.dart
├── helpers/                 # JSON value → Flutter type converters
│   ├── ColorHelper.dart     # "#RRGGBB" → Color
│   ├── AlignmentHelper.dart # "topLeft" → Alignment
│   ├── TextHelper.dart      # Config → MiText with theme
│   └── ... (17 files total)
├── models/                  # Data classes
│   ├── MiException.dart
│   ├── PageState.dart       # enum: loading, error, success, ...
│   ├── ComponentConfig.dart # Builder input bundle
│   ├── StateVariable.dart   # Widget internal state holder
│   ├── Param.dart           # Type-safe param declaration
│   └── User.dart            # Authenticated user model
├── repositories/            # Data access abstraction
│   ├── APIRepository.dart   # HTTP client + token mgmt
│   ├── StorageRepository.dart # Encrypted local storage
│   ├── AppRepository.dart   # Config loading + status
│   ├── IAppRepository.dart  # Interface
│   ├── IUserRepository.dart # Interface
│   └── IMiReportingRepository.dart # Error reporting interface
├── uiComponents/            # Reusable component builders
│   ├── IMiWidget.dart       # Component interface
│   ├── IMiWidgetBuilder.dart # Builder interface
│   ├── CardWithBgPageLayout/
│   ├── MapPageLayout/
│   ├── ResponsiveBuilder/
│   └── ... (dozens of components)
└── utils/                   # Stateless helper functions
    ├── DataUtil.dart        # Template ${} resolution
    ├── ConditionalsUtil.dart # Condition evaluation
    ├── PrintUtil.dart       # Invoice PDF generation
    ├── ImagePickerUtil.dart
    └── ... (7 total)
```

---

## Action Naming & Registration

**File location:** `lib/src/core/actions/<ActionName>.dart`

**Class naming:** PascalCase (e.g., `NavigationAction`, `ApiCallAction`)

**actionType key:** camelCase or kebab-case to match action (e.g., "navigate", "apiCall", "updateData")

**Implementation pattern:**

```dart
// File: lib/src/core/actions/MyCustomAction.dart
import 'package:meye/src/core/MiAction.dart';

class MyCustomAction extends MiAction {
  const MyCustomAction();
  
  @override
  FutureOr<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Resolve config from action map
    var myParam = resolve(action['myParam'], cubit, data, widgetArgs);
    
    // Read state
    var existingValue = getValue(
      key: 'someKey',
      cubit: cubit,
      data: data,
      widgetArgs: widgetArgs,
    );
    
    // Do work
    var result = await someOperation(myParam);
    
    // Update state and return
    updateValue(
      key: 'resultKey',
      value: result,
      data: data,
      widgetArgs: widgetArgs,
    );
    
    return {}; // Return map (may be empty)
  }
}
```

**Registration** in `MiCubit.getActionHandler()`:

```dart
case "myCustom":
  return MyCustomAction();
```

---

## Component (Widget) Naming & Registration

**File location:** `lib/src/core/uiComponents/<ComponentName>/<ComponentName>.dart`

**Component key:** PascalCase (e.g., "MiButton", "MiText", "MiColumn")

**Builder pattern (modern):**

```dart
// In MiFactory._coreNewBuilders initialization
"MiMyComponent": (config) => MiMyComponent(
  text: resolveParam<String>(config, 'text'),
  onTap: (widgetArgs) => config.cubit.invokeAction(
    config.config['onTap'],
    widgetArgs: widgetArgs,
  ),
  // ... other params
),
```

**Builder interface (legacy):**

```dart
class MiMyComponentBuilder implements IMiWidgetBuilder {
  @override
  Widget build(
    Map? component,
    MiCubit cubit,
    Map? widgetArgs,
  ) => MiMyComponent(...);
}
```

---

## Repository Interface Pattern

**Interface file:** `lib/src/core/repositories/I<RepositoryName>.dart`

**Implementation file:** `lib/src/core/repositories/<RepositoryName>.dart`

**Pattern:**

```dart
// IMyRepository.dart
abstract class IMyRepository {
  Future<Map> fetchData(String id);
  void clearCache();
}

// MyRepository.dart
class MyRepository implements IMyRepository {
  @override
  Future<Map> fetchData(String id) async {
    // HTTP call via injected client
  }
  
  @override
  void clearCache() { }
}
```

**Injection in MiCubit:**

```dart
var repository = context.read<IMyRepository>();
```

---

## Exception Hierarchy

**Base:** `MiException` (code, message, optional data)

**Subclasses:**
- `ValidationException` — form validation failed (display field feedback, no state change)
- `SnackbarException` — display error toast (emits `silentError`, then `silentSuccess` after 2s)
- `DoNothingException` — silently halt (no UI feedback, action chain stops)

**Usage in action:**

```dart
if (validationFailed) {
  throw ValidationException("Email invalid");
}
if (apiError) {
  throw SnackbarException("Server error, try again");
}
if (businessLogicForbids) {
  throw DoNothingException();
}
```

**Caught by:**

```dart
MiCubit.handleError(exception) {
  if (exception is ValidationException) {
    // Emit no state change; validators already showed UI
  } else if (exception is SnackbarException) {
    // Emit silentError, show toast, then silentSuccess
  } else if (exception is DoNothingException) {
    // Emit no state change; action chain stops
  }
}
```

---

## Helper Naming

**File location:** `lib/src/core/helpers/<HelperName>.dart`

**Class naming:** `<Type>Helper` (e.g., `ColorHelper`, `AlignmentHelper`)

**Pattern:**

```dart
// ColorHelper.dart
class ColorHelper {
  static Color? get(String? value) {
    if (value == null) return null;
    if (value == 'transparent') return Colors.transparent;
    if (value.startsWith('#')) {
      // Parse hex; support opacity suffix (#RRGGBB.opacity)
      return _parseHex(value);
    }
    return _themeColor(value); // lookup in theme
  }
}

// Usage
var color = ColorHelper.get(config['color']);
```

---

## Utility Naming

**File location:** `lib/src/core/utils/<UtilName>.dart`

**Class naming:** `<Name>Util` (e.g., `DataUtil`, `ConditionalsUtil`)

**Pattern:** Static utility methods, no state.

```dart
class DataUtil {
  static dynamic getValue({
    required String key,
    required Map data,
    // ...
  }) { }
  
  static dynamic updateValue({
    required String key,
    required dynamic value,
    required Map data,
    // ...
  }) { }
}
```

---

## JSON Config Naming

Consistently use camelCase for all JSON keys:

```json
{
  "component": "MiText",
  "text": "${userName}",
  "textSize": 16,
  "textColor": "#FFFFFF",
  "onTap": {
    "actionType": "navigate",
    "pageName": "detailPage",
    "pageArgs": {
      "itemId": "${selectedItem.id}"
    }
  }
}
```

---

## For New Extensions

- [Extending](extending.md) — checklist for new action/component/repository

← Back to [Developer guide](README.md)

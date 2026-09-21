# Extending mEye Core

← [Developer guide](README.md) · [Core hub](../INDEX.md)

Checklist for adding a new action, repository interface, or component to the core framework.

---

## Adding a New Action

### Checklist

1. **Create the class**
   - File: `lib/src/core/actions/<ActionName>.dart`
   - Extend `MiAction`
   - Implement `execute()` method returning `FutureOr<Map>`

2. **Use value resolution helpers**
   - `resolve()` for config values + conditionals
   - `getValue()` for state read (dot-notation support)
   - `updateValue()` for state write (nested paths)

3. **Handle exceptions appropriately**
   - `ValidationException` — form validation failure
   - `SnackbarException` — display error toast to user
   - `DoNothingException` — silently halt (no UI)

4. **Return data**
   - `execute()` must return `Map` (may be empty)
   - Any updates to `data` are merged back into state

5. **Register in MiCubit**
   - Add case in `MiCubit.getActionHandler()`
   - Map actionType string (e.g., "myAction") to new instance

6. **Update documentation**
   - Add entry to [actions.md](../actions.md) with location, actionType key, params, gotcha

7. **Test if needed**
   - Unit test for `execute()` logic (mock cubit, data, widgetArgs)
   - Integration test in cubit subclass

### Example: Simple State Update Action

```dart
// File: lib/src/core/actions/IncrementCounterAction.dart
import 'dart:async';
import 'package:meye/src/core/MiAction.dart';

class IncrementCounterAction extends MiAction {
  const IncrementCounterAction();
  
  @override
  FutureOr<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) {
    var currentCount = getValue(
      key: action['counterKey'] ?? 'count',
      cubit: cubit,
      data: data,
      widgetArgs: widgetArgs,
      canReturnNull: true,
    ) ?? 0;
    
    var newCount = currentCount + (action['increment'] ?? 1);
    
    updateValue(
      key: action['counterKey'] ?? 'count',
      value: newCount,
      data: data,
      widgetArgs: widgetArgs,
    );
    
    return {}; // No extra data to return
  }
}
```

**In MiCubit:**

```dart
case "incrementCounter":
  return IncrementCounterAction();
```

**In JSON:**

```json
{
  "component": "MiButton",
  "text": "Increment",
  "onTap": {
    "actionType": "incrementCounter",
    "counterKey": "myCounter",
    "increment": 5
  }
}
```

---

## Adding a New Repository Interface

### Checklist

1. **Create interface**
   - File: `lib/src/core/repositories/I<RepositoryName>.dart`
   - Define abstract methods

2. **Create implementation**
   - File: `lib/src/core/repositories/<RepositoryName>.dart`
   - Implement all interface methods

3. **Inject into MiCubit**
   - Add field in `MiCubit` constructor
   - Use `context.read<IMyRepository?>()`

4. **Use in actions**
   - Actions access via `cubit.<repository>`
   - Example: `cubit.apiRepository.post(...)`

5. **Update documentation**
   - Add entry to [repositories.md](../repositories.md)

### Example: Custom Cache Repository

```dart
// File: lib/src/core/repositories/ICacheRepository.dart
abstract class ICacheRepository {
  Future<void> set(String key, dynamic value);
  Future<dynamic> get(String key);
  Future<void> delete(String key);
  Future<void> clear();
}

// File: lib/src/core/repositories/CacheRepository.dart
class CacheRepository implements ICacheRepository {
  final Map<String, dynamic> _cache = {};
  
  @override
  Future<void> set(String key, dynamic value) async {
    _cache[key] = value;
  }
  
  @override
  Future<dynamic> get(String key) async {
    return _cache[key];
  }
  
  @override
  Future<void> delete(String key) async {
    _cache.remove(key);
  }
  
  @override
  Future<void> clear() async {
    _cache.clear();
  }
}
```

**In MiCubit:**

```dart
abstract class MiCubit<T extends MiState> extends Cubit<T> {
  // ... other fields ...
  ICacheRepository? cacheRepository;
  
  MiCubit(T initialState, {required this.context})
      : cacheRepository = context.read<ICacheRepository?>(),
        // ... other injections ...
        super(initialState);
}
```

**In action:**

```dart
var cached = await cubit.cacheRepository?.get('myKey');
```

---

## Adding a New Component (Widget)

### Checklist

1. **Create widget file**
   - File: `lib/src/core/uiComponents/<ComponentName>/<ComponentName>.dart`
   - Extend `StatelessWidget` or `StatefulWidget`
   - Accept theme, data, and action callbacks in constructor

2. **Create builder file (modern style)**
   - File: `lib/src/core/uiComponents/<ComponentName>/<ComponentName>Builder.dart`
   - Function signature: `(ComponentConfig) -> Widget`

3. **Register in MiFactory**
   - Add to `_coreNewBuilders` map in `MiFactory.__init`
   - Key: PascalCase component name (e.g., "MiMyComponent")
   - Value: builder function

4. **Use resolveParam helper**
   - Resolve JSON config to Dart types
   - Support template strings and conditionals

5. **Wire up actions**
   - Callbacks like `onTap` → `config.cubit.invokeAction()`
   - Pass widget args for context (list index, parent data)

6. **Update documentation**
   - Add entry to [ui-components/INDEX.md](../ui-components/INDEX.md)

### Example: Simple Text Button Component

```dart
// File: lib/src/core/uiComponents/MiSimpleButton/MiSimpleButton.dart
import 'package:flutter/material.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';

class MiSimpleButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  
  const MiSimpleButton({
    required this.text,
    this.onTap,
    this.backgroundColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.blue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}

// File: lib/src/core/uiComponents/MiSimpleButton/MiSimpleButtonBuilder.dart
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/helpers/ColorHelper.dart';

Widget mISimpleButtonBuilder(ComponentConfig config) {
  final text = config.config['text'] ?? '';
  final bgColor = ColorHelper.get(config.config['backgroundColor']);
  
  return MiSimpleButton(
    text: text,
    backgroundColor: bgColor,
    onTap: () async {
      if (config.config['onTap'] != null) {
        await config.cubit.invokeAction(
          config.config['onTap'],
          widgetArgs: config.widgetArgs,
        );
      }
    },
  );
}
```

**In MiFactory:**

```dart
_coreNewBuilders = {
  "MiSimpleButton": mISimpleButtonBuilder,
  // ... other components ...
};
```

**In JSON:**

```json
{
  "component": "MiSimpleButton",
  "text": "Click me",
  "backgroundColor": "#0066FF",
  "onTap": {
    "actionType": "navigate",
    "pageName": "nextPage"
  }
}
```

---

## Testing Guidelines

### Unit Test Example

```dart
// test/actions/my_action_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:meye/src/core/actions/MyCustomAction.dart';

void main() {
  group('MyCustomAction', () {
    test('execute updates state correctly', () async {
      // Arrange
      final mockCubit = MockMiCubit();
      final data = {'count': 5};
      final action = {'increment': 3};
      
      when(mockCubit.context).thenReturn(MockBuildContext());
      
      // Act
      final result = await MyCustomAction().execute(
        mockCubit,
        null,
        action,
        data,
      );
      
      // Assert
      expect(result, isA<Map>());
      expect(data['count'], equals(8));
    });
  });
}
```

---

## Common Pitfalls

1. **Forgetting to return a Map from action** — `execute()` must return Map, even if empty
2. **Not catching domain exceptions** — handle business logic errors with appropriate exception types
3. **Mutating data without `updateValue()`** — always use helper to ensure state consistency
4. **Skipping registration** — add action to `MiCubit.getActionHandler()`
5. **Hard-coded values** — resolve all config from action map; use `resolve()` helpers

---

← Back to [Developer guide](README.md)

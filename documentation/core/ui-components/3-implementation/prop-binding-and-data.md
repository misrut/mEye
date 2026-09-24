# Prop binding and data resolution

← [Implementation details](README.md)

## The ${ } binding syntax

Component props can reference dynamic data using **placeholder syntax**: `${keyPath}`.

The key path is resolved in order against:
1. `extraArgs` (widgetArgs) — loop indices, list item data
2. `cubit.state.data` — page state
3. `global.*` — app-level global state
4. `storage.*` — device-persisted values

**Examples:**

```json
// Simple key
{ "label": "${userName}" }         // Look up data['userName']

// Nested path
{ "text": "${user.profile.name}" }  // data['user']['profile']['name']

// Array index
{ "item": "${items[0]}" }          // data['items'][0]

// Global state
{ "theme": "${global.settings.theme}" }  // appBloc.state.globalData['settings']['theme']

// Storage
{ "token": "${storage.authToken}" }  // storageRepository.readSync('authToken')

// Parent context (loop)
{ "id": "${itemId}" }              // widgetArgs['itemId'] (from parent ListView)

// Entire state
{ "data": "${root}" }              // entire data map
```

## Resolution pipeline

When a component resolves a prop with a binding:

### Step 1: Extract the binding

**WidgetHelper.resolveParam()** gets the raw JSON value:

```dart
T? resolveParam<T, E>({
  required Param<T, E> param,
  required ComponentConfig componentConfig,
  ...
}) {
  String key = param.key;
  dynamic value = componentConfig.config?[key];  // Get raw JSON value
  // ...
}
```

For `{ "label": "${userName}" }`, `value = "${userName}"`.

### Step 2: Expand the binding

**WidgetHelper.resolve()** checks if value starts with `$`:

```dart
static dynamic resolve({
  dynamic value,
  MiCubit? cubit,
  Map? widgetArgs,
  bool root = false,
}) {
  if (value is String && value.isNotEmpty && value[0] == '\$') {
    // It's a binding; resolve it
    Function(String key) getValue = _getValueFunction(...);
    value = getValue(value);
  }
  return value;
}
```

### Step 3: Lookup the key

**DataUtil.getValue()** finds `${...}` patterns and extracts keys:

```dart
static final RegExp _placeholderPattern = RegExp(r'\${(.*?)}');

// Input: "${userName}"
// Match: ["${userName}"]
// Extracted key: "userName"

// Then call _getValueByKey() to resolve "userName"
```

### Step 4: Resolve the key path

**DataUtil._getValueByKey()** and **_resolveKey()** traverse the state:

```dart
static dynamic _getValueByKey({
  required String? key,
  required Map? data,
  required Map? extraArgs,
  required BuildContext context,
}) {
  // Check special prefixes
  if (key.startsWith("global")) {
    // e.g., "global.settings.theme"
    List<String> parts = _separateKey(key);  // ["global", "settings", "theme"]
    if (parts[1] == 'user') {
      Map user = context.read<IUserRepository>().user ?? {};
      return user[parts[2]];
    } else {
      AppBloc appBloc = context.read<AppBloc>();
      return appBloc.state.globalData[parts[1]];
    }
  }
  if (key.startsWith("storage")) {
    List<String> parts = _separateKey(key);  // ["storage", "authToken"]
    StorageRepository repo = context.read<StorageRepository>();
    return repo.readSync(key: parts[1]);
  }
  
  // Standard lookup in data or widgetArgs
  if (key.startsWith("root")) {
    if (key == 'root') return data;
    key = key.substring(5);  // Remove "root."
  } else if ((extraArgs?['keys'] as List?).isNotEmpty) {
    // In a loop: prepend loop context keys
    key = _buildContextKey(extraArgs['keys']) + key;
  }
  
  // Traverse nested path
  List<String> pathParts = _separateKey(key);
  return _resolveKey(keys: pathParts, data: data);
}
```

**_separateKey()** splits on `.` (and handles array indices):

```dart
// Input: "user.profile.name"
// Output: ["user", "profile", "name"]

// Input: "items[0]"
// Output: ["items", "0"]
```

**_resolveKey()** recursively traverses:

```dart
static dynamic _resolveKey({
  required List<String> keys,
  required dynamic data,
}) {
  String key = keys.removeAt(0);
  
  if (key == 'this') return data;           // Self-reference
  if (key == 'length') return (data as List).length;  // Array length
  
  if (data is Map) {
    data = data[key];                       // data['user']
  } else if (data is List) {
    data = data[int.parse(key)];            // data[0]
  }
  
  if (keys.isNotEmpty) {
    return _resolveKey(keys: keys, data: data);  // Recurse
  }
  return data;  // Leaf value
}
```

## Type conversion (Param helpers)

After expansion, if the Param has a **helper function**, it's called to convert the resolved value:

```dart
final Param<double, num> width = 
    const Param('width', helper: DoubleHelper.get);

// Resolved value is "16.5" (string or num)
// DoubleHelper.get("16.5") → 16.5 (double)
```

## Color resolution

Colors are special-cased in `resolveParam()`:

```dart
if (T == Color && value is String) {
  return resolveColor(color: value, cubit: componentConfig.cubit);
}
```

**WidgetHelper.resolveColor()** maps color names to Flutter Colors:

```dart
static Color? resolveColor({String? color, MiCubit? cubit}) {
  return cubit?.themeRepository.helper.get(color);
}
```

The theme repository holds a map like:

```dart
{
  'primary': Color(0xFF2196F3),
  'error': Color(0xFFFF5252),
  'success': Color(0xFF4CAF50),
  'warn': Color(0xFFFFC107),
}
```

## Theme defaults

If a prop is **null** in JSON and has no binding, `resolveParam()` falls back to theme defaults:

```dart
if (value == null) {
  E? defaultValue;
  if (priorityDefaultValue != null) {
    defaultValue = priorityDefaultValue;
  }
  // Check component theme overrides
  defaultValue ??= componentConfig.cubit?.themeRepository
      .getDefaultFromComponentTheme(param: param, componentName: componentName);
  // Check Param default
  defaultValue ??= param.defaultValue;
  value = defaultValue;
}
```

**Example:** MiButton theme might specify `type: "filled"` as default, so a button without `"type"` in JSON becomes `"filled"` automatically.

## Loop context (widgetArgs)

Lists (MiListView, MiColumn children, etc.) pass **widgetArgs** to each child:

```json
{
  "component": "listView",
  "items": "${products}",
  "itemBuilder": {
    "component": "container",
    "child": {
      "component": "text",
      "text": "${itemName}"  // Resolves against loop item data
    }
  }
}
```

**MiListView** does:
```dart
for (var item in items) {
  Map itemWidgetArgs = {
    'item': item,
    'itemId': item['id'],
    'itemName': item['name'],
    ...widgetArgs,  // Preserve parent context
  };
  widgets.add(factory.build(itemBuilder, cubit, itemWidgetArgs));
}
```

Child props like `${itemName}` resolve against the loop item's `widgetArgs`, not the main state.

## Nested component binding

When building nested components (e.g., a Text inside a Button), both parent and child see the same `widgetArgs` and `cubit.state.data`:

```dart
// Parent Button
const MiButton({
  label: "${buttonLabel}",  // Resolves in Button's context
  icon: { "component": "icon", "name": "${iconName}" }  // Also resolves in same context
});

// Both ${buttonLabel} and ${iconName} look up in the same state and widgetArgs
```

---

**Related:**
- [Architecture](../2-developer-guide/architecture.md) — prop resolution in context
- [DataUtil.dart source](https://github.com/path/to/meye) — actual RegExp and resolution code

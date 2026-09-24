# Extending

← [Developer guide](README.md) · [Documentation hub](../../README.md)

How to add a new cart action or custom UI component.

---

## Adding a New Cart Action

### 1. Create Action Class

**File:** `lib/src/features/cart/actions/MyCartAction.dart`

```dart
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';

class MyCartAction extends MiAction {
  static const String actionType = 'cartAction_myAction';
  const MyCartAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Read config
    String? productIdKey = getValue(
      key: "\${cart.productIdKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (productIdKey == null) return data;

    // Perform work
    Map productCartMap = getValue(...) ?? {};
    productCartMap[key] = updatedValue;

    // Write back
    updateValue(key: "\${cart.productCartMap}", value: productCartMap, ...);

    // Persist if needed
    return CartUtil.persistCartAfterChange(cubit, data, widgetArgs: widgetArgs);
  }
}
```

### 2. Register in CartCubit

**File:** `lib/src/features/cart/cubit/CartCubit.dart`

```dart
@override
Map<String, MiAction>? getAdditionalChatActionProcessors() {
  return {
    // ... existing actions ...
    MyCartAction.actionType: const MyCartAction(),
  };
}
```

### 3. Invoke from JSON

```json
{
  "actionType": "cartAction",
  "actionName": "myAction",
  "param1": "value"
}
```

---

## Custom Options or Batch Sheet

### 1. Extend OptionsSheet

**File:** `lib/src/features/cart/ui/CustomOptionsSheet/CustomOptionsSheet.dart`

```dart
class CustomOptionsSheet extends MiStatefulWidget {
  final Map product;
  final Future<void> Function(Map<String, dynamic> selectionData) onIncrementSelection;
  
  const CustomOptionsSheet({
    required this.product,
    required this.onIncrementSelection,
  });

  @override
  State<CustomOptionsSheet> createState() => _CustomOptionsSheetState();
}

class _CustomOptionsSheetState extends MiWidgetState<CustomOptionsSheet> {
  // ... your custom UI ...
}
```

### 2. Show from ShowOptionsSheetAction

Edit `lib/src/features/cart/actions/ShowOptionsSheetAction.dart`:
```dart
WoltModalSheet.show(
  context: cubit.context,
  pageListBuilder: (context) => [
    WoltModalSheetPage(
      hasTopBarLayer: false,
      child: CustomOptionsSheet(
        product: product,
        onIncrementSelection: (selectionData) async {
          // ... handle selection ...
        },
      ),
    ),
  ],
);
```

---

## Updating Cart Field Mappings

To add new fields to cart lines, edit the page JSON:

```json
{
  "cart": {
    "productIdKey": "CUST_ORDER_DETAIL_ITEM_ID",
    "productQuantityKey": "CUST_ORDER_DETAIL_QTY",
    "productKeyMapping": {
      "ITEM_ID": "CUST_ORDER_DETAIL_ITEM_ID",
      "ITEM_NAME": "CUST_ORDER_DETAIL_ITEM_NAME",
      "ITEM_PRICE": "CUST_ORDER_DETAIL_ITEM_PRICE",
      "NEW_FIELD": "CUST_ORDER_DETAIL_NEW_FIELD"
    }
  }
}
```

Increment/Decrement actions automatically apply the mapping.

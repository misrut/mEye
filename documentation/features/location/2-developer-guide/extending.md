# Extending the Feature

> **Note (mEye 4.0.0):** `DeliveryBloc`, `LocationBloc` and the delivery-specific parts described below were removed from mEye. Delivery logic (`IDeliveryRepository`, accept/mark-delivered actions, the no-location overlay) now lives in the private `misrut_commerce` package and is wired in through the extension API (`documentation/core/extension-api.md`). This page is kept as design history.

## Adding a new location action

JSON-driven actions let UI trigger location operations without Dart.

**Example: Request Permission Action**

1. Create `lib/src/features/location/actions/RequestLocationPermissionAction.dart`:

```dart
class RequestLocationPermissionAction extends MiAction {
  static const String actionType = 'requestLocationPermission';
  
  @override
  Future<Map> execute(MiCubit cubit, Map? widgetArgs, Map action, Map data) async {
    String result = action['result'];
    LocationPermissionStatus status =
        await cubit.locationRepository?.requestPermission() ?? 
        LocationPermissionStatus.unableToDetermine;
    updateValue(
      key: result,
      value: status.name,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }
}
```

2. Register in action registry (app-specific):

```dart
case RequestLocationPermissionAction.actionType:
  return RequestLocationPermissionAction();
```

3. Use in JSON route:

```json
{
  "actionType": "requestLocationPermission",
  "result": "permissionStatus"
}
```

## Adding a new delivery state

Extend DeliveryBloc to track additional delivery context (e.g., active route, estimated delivery time).

**Example: Track Active Route**

1. Update DeliveryState:

```dart
class DeliveryState extends Equatable {
  final String? activeRouteId;
  final List<String> deliveredOrders;
  // ... existing fields
}
```

2. Add method to DeliveryBloc:

```dart
Future<void> setActiveRoute(String routeId) async {
  emit(state.copyWith(activeRouteId: routeId));
  await emitLocation(); // Restart service with new context
}
```

3. Update `emitLocation()` to pass route context to FlutterBackgroundService.

## Implementing IDeliveryRepository for your app

**Required methods:**

```dart
class MyDeliveryRepository extends IDeliveryRepository {
  @override
  Future<int> getOrderCount() async {
    // Call your API endpoint; parse response
    Map response = await apiRepository.post(
      path: '/gl',
      data: {...},
    );
    return (response['DATA']['ITEMS'] as List).length;
  }

  @override
  void emitLocation() async {
    final service = FlutterBackgroundService();
    if (orderCount > 0) {
      await service.startService();
      // Invoke background task with user/token
      service.invoke('emitLocation', {
        'USER_ID': userRepository.user!['USER_ID'],
        'TOKEN': apiRepository.token,
      });
    } else {
      if (await service.isRunning()) {
        service.invoke('stopService');
      }
    }
  }
}
```

## Testing

Mock ILocationRepository and IDeliveryRepository in tests:

```dart
class MockLocationRepository extends Mock implements ILocationRepository {}

setUp(() {
  mockLocationRepo = MockLocationRepository();
  when(mockLocationRepo.captureLocation())
      .thenAnswer((_) async => LatLong(lat: 40.0, long: -73.0));
});
```

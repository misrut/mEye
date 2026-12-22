# Blocs and State

> **Note (mEye 4.0.0):** `DeliveryBloc`, `LocationBloc` and the delivery-specific parts described below were removed from mEye. Delivery logic (`IDeliveryRepository`, accept/mark-delivered actions, the no-location overlay) now lives in the private `misrut_commerce` package and is wired in through the extension API (`documentation/core/extension-api.md`). This page is kept as design history.

Both blocs are currently commented out; this documents their intended state shape and event flow.

## LocationState

```dart
class LocationState extends Equatable {
  final bool sharingLocation;         // true if background service active
  final LocationStatus status;        // enabled, disabled, permissionDenied, error
  final int orderCount;               // active delivery order count

  const LocationState({
    this.sharingLocation = false,
    this.status = LocationStatus.uninitialized,
    this.orderCount = 0,
  });

  LocationState copyWith({...});      // immutable updates
  List<Object?> get props => [...];   // Equatable support
}

enum LocationStatus {
  uninitialized,        // initial state
  enabled,              // service on + permission granted
  disabled,             // location service off
  permissionDenied,     // user denied permission
  error                 // uncaught exception
}
```

## DeliveryState

Identical shape to LocationState (same three fields). Default status is `loading` (vs. LocationState's `uninitialized`).

## LocationBloc Event Flow

| Event | Input | Output State | Side Effect |
|-------|-------|--------------|-------------|
| `appStarted()` | — | (permission check) | calls `checkPermission()` |
| `checkPermission()` | — | enables/disabled/permissionDenied/error | emits permission result |
| `onPermissionSuccess()` | — | serviceEnabled/serviceDisabled | calls `initLocation()` if order count > 0 |
| `initLocation()` | — | status + orderCount | fetches orders; calls `emitLocation()` |
| `emitLocation()` | — | sharingLocation = true/false | starts/stops FlutterBackgroundService |
| `acceptOrder()` | — | orderCount + 1 | calls `emitLocation()` |
| `markAsDelivered()` | — | orderCount - 1 | calls `emitLocation()` |

## DeliveryBloc Event Flow

Same as LocationBloc, with these differences:
- Triggered by `AppStatus.working` stream (not AuthStatus)
- Default status is `loading` (transient until permission check completes)
- `appStarted()` checks `MERCH_ID` (merchant-only feature check)

## ILocationRepository (Active)

Not a bloc; streams instead:

```dart
abstract class ILocationRepository {
  LocationStatus locationStatus;                    // current property
  LocationPermissionStatus locationPermissionStatus; // current property

  Stream<LocationStatus> get statusStream;          // broadcast on change
  Stream<LocationPermissionStatus> get statusPermissionStream;

  Future<LocationStatus> determineLocationStatus();  // full status check
  Future<LocationPermissionStatus> checkPermission();
  Future<LocationPermissionStatus> requestPermission();
  Future<LatLong?> getCurrentPosition();            // single capture
  Future<LatLong?> captureLocation();               // permission + capture
}
```

**Permission flow in captureLocation():**
1. `checkPermission()` — current level
2. If not (whileInUse or always) → `requestPermission()`
3. Re-check after request
4. If granted → `getCurrentPosition()`; else return null

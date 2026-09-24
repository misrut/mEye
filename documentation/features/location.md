# Location & Delivery

This feature manages real-time location tracking and delivery workflows via two parallel, independent bloc hierarchies: **LocationBloc** tracks GPS permissions and service status; **DeliveryBloc** manages order counts and background location emission. Both are currently commented out (architectural reference). Repositories provide the actual implementation: **ILocationRepository** wraps Geolocator for permissions and position capture; **IDeliveryRepository** coordinates order lifecycle and location sharing.

## Location Bloc — LocationBloc, LocationState

Manages GPS permission states and location service availability (currently inactive).

**Location:** `lib/src/features/location/location_bloc/`

- `LocationState` tracks `sharingLocation` (bool), `status` (LocationStatus enum), `orderCount` (int)
- Lifecycle: `appStarted()` → `checkPermission()` → `onPermissionSuccess()` → `initLocation()`
- Emits LocationStatus: uninitialized → enabled/disabled/permissionDenied/error
- `emitLocation()` starts FlutterBackgroundService if orderCount > 0 and service enabled
- **Gotcha:** merchant app requires LocationPermissionStatus.always; consumer app accepts whileInUse

## Delivery Bloc — DeliveryBloc, DeliveryState

Handles delivery workflow: order acceptance, tracking, and mark-as-delivered (currently inactive).

**Location:** `lib/src/features/location/delivery_bloc/`

- `DeliveryState` tracks `sharingLocation` (bool), `status` (LocationStatus enum), `orderCount` (int)
- `acceptOrder()` increments orderCount and triggers location emission
- `markAsDelivered()` decrements orderCount and controls background service
- Listens to AppStatus stream: when `working`, calls `appStarted()`
- Same permission check flow as LocationBloc; merchant-specific behavior on permission denied

## Models

Simple data holders for location coordinates and permission/status enums.

### LatLong

Immutable coordinate pair wrapper with equatable support.

**Location:** `lib/src/features/location/model/LatLong.dart`

- `lat`, `long` (nullable doubles)
- `toMap()` exports as `{"lat": ..., "long": ...}`
- `copyWith()` for updates; `LatLong.empty()` factory for null pair

### LocationPermissionStatus

Enum mapping Geolocator's LocationPermission states.

**Location:** `lib/src/features/location/model/LocationPermission.dart`

- Values: denied, deniedForever, whileInUse, always, unableToDetermine
- Used by ILocationRepository to track runtime permission level

### LocationStatus

Enum for location service availability and errors.

**Location:** `lib/src/features/location/model/LocationStatus.dart`

- Values: uninitialized, enabled, disabled, permissionDenied, error
- Emitted via ILocationRepository.statusStream

## Actions

JSON-driven actions dispatched via MiProcessor for location tasks.

### AcceptOrderAction

Increment delivery order count and trigger location emission.

**Location:** `lib/src/features/location/actions/AcceptOrderAction.dart`

**actionType key:** `"acceptOrder"`

- No params required
- Calls `cubit.context.read<IDeliveryRepository>().acceptOrder()`
- Side effect: increments order count and starts background location service if enabled

### CaptureLocationAction

Capture device's current GPS position (with permission checks).

**Location:** `lib/src/features/location/actions/CaptureLocationAction.dart`

**actionType key:** `"captureLocation"`

- `result` — state key to store captured location as map `{"lat": ..., "long": ...}`
- Calls `cubit.locationRepository?.captureLocation()` (requests permission if needed)
- Updates state with LatLong.toMap() or null on error

### CheckLocationStatusAction

Determine current location service status (enabled/disabled/denied/error).

**Location:** `lib/src/features/location/actions/CheckLocationStatusAction.dart`

**actionType key:** `"checkLocationStatus"`

- `result` — state key to store status as string (e.g., "enabled")
- Calls `cubit.locationRepository?.determineLocationStatus()` and stores enum.name
- Returns null state value if exception thrown

### MarkAsDeliveredAction

Decrement order count and stop location sharing when delivery complete.

**Location:** `lib/src/features/location/actions/MarkAsDeliveredAction.dart`

**actionType key:** `"markAsDelivered"`

- No params required
- Calls `cubit.context.read<IDeliveryRepository>().markAsDelivered()`
- Side effect: decrements order count; stops background service if count reaches 0

### PickLocationAction

Navigate to location picker page (returns lat/long via pop).

**Location:** `lib/src/features/location/actions/PickLocation.dart`

**actionType key:** `"pickLocation"`

- `result` — state key to store picked coordinates
- `initialLat`, `initialLong` — optional starting coordinates passed to picker
- Pushes "location-picker" route, stores popped result in `result` key
- **Gotcha:** requires route registered; result stored only if user confirms (not cancelled)

## Repositories

Abstract contracts for location and delivery workflows.

### ILocationRepository

GPS and permission abstraction wrapping Geolocator plugin.

**Location:** `lib/src/features/location/repositories/ILocationRepository.dart`

- Status and permission properties: `locationStatus`, `locationPermissionStatus`
- Streams: `statusStream` (LocationStatus), `statusPermissionStream` (LocationPermissionStatus)
- Permission flow: `checkPermission()` → `requestPermission()` → `requestPermissionAndUpdateStatus()`
- Position capture: `getCurrentPosition()` (with platform-specific timeout: 10s web, 20s mobile); `captureLocation()` (wraps permission + position)
- Settings access: `openAppSettings()`, `openLocationSettings()`
- **Gotcha:** web uses WebSettings; mobile uses LocationSettings; permission checks required before position capture

### IDeliveryRepository

Order lifecycle and background location emission coordinator.

**Location:** `lib/src/features/location/repositories/IDeliveryRepository.dart`

- Composes `ILocationRepository`, `APIRepository`, `IUserRepository`
- Property: `orderCount` (int, default 0)
- Lifecycle: `init()` fetches order count, calls `emitLocation()`
- Methods: `getOrderCount()` (abstract), `emitLocation()` (abstract), `acceptOrder()`, `markAsDelivered()`, `clear()`
- `acceptOrder()` increments orderCount and triggers emission; `markAsDelivered()` decrements if count > 0
- **Gotcha:** order count in-memory; concrete implementation must define getOrderCount() API call

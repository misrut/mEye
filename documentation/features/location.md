# Location & Delivery

This feature manages real-time location tracking. **ILocationRepository** wraps Geolocator for permissions and position capture. The delivery order lifecycle (**IDeliveryRepository**, AcceptOrderAction, MarkAsDeliveredAction) moved to misrut-commerce: see misrut-commerce `docs/delivery/delivery.md`.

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


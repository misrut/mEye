# Architecture: Repositories and Bloc Interaction

The location feature is built on two layers: **repositories** (active) and **blocs** (reference/inactive).

## ILocationRepository (Active)

Wraps Geolocator with permission and status management.

**Key methods:**
- `checkPermission()` — current permission level (denied, whileInUse, always, etc.)
- `requestPermission()` — prompt user for location access
- `requestPermissionAndUpdateStatus()` — request + determine final status in one call
- `isLocationEnabled()` — whether device has location services on
- `getCurrentPosition()` — capture current lat/long with platform-specific timeout (10s web, 20s mobile)
- `captureLocation()` — wrapped position capture with permission validation

**Streams:**
- `statusStream` → emits LocationStatus (enabled, disabled, permissionDenied, error)
- `statusPermissionStream` → emits LocationPermissionStatus (always, whileInUse, denied, etc.)

**Platform differences:**
- Web uses `WebSettings(timeLimit: Duration(seconds: 10))`
- Mobile uses `LocationSettings(timeLimit: Duration(seconds: 20))`

## IDeliveryRepository (Abstract)

Coordinates order lifecycle and location emission. Composes ILocationRepository, APIRepository, IUserRepository.

**Key methods:**
- `init()` — fetch orderCount from API, trigger location emission
- `getOrderCount()` — abstract; concrete impl calls API
- `emitLocation()` — abstract; concrete impl starts/stops FlutterBackgroundService
- `acceptOrder()` — increment orderCount, call emitLocation()
- `markAsDelivered()` — decrement orderCount (if > 0), call emitLocation()

**Contract:** orderCount is in-memory. Concrete implementation must:
1. Implement `getOrderCount()` — typically calls `/gl` endpoint with `action: getOrderDetailsByDeliveryStatus`
2. Implement `emitLocation()` — typically starts FlutterBackgroundService with USER_ID and TOKEN

## Bloc Interaction (Reference Design)

**LocationBloc** — Permissions/service monitoring (currently commented out)
- Listens to AuthStatus
- On authenticated → calls `appStarted()` → `checkPermission()` → `onPermissionSuccess()`
- Emits LocationStatus (not tied to orders)

**DeliveryBloc** — Order workflow (currently commented out)
- Listens to AppStatus.working
- On working → `appStarted()` (same permission flow as LocationBloc)
- Tracks orderCount; calls `acceptOrder()` / `markAsDelivered()`
- Emits location whenever order count changes

**Why separate?** Merchant may need permission without active delivery. Consumer may never need permission. DeliveryBloc adds order state on top of LocationBloc's permission model.

**Current state:** Both blocs are commented out. Apps should either:
1. Uncomment and use (requires completing abstract methods)
2. Implement custom bloc wrapping IDeliveryRepository
3. Call repository methods directly from widgets (not recommended for large apps)

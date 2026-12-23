# Dual Bloc Architecture

> **Note (mEye 4.0.0):** `DeliveryBloc`, `LocationBloc` and the delivery-specific parts described below were removed from mEye. Delivery logic (`IDeliveryRepository`, accept/mark-delivered actions, the no-location overlay) now lives in the private `misrut_commerce` package and is wired in through the extension API (`documentation/core/extension-api.md`). This page is kept as design history.

The location feature was designed with two separate bloc hierarchies, each handling distinct concerns.

## LocationBloc

**Purpose:** Track GPS permissions and location service availability.

**State:** `sharingLocation` (bool), `status` (enabled/disabled/permissionDenied/error), `orderCount` (int)

**Lifecycle:**
1. `appStarted()` — triggered on auth success
2. `checkPermission()` — verify current permission level
3. `onPermissionSuccess()` — permission granted; check service status
4. `initLocation()` — fetch active order count via API
5. `emitLocation()` — start/stop background service if needed

**Responsibility:** Permission validation and service status monitoring. Does not drive order workflow directly.

## DeliveryBloc

**Purpose:** Manage order lifecycle and background location emission.

**State:** Same shape as LocationBloc (`sharingLocation`, `status`, `orderCount`)

**Lifecycle:**
1. Listens to `AppStatus.working` stream
2. On working → `appStarted()` (same permission flow as LocationBloc)
3. Tracks `orderCount` in-memory
4. `acceptOrder()` → increment count, emit location
5. `markAsDelivered()` → decrement count, emit location

**Responsibility:** Order state and background service orchestration.

## Why two?

**Separation of concerns:** LocationBloc is permission-centric; DeliveryBloc is order-centric. Merchant app may need location permissions even with no active orders, while consumer app may never request them.

**Platform differences:** Merchant requires `always` permission; consumer accepts `whileInUse`. DeliveryBloc encodes this difference in permission checks.

**Note:** Both blocs are currently commented out (architectural reference). Active implementation uses repositories instead.

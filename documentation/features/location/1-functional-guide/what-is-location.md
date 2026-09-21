# What Is the Location Feature?

The location feature manages GPS permissions and real-time location sharing for delivery workflows.

## Core responsibilities

**1. GPS Permission Lifecycle**

Checks device location permissions and updates permission status. Distinguishes between:
- `always` — background location access (merchant app requirement)
- `whileInUse` — foreground-only access (consumer app acceptable)
- `denied` / `deniedForever` — permission not granted
- `unableToDetermine` — platform limitation or error

**2. Location Service Availability**

Determines whether the device has location services enabled (e.g., GPS on iOS/Android) and tracks this status. Can transition between enabled, disabled, or error states.

**3. Position Capture**

Captures the device's current GPS coordinates (latitude, longitude) when requested. Wraps Geolocator with permission validation and platform-specific timeouts.

**4. Delivery Workflow**

Manages order lifecycle:
- `acceptOrder()` — increment order count, start location sharing
- `markAsDelivered()` — decrement order count, stop sharing when zero
- Automatically starts/stops FlutterBackgroundService based on order count

## Scope

- **Does handle:** permissions, service status, GPS position capture, order state
- **Does NOT handle:** storage, analytics, push notifications (those are separate features)

## User-visible behavior

When a delivery driver accepts an order, location sharing starts (requires `always` permission on merchant app). When all orders are marked delivered, sharing stops. The app asks for permission once; users can revoke it in OS settings.

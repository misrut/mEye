# Glossary

**Always permission** — Android/iOS location permission granting background access. Merchant app requirement for continuous delivery tracking.

**WhileInUse permission** — Permission granting location access only when app is in foreground. Consumer app fallback; insufficient for merchant delivery workflow.

**Location service** — OS-level GPS/location capability (e.g., GPS toggle on Android). Platform must support it for position capture to work.

**Order count** — In-memory count of active delivery orders. When > 0, background location sharing is active. Decremented by `markAsDelivered()`.

**Background service** — FlutterBackgroundService instance that emits location updates periodically (interval/frequency configured by concrete implementation). Starts when orderCount > 0 AND service enabled; stops when orderCount reaches 0.

**Location sharing** — Ongoing emission of GPS coordinates to backend via background service. Coupled to active order count.

**LatLong** — Simple data model holding latitude and longitude (both nullable doubles). Exported as map `{"lat": ..., "long": ...}` for JSON storage.

**StatusStream** — Broadcast stream emitting LocationStatus changes. Subscribers updated whenever permission or service status changes.

**Geolocator** — Flutter plugin wrapping native iOS/Android location APIs. Used by ILocationRepository for all permission and position operations.

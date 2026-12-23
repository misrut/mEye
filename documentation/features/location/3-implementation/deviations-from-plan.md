# Deviations from Original Plan

> **Note (mEye 4.0.0):** `DeliveryBloc`, `LocationBloc` and the delivery-specific parts described below were removed from mEye. Delivery logic (`IDeliveryRepository`, accept/mark-delivered actions, the no-location overlay) now lives in the private `misrut_commerce` package and is wired in through the extension API (`documentation/core/extension-api.md`). This page is kept as design history.

## Why are both blocs commented out?

The blocs were designed but **never activated** during meye's development. Reason: high coupling to app-specific concerns (order API schema, user model shape, auth status types).

**Design decision:** Implement as abstract repositories instead, letting each app override `getOrderCount()` and `emitLocation()`.

Result: ILocationRepository is active; LocationBloc and DeliveryBloc are reference implementations showing intended flow.

## Real gotcha: Subtle state duplication

Both LocationBloc and DeliveryBloc have **identical state shape** (sharingLocation, status, orderCount). This duplication suggests they should have been combined or that one should have been a child state.

**Why the duplication exists:**

- **LocationBloc** tracks permissions + service (status/sharingLocation) independently of orders
- **DeliveryBloc** layers order state on top

Original design assumed apps would use both (location permission monitoring + delivery state management). Partial implementation led to copy-paste of state.

## Known limitation: orderCount is in-memory only

IDeliveryRepository stores orderCount as an instance variable. If the app crashes or service is killed, count is lost. Concrete implementations should:

1. Call `getOrderCount()` on init (fetches from API)
2. Keep API in sync when accepting/delivering (optional but recommended)
3. Re-sync on app resume if possible

Current implementations don't do this—order count diverges from backend truth after a few orders.

## Platform difference: permission levels

Merchant app strictly requires `LocationPermission.always`; consumer apps accept `LocationPermission.whileInUse`.

This is hardcoded in both blocs:
```dart
if (_isMerchantApp && permission == LocationPermission.whileInUse) {
  emit(state.copyWith(status: LocationStatus.permissionDenied));
}
```

If a future app needs a third permission level or different merchant behavior, both blocs must be updated (duplication risk).

## Why both blocs aren't one

The original design kept them separate because:
1. LocationBloc can be useful standalone (apps that need location permission for reasons other than delivery)
2. DeliveryBloc adds order-specific logic that not all apps need

In practice, most apps use DeliveryBloc (which calls the same permission flow internally), making LocationBloc redundant.

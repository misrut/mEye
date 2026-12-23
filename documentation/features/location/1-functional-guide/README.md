# Location Feature — Functional Guide

> **Note (mEye 4.0.0):** `DeliveryBloc`, `LocationBloc` and the delivery-specific parts described below were removed from mEye. Delivery logic (`IDeliveryRepository`, accept/mark-delivered actions, the no-location overlay) now lives in the private `misrut_commerce` package and is wired in through the extension API (`documentation/core/extension-api.md`). This page is kept as design history.

This section explains what the location feature does and how it fits into an app.

## Quick start

- **What is location?** → [what-is-location.md](what-is-location.md)
- **Core concepts** → [concepts.md](concepts.md)
- **Terms glossary** → [glossary.md](glossary.md)

## What you'll find here

**what-is-location.md** covers the two operational modes: live location tracking (GPS permissions, service status) and delivery workflow (accepting orders, sharing location, marking delivery complete).

**concepts.md** explains the mental model: why there are two blocs in the architecture—LocationBloc for permissions/service, DeliveryBloc for order state—and how they differ.

**glossary.md** defines key terms: location sharing, order count, background service, permission levels (always vs. whileInUse).

## For developers

For implementation details, see the [2-developer-guide](../2-developer-guide/).

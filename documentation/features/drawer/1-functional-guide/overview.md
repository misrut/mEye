# Drawer & Sidebar Overview

## What It Does

Drawer and sidebar render navigation menus from JSON config or custom Flutter widgets. Core feature: auto-highlights active route (detects via GoRouter location), auto-handles open/close, plugs custom tiles into factory for dynamic layouts. Width fixed at 310px (drawer) or 260px (sidebar).

## Why It's Isolated

Navigation UI is a presentation layer with no state logic—just JSON rendering + routing. DrawerRepository decouples widget registration from Cubit, letting host apps hot-swap drawer implementations or JSON configs at runtime. Permanent sidebar uses same Param/resolveParam pattern as all meye components.

## Real Usage

Host app calls `drawerRepository.init(drawerConfig: {...})` with JSON (or passes custom widget). Router injects drawer via `getDrawer(cubit, permanent: layout != compact)`. Tiles auto-resolve routeUrl; tapping navigates and closes drawer. bottomTile/bottomTile2 support either route navigation or inline action dispatch.

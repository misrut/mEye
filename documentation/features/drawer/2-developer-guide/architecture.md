# Drawer & Sidebar Architecture

## DrawerRepository

**Location:** `lib/src/features/drawer/DrawerRepository.dart`

- Holds optional `_drawerWidget` (custom Flutter widget) or `_drawerConfig` (JSON map)
- `getDrawer(cubit, permanent)` — returns widget; if only config, builds via factory + deep copies JSON (avoid mutation)
- `init(drawerWidget, drawerConfig)` — register widget or JSON
- `clear()` — unregister
- Static `usePermanentSidebar(layout)` — true for non-compact layouts

## MiDrawer Component

**Location:** `lib/src/features/drawer/MiDrawer.dart`, componentName: `"drawer"`

Width: 310px. Params:
- `imageUrl`, `title`, `subtitle` — header (image clipped to 52x52, text auto-colors via theme)
- `buttons` — header action widgets (resolved via factory)
- `tiles` — nav items (list of maps with `icon`, `label`, `routeUrl`); active tile highlights via matched location comparison
- `bottomTile`, `bottomTile2` — footer items; bottomTile2 accepts `action` map (custom action) or `routeUrl`
- `footer` — custom widget
- `highlightColor` — active tile background (default: secondaryContainer)
- `permanent` — hides close button if true; MiAuthWrapper never calls close on permanent

**Gotcha:** tile highlight is case-sensitive exact-match on `routeUrl` vs `GoRouterState.matchedLocation`; routeUrl must be full path including leading slash

## MiSidebar Component

**Location:** `lib/src/features/drawer/MiSidebar.dart`, componentName: `"sidebar"`

Width: 260px (narrower than drawer). Differs from MiDrawer:
- No close button; always visible
- No `subtitle` or `permanent` param (assumes always visible)
- No `bottomTile2` (only `bottomTile`)
- Always calls `drawer.close()` on tile tap for app-level close logic
- Otherwise: same tile params, highlight logic, footer support

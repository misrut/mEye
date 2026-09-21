# Sliver App Bar — Overview

## What it does

Displays a two-tier header that collapses as you scroll:
- **Expanded:** Full-height header with custom content, fades out smoothly.
- **Pinned:** Always-visible bar with title and action buttons, stays at top when collapsed.

## Layout zones

- **Top:** Expanded content area; fades and shrinks with scroll.
- **Pinned bar:** 60dp fixed height; stays visible; contains title, back button, trailing buttons.
- **Tabs (optional):** Row of labeled buttons that fade in/out with expand ratio.

## Example: Profile header

```json
{
  "component": "sliverAppBar",
  "title": "Profile",
  "backButtonRoute": "/home",
  "expandedComponent": {
    "component": "column",
    "children": [
      {
        "component": "image",
        "url": "https://example.com/avatar.png",
        "width": 120,
        "height": 120
      },
      {
        "component": "text",
        "text": "John Doe",
        "size": 28,
        "weight": 700
      }
    ]
  },
  "tabBarButtons": [
    {
      "label": "Posts",
      "icon": "article",
      "focus": false,
      "action": {"actionType": "selectTab", "tab": 0}
    },
    {
      "label": "Photos",
      "icon": "image",
      "focus": true,
      "action": {"actionType": "selectTab", "tab": 1}
    }
  ],
  "trailingButtons": [
    {
      "component": "iconButton",
      "icon": "more_vert",
      "action": {"actionType": "showMenu"}
    }
  ]
}
```

## Responsiveness

Sliver app bars work on all screen sizes. Expanded content is faded via `expandRatio` (0–1 as scroll progresses):
- `expandRatio = 1` → fully expanded, content visible.
- `expandRatio = 0` → fully collapsed, content hidden.

Opacity is calculated as `expandRatio³` for smooth cubic fade-out.

## Actions

- **`onTapAction`** — Fired when user taps the main title or expanded area (e.g., profile image).
- **Tab buttons** — Each tab button can have an `action` that fires on tap; typically used to switch content below the header.
- **Trailing buttons** — Action buttons (menu, share, etc.) in the top-right; actions fire on tap.

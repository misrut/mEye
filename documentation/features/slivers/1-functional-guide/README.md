# Sliver App Bar — Functional Guide

Collapsible scrollable app bar with expandable header, pinned title/tabs, and trailing action buttons. Integrates with `sliver_app_bar_builder` package for smooth expand/collapse animations.

## Quick start

Wrap a scrollable body with a sliver app bar:

```json
{
  "component": "sliverAppBar",
  "title": "My Page",
  "backButtonRoute": "/previous",
  "onTapAction": "profileTapped",
  "trailingButtons": [
    {
      "component": "iconButton",
      "icon": "menu",
      "action": {"actionType": "showPopup"}
    }
  ],
  "expandedComponent": {
    "component": "column",
    "children": [...]
  },
  "pinnedComponent": {
    "component": "text",
    "text": "Always visible"
  }
}
```

**Key concept:** Sliver app bars collapse when you scroll; expanded content fades out while pinned content stays visible.

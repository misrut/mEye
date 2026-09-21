# Drawer Feature

Load when: editing the nav drawer/sidebar (lib/src/features/drawer/).

Navigation drawer and sidebar components for primary navigation with pluggable content (tiles, buttons, footer). `DrawerRepository` manages widget and config registration, deciding permanent vs. modal mode.

## Conventions

**MiDrawer vs MiSidebar:**
- MiDrawer: modal/permanent drawer (310px wide), supports close button on non-permanent variant
- MiSidebar: persistent desktop sidebar (260px wide), always visible, always calls drawer.close() on tile tap

**DrawerRepository pattern:** one-time init with custom widget or JSON config, retrieved via getDrawer(cubit, permanent) which makes a deep copy to avoid config mutation.

## Reference docs

documentation/features/misc-ui.md — full specs for both drawer types, tile routing, and header structure.

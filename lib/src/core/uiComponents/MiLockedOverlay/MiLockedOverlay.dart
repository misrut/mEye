import 'package:flutter/material.dart';

/// "Lock, don't hide" rendering shared by the cards (MiSmallCard, MiLargeCard,
/// MiGroupCard), MiButton and the drawer/sidebar tiles (MiDrawer, MiSidebar).
///
/// Not a JSON component: components call these helpers only when their
/// `locked` param resolves to true. The lock tap is routed by the caller
/// (`lockedAction`), so this file has no cubit dependency.
class MiLockedOverlay {
  MiLockedOverlay._();

  static const IconData icon = Icons.lock_outline;
  static const double iconSize = 18;
  static const double fadedOpacity = 0.5;

  /// Fades [child], blocks all of its taps/inputs, puts a lock icon at the
  /// top-right corner and routes every tap on the card to [onLockedTap]
  /// (a null callback means the tap does nothing).
  static Widget card({
    required Widget child,
    required VoidCallback? onLockedTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onLockedTap,
      child: Stack(
        children: [
          Opacity(
            opacity: fadedOpacity,
            child: IgnorePointer(child: child),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(icon, size: iconSize, color: iconColor),
            ),
          ),
        ],
      ),
    );
  }

  /// Lock icon for drawer/sidebar rows (placed at the row's right end).
  static Widget rowIcon({Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Icon(icon, size: iconSize, color: color),
    );
  }

  /// Fades the icon/label of a locked drawer row. Returns [child] unchanged
  /// when not locked so the unlocked widget tree stays identical.
  static Widget fadeIfLocked({required bool locked, required Widget child}) {
    return locked ? Opacity(opacity: fadedOpacity, child: child) : child;
  }
}

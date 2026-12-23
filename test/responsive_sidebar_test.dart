import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meye/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';

void main() {
  group('ResponsiveBuilder.hasRoomForPermanentSidebar', () {
    test('a phone in portrait uses the modal drawer', () {
      expect(
        ResponsiveBuilder.hasRoomForPermanentSidebar(const Size(430, 932)),
        isFalse,
      );
    });

    // The regression this guards: a landscape phone is wide enough to read as
    // LayoutType.expanded, which used to pin the nav open with no way to close
    // it (and hid the menu button, stranding pages that kept a modal drawer).
    test('a phone in landscape still uses the modal drawer', () {
      expect(
        ResponsiveBuilder.getLayoutType(932),
        isNot(LayoutType.compact),
        reason: 'width alone reads as a tablet, which is why height matters',
      );
      expect(
        ResponsiveBuilder.hasRoomForPermanentSidebar(const Size(932, 430)),
        isFalse,
      );
    });

    test('a tablet in landscape gets the permanent sidebar', () {
      expect(
        ResponsiveBuilder.hasRoomForPermanentSidebar(const Size(1133, 744)),
        isTrue,
      );
    });

    test('a tablet in portrait gets the permanent sidebar', () {
      expect(
        ResponsiveBuilder.hasRoomForPermanentSidebar(const Size(834, 1112)),
        isTrue,
      );
    });

    test('a tall but narrow window stays on the modal drawer', () {
      expect(
        ResponsiveBuilder.hasRoomForPermanentSidebar(const Size(480, 1200)),
        isFalse,
      );
    });
  });
}

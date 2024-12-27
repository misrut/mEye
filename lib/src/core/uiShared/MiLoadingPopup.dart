import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiShared/MiLoadingPage.dart';

class MiLoadingPopup extends MiStatelessWidgetDeprecated {
  const MiLoadingPopup({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {},
          child: Container(
            height: constraints.maxHeight,
            width: constraints.maxWidth,
            color: Colors.black.withOpacity(0.35),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: resolveColor("bgColor"),
                ),
                padding: const EdgeInsets.all(16),
                child: const MiLoadingSmallNew(size: 60),
              ),
            ),
          ),
        );
      },
    );
  }
}

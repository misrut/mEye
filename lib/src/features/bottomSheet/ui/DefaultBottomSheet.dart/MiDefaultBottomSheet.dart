import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/features/bottomSheet/ui/IMiBottomSheet/IMiBottomSheet.dart';

class MiDefaultBottomSheet extends IMiBottomSheet {
  final MiFactory? miFactory;
  const MiDefaultBottomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.childComponent,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.miFactory,
  });

  MiDefaultBottomSheet.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    Map<String, dynamic>? childComponent,
    MiFactory? miFactory,
  })  : miFactory = cubit?.miFactory,
        super(
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          childComponent: Param(childComponent),
        );

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(27),
        ),
      ),
      height: resolveParam(height) ?? 300,
      width: resolveParam(width) ?? double.infinity,
      child: miFactory?.build(childComponent?.value, cubit!, widgetArgs),
    );
  }
}

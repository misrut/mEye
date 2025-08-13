import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ShowBottomSheet extends MiAction {
  static const String actionType = 'showBottomSheet';

  const ShowBottomSheet();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    if (action['bottomSheet'] != null) {
      Map bottomSheet = action['bottomSheet'];
      // showMaterialModalBottomSheet(
      //   enableDrag: true,
      //   backgroundColor: Colors.white,
      //   context: cubit.context,
      //   shape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      //   ),
      //   builder: (context) {
      //     return SingleChildScrollView(
      //       controller: ModalScrollController.of(context),
      //       child: cubit.miFactory.build(bottomSheet, cubit, widgetArgs) ??
      //           Container(),
      //     );
      //   },
      // );
      WoltModalSheet.show(
        context: cubit.context,
        modalTypeBuilder: (context) {
          return ResponsiveBuilder.getLayoutType(
                      MediaQuery.sizeOf(context).width) ==
                  LayoutType.compact
              ? WoltModalType.bottomSheet()
              : WoltModalType.sideSheet();
        },
        pageListBuilder: (context) {
          return [
            WoltModalSheetPage(
              enableDrag: true,
              surfaceTintColor: Colors.white,
              backgroundColor: Colors.white,
              hasTopBarLayer: false,
              child: SingleChildScrollView(
                controller: ModalScrollController.of(context),
                child: cubit.miFactory.build(bottomSheet, cubit, widgetArgs) ??
                    Container(),
              ),
            ),
          ];
        },
      );
    }
    return data;
  }
}

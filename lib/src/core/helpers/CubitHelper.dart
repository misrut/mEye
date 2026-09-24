import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:meye/src/features/cart/cubit/CartCubit.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';
import 'package:meye/src/features/ordering/cubit/OrderingCubit.dart';
import 'package:meye/src/features/purchase_ordering/cubit/PurchaseOrderingCubit.dart';

class CubitHelper {
  CubitHelper();

  static MiCubit get({
    required Map uiConfig,
    required BuildContext context,
  }) {
    Map<String, MiCubit> componentCubitMap = {
      "defaultPageLayout": GLCubit(context: context),
      "mapPageLayout": MapCubit(context: context),
      "chatPageLayout": ChatCubit(context: context),
      "orderingPageLayout": OrderingCubit(context: context),
      "purchaseOrderingPageLayout": PurchaseOrderingCubit(context: context),
    };
    Map<String, MiCubit> pageCubitMap = {
      "default": GLCubit(context: context),
      "map": MapCubit(context: context),
      "chat": ChatCubit(context: context),
      "cart": CartCubit(context: context),
      "ordering": OrderingCubit(context: context),
      "purchaseOrdering": PurchaseOrderingCubit(context: context),
    };
    if (uiConfig['feature'] != null) {
      String feature = uiConfig['feature'] ?? "default";
      return pageCubitMap[feature] ?? GLCubit(context: context);
    }
    if (uiConfig['pageLayout'] != null) {
      String pageLayout = uiConfig['component'] ?? "default";
      return pageCubitMap[pageLayout] ?? GLCubit(context: context);
    }
    String component = uiConfig['component'] ?? "defaultPageLayout";
    return componentCubitMap[component] ?? GLCubit(context: context);
  }

  // MiCubit getCubit(String pageLayout) =>
  //     pageLayoutCubitMap[pageLayout] as MiCubit;
}

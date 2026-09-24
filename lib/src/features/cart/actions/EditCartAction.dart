import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/features/cart/actions/SetProductCartMapAction.dart';

class EditCartAction extends MiAction {
  static const String actionType = 'cartAction_editCart';

  const EditCartAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    data = await cubit.resolveAction(
      action: {"actionType": SetProductCartMapAction.actionType},
      data: data,
      widgetArgs: widgetArgs,
    );

    String? cartItemsBaseDataKey = getValue(
      key: "\${cart.cartItemsBaseDataKey}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    List cartItems = getValue(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          cubit: cubit,
          data: data,
          widgetArgs: {},
        ) ??
        [];
    if (cartItems.isEmpty && cartItemsBaseDataKey != null) {
      List reviewProducts = getValue(
            key: "\${cart.summary.PRODUCTS}",
            cubit: cubit,
            data: data,
            widgetArgs: {},
          ) ??
          [];
      if (reviewProducts.isNotEmpty) {
        updateValue(
          key: "\${cart.baseData.$cartItemsBaseDataKey}",
          value: reviewProducts,
          data: data,
          widgetArgs: {},
        );
        data = await cubit.resolveAction(
          action: {"actionType": SetProductCartMapAction.actionType},
          data: data,
          widgetArgs: widgetArgs,
        );
      }
    }

    updateValue(
      key: "\${cart.editable}",
      value: true,
      data: data,
      widgetArgs: {},
    );
    return data;
  }
}

import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/features/cart/actions/SetCartItemsAction.dart';

class CreateCartAction extends MiAction {
  static const String actionType = 'cartAction_create';

  const CreateCartAction();

  @override
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    dynamic createAction = getValue(
      key: "\${cart.create}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    String? captureUniqueIdentifier = getValue(
      key: "\${cart.captureUniqueIdentifier}",
      cubit: cubit,
      data: data,
      widgetArgs: {},
    );
    if (captureUniqueIdentifier != null) {
      dynamic captureUniqueIdentifierValue = getValue(
        key: "\${cart.baseData.$captureUniqueIdentifier}",
        cubit: cubit,
        data: data,
        widgetArgs: {},
      );
      if (captureUniqueIdentifierValue == null) {
        Map? captureUniqueIdentifierPopup = getValue(
          key: "\${cart.captureUniqueIdentifierPopup}",
          cubit: cubit,
          data: data,
          widgetArgs: {},
        );
        if (captureUniqueIdentifierPopup != null) {
          Map popup = Map.from(captureUniqueIdentifierPopup);
          dynamic onCaptureUniqueIdentifierAction = getValue(
            key: "\${cart.onCaptureUniqueIdentifierAction}",
            cubit: cubit,
            data: data,
            widgetArgs: {},
          );
          popup['saveButtonAction'] = [
            "cartAction_create",
            onCaptureUniqueIdentifierAction
          ];
          popup['cancelButtonAction'] = [
            {
              "actionType": "updateData",
              "key": "\${cart.productCartMap}",
              "value": null
            },
            {
              "actionType": SetCartItemsAction.actionType,
            },
          ];
          data = await cubit.resolveAction(
            action: {
              'actionType': 'showPopup',
              'popup': popup,
            },
            data: data,
            widgetArgs: {},
          );
          return data;
        }
      }
    }
    data = await cubit.resolveAction(
      action: createAction,
      data: data,
      widgetArgs: {},
    );
    updateValue(
        key: "\${cart.created}", value: true, data: data, widgetArgs: {});
    return data;
  }
}

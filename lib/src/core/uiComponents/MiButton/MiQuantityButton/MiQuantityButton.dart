import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiQuantityButton extends MiStatelessWidgetDeprecated {
  final ParamDeprecated<String, String>? quantityKey;
  final ParamDeprecated<String, String>? onIncrement;
  final ParamDeprecated<String, String>? onDecrement;

  const MiQuantityButton({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.quantityKey,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget buildWidget(BuildContext context) {
    int quantity = cubit?.getData(
            key: quantityKey?.value, widgetArgs: widgetArgs) as int? ??
        0;
    return Container(
      height: 32,
      width: 80,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        borderRadius: BorderRadius.circular(8),
      ),
      child: quantity <= 0
          ? InkWell(
              onTap: () {
                Map incrementAction = {
                  "actionType": "updateData",
                  "key": quantityKey?.value,
                  "value": quantity + 1,
                };
                cubit?.invokeAction(action: [
                  incrementAction,
                  resolveParam(onIncrement),
                ], widgetArgs: widgetArgs);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Icon(
                    Icons.add,
                    size: 22,
                    color: resolveColor('green'),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: resolveColor('t1'),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Spacer(),
                ],
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                quantity <= 0
                    ? const SizedBox.shrink()
                    : InkWell(
                        onTap: () {
                          Map decrementAction = {
                            "actionType": "updateData",
                            "key": quantityKey?.value,
                            "value": quantity - 1,
                          };
                          cubit?.invokeAction(action: [
                            decrementAction,
                            resolveParam(onDecrement),
                          ], widgetArgs: widgetArgs);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.remove,
                            size: 22,
                            color: resolveColor('red'),
                          ),
                        ),
                      ),
                Container(
                  // height: 30,
                  // color: Colors.red,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '${quantity > 0 ? quantity : ''}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: resolveColor('t1'),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Map incrementAction = {
                      "actionType": "updateData",
                      "key": quantityKey?.value,
                      "value": quantity + 1,
                    };
                    cubit?.invokeAction(action: [
                      incrementAction,
                      resolveParam(onIncrement),
                    ], widgetArgs: widgetArgs);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.add,
                      size: 22,
                      color: resolveColor('green'),
                    ),
                  ),
                )
              ],
            ),
    );
  }
}

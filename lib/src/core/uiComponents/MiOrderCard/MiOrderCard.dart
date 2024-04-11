import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:intl/intl.dart';
import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class MiOrderCard extends MiStatefulWidget {
  final Param<Map, Map>? orderData;
  final Param<bool, bool>? isDeliveryCard;

  const MiOrderCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.orderData,
    required this.isDeliveryCard,
  });

  @override
  String get componentName => 'orderCard';

  @override
  String get uniqueKey =>
      resolveParam(orderData)?['CUST_ORDER_ID']?.hashCode.toString() ?? '';

  final StateVariable<bool> showOrderDetails =
      const StateVariable('showOrderDetails', false);
  final StateVariable<bool> showOrderSummary =
      const StateVariable('showOrderSummary', false);
  final StateVariable<PageState> status =
      const StateVariable('status', PageState.loading);

  @override
  List<StateVariable> get getStateVariables =>
      [showOrderDetails, showOrderSummary, status];

  @override
  Future<void> initState() async {
    update(status, PageState.success);
  }

  @override
  Widget buildStatefulWidget(BuildContext context) {
    Map<String, dynamic> resolvedOrderData =
        resolveParam(orderData)?.cast<String, dynamic>() ?? {};
    List<Widget> buttons = [];
    if (resolveParam(isDeliveryCard) == true) {
      Map<String, dynamic> body = {
        "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
        "USER_ID": resolvedOrderData["CUST_USER_ID"],
        "MERCH_ID": resolvedOrderData["MERCH_ID"],
        "DELIVERY_BOY_ID": resolvedOrderData["DELIVERY_BOY_ID"],
        "DELIVERY_BOY_LAT": resolvedOrderData["DELIVERY_BOY_LAT"],
        "DELIVERY_BOY_LONG": resolvedOrderData["DELIVERY_BOY_LONG"],
        "DELIVERY_STATUS": resolvedOrderData["DELIVERY_STATUS"],
        "CUST_ORDER_STATUS": resolvedOrderData["CUST_ORDER_STATUS"],
        "CUST_ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
      };
      switch (resolvedOrderData['DELIVERY_STATUS']) {
        case Constants.deliveryStatusAssigned:
          buttons = [
            LayoutBuilder(builder: (context, constraints) {
              return Row(
                children: [
                  _buildSmallButton(
                    boxColor: CustomTheme.red,
                    icon: Icons.close,
                    text: "Reject",
                    constraints: constraints,
                    onTap: () {
                      body["DELIVERY_STATUS"] =
                          Constants.deliveryStatusCancelled;
                      body["CUST_ORDER_STATUS"] =
                          Constants.orderStatusInProgress;
                      hitDeliveryCardApi(data: body);
                    },
                  ),
                  const Spacer(),
                  _buildSmallButton(
                    boxColor: CustomTheme.green,
                    icon: Icons.check,
                    text: "Accept",
                    constraints: constraints,
                    onTap: () {
                      body["DELIVERY_STATUS"] =
                          Constants.deliveryStatusInProgress;
                      body["CUST_ORDER_STATUS"] =
                          Constants.orderStatusOutForDelivery;
                      hitDeliveryCardApi(data: body);
                    },
                  ),
                ],
              );
            }),
          ];
          break;
        case Constants.deliveryStatusInProgress:
          {
            buttons = [
              LayoutBuilder(builder: (context, constraints) {
                return Container(
                  child: _buildBigButton(
                    icon: Icons.map,
                    label: "Show Directions",
                    onTap: () async {
                      cubit?.invokeAction(
                        action: [
                          {
                            "actionType": "navigate",
                            "navigationType": "push",
                            "pageUrl": "/order-details",
                            "refresh": true,
                            "pageArgs": {
                              "ORDER_ID": body["CUST_ORDER_ID"].toString()
                            }
                          }
                        ],
                        widgetArgs: widgetArgs,
                      );
                    },
                    boxColor: CustomTheme.accent,
                    constraints: constraints,
                  ),
                );
              })
            ];
            break;
          }
        default:
          {
            break;
          }
      }
    } else {
      Map<String, dynamic> updatedData = {
        "CUST_ORDER_STATUS": resolvedOrderData['CUST_ORDER_STATUS'],
        "ORDER_PAYMENT_STATUS": resolvedOrderData['ORDER_PAYMENT_STATUS'],
        "CUST_ORDER_ID": resolvedOrderData['CUST_ORDER_ID'],
        "MERCH_ID": resolvedOrderData[Constants.merchId],
      };
      switch (resolvedOrderData['CUST_ORDER_STATUS']) {
        case Constants.orderStatusPending:
          buttons = [
            LayoutBuilder(builder: (context, constraints) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSmallButton(
                    boxColor: CustomTheme.red,
                    icon: Icons.close,
                    text: "Reject",
                    constraints: constraints,
                    onTap: () {
                      updatedData["CUST_ORDER_STATUS"] =
                          Constants.orderStatusRejected;
                      hitOrderCardApi(data: updatedData);
                    },
                  ),
                  SizedBox(width: constraints.maxWidth * 0.05),
                  _buildSmallButton(
                    boxColor: CustomTheme.green,
                    icon: Icons.check,
                    text: "Accept",
                    constraints: constraints,
                    onTap: () {
                      updatedData["CUST_ORDER_STATUS"] =
                          Constants.orderStatusInProgress;
                      hitOrderCardApi(data: updatedData);
                    },
                  ),
                ],
              );
            })
          ];
          break;
        case Constants.orderStatusInProgress:
          {
            buttons = [
              ((resolvedOrderData['ORDER_PAYMENT_STATUS']) == "Not Requested")
                  ? LayoutBuilder(builder: (context, constraints) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSmallButton(
                            icon: Icons.check,
                            constraints: constraints,
                            text: "Deliver Now",
                            onTap: () async {
                              cubit?.invokeAction(
                                action: [
                                  {
                                    "actionType": "navigate",
                                    "navigationType": "push",
                                    "pageUrl": "/assign-team",
                                    "refresh": true,
                                    "pageArgs": {
                                      "ORDER_DATA": resolvedOrderData
                                    }
                                  }
                                ],
                                widgetArgs: widgetArgs,
                              );
                            },
                            boxColor: CustomTheme.accent,
                          ),
                          SizedBox(width: constraints.maxWidth * 0.05),
                          _buildSmallButton(
                            icon: Icons.currency_rupee_sharp,
                            text: "Payment",
                            onTap: () {
                              cubit?.invokeAction(
                                widgetArgs: widgetArgs,
                                action: [
                                  {
                                    "actionType": "navigate",
                                    "navigationType": "push",
                                    "pageUrl": "/request-payment",
                                    "refresh": true,
                                    "pageArgs": {
                                      "ORDER_DATA": resolvedOrderData
                                    },
                                  }
                                ],
                              );
                            },
                            boxColor: CustomTheme.accent,
                            constraints: constraints,
                          ),
                        ],
                      );
                    })
                  : LayoutBuilder(builder: (context, constraints) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildBigButton(
                            icon: Icons.check,
                            label: "Deliver Now",
                            onTap: () async {
                              cubit?.invokeAction(
                                action: [
                                  {
                                    "actionType": "navigate",
                                    "navigationType": "push",
                                    "pageUrl": "/assign-team",
                                    "refresh": true,
                                    "pageArgs": {
                                      "ORDER_DATA": resolvedOrderData
                                    }
                                  }
                                ],
                                widgetArgs: widgetArgs,
                              );
                            },
                            boxColor: CustomTheme.accent,
                            constraints: constraints,
                          ),
                          ((resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                      "Requested" ||
                                  (resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                      "Paid")
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: GestureDetector(
                                    onTap: () {
                                      updatedData["ORDER_PAYMENT_STATUS"] = "4";
                                      hitUpdatePaymentStatusApi(
                                          data: updatedData);
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          size: 14,
                                          color: CustomTheme.accent,
                                        ),
                                        const SizedBox(width: 6),
                                        MiText.internal(
                                          cubit: cubit,
                                          widgetArgs: widgetArgs,
                                          text: "Mark Payment as Received",
                                          size: 14,
                                          weight: 600,
                                          color: "green",
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ],
                      );
                    }),
            ];
            break;
          }
        case Constants.orderStatusAwaitingDelivery:
          {
            buttons = [
              LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildBigButton(
                        icon: Icons.access_time_rounded,
                        label: Constants.orderStatusAwaitingDelivery,
                        onTap: () {}, // no ontap
                        boxColor: CustomTheme.t3, constraints: constraints,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      _buildBigButton(
                        icon: Icons.edit,
                        label: "Edit Delivery Person",
                        constraints: constraints,
                        onTap: () async {
                          cubit?.invokeAction(
                            action: [
                              {
                                "actionType": "navigate",
                                "navigationType": "push",
                                "pageUrl": "/assign-team",
                                "refresh": true,
                                "pageArgs": {"ORDER_DATA": resolvedOrderData}
                              }
                            ],
                            widgetArgs: widgetArgs,
                          );
                        },
                        boxColor: CustomTheme.accent,
                      ),
                      const SizedBox(height: 16),
                      _buildBigButton(
                        icon: Icons.check,
                        label: "Mark as Delivered",
                        boxColor: CustomTheme.accent,
                        constraints: constraints,
                        onTap: () async {
                          Map<String, dynamic>? body = {
                            "USER_ID": resolvedOrderData["CUST_USER_ID"],
                            "MERCH_ID": resolvedOrderData["MERCH_ID"],
                            "DELIVERY_BOY_ID":
                                resolvedOrderData["DELIVERY_BOY_ID"],
                            "DELIVERY_BOY_LAT":
                                resolvedOrderData["DELIVERY_BOY_LAT"],
                            "DELIVERY_BOY_LONG":
                                resolvedOrderData["DELIVERY_BOY_LONG"],
                            "DELIVERY_STATUS":
                                resolvedOrderData["DELIVERY_STATUS"],
                            "CUST_ORDER_STATUS":
                                resolvedOrderData["CUST_ORDER_STATUS"],
                            "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
                          };
                          body["DELIVERY_STATUS"] =
                              Constants.deliveryStatusDelivered;
                          body["CUST_ORDER_STATUS"] =
                              Constants.orderStatusDelivered;
                          hitOrderCardApi(data: body);
                          // context.read<ManageOrdersCubit>().update(body);
                        },
                      ),
                      ((resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                              "Not Requested")
                          ? Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: _buildBigButton(
                                constraints: constraints,
                                icon: Icons.currency_rupee_sharp,
                                label: "Payment",
                                onTap: () async {
                                  cubit?.invokeAction(
                                    widgetArgs: widgetArgs,
                                    action: [
                                      {
                                        "actionType": "navigate",
                                        "navigationType": "push",
                                        "pageUrl": "/request-payment",
                                        "refresh": true,
                                        "pageArgs": {
                                          "ORDER_DATA": resolvedOrderData
                                        },
                                      }
                                    ],
                                  );
                                },
                                boxColor: CustomTheme.accent,
                              ),
                            )
                          : const SizedBox.shrink(),
                      ((resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                  "Requested" ||
                              (resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                  "Paid")
                          ? Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: GestureDetector(
                                onTap: () {
                                  updatedData["ORDER_PAYMENT_STATUS"] = "4";
                                  hitUpdatePaymentStatusApi(data: updatedData);
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.check,
                                      size: 14,
                                      color: CustomTheme.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    MiText.internal(
                                      cubit: cubit,
                                      widgetArgs: widgetArgs,
                                      text: "Mark Payment as Received",
                                      size: 14,
                                      weight: 600,
                                      color: "green",
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ],
                  );
                },
              )
            ];
            break;
          }
        case Constants.orderStatusOutForDelivery:
          {
            buttons = [
              LayoutBuilder(builder: (context, constraints) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildBigButton(
                      icon: Icons.gps_fixed_rounded,
                      label: "Track Order",
                      constraints: constraints,
                      onTap: () async {
                        cubit?.invokeAction(
                          action: [
                            {
                              "actionType": "navigate",
                              "navigationType": "push",
                              "pageUrl": "/order-details",
                              "refresh": true,
                              "pageArgs": {
                                "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"]
                                    .toString()
                              }
                            }
                          ],
                          widgetArgs: widgetArgs,
                        );
                      }, //opens map
                      boxColor: CustomTheme.accent,
                    ),
                    const SizedBox(height: 16),
                    _buildBigButton(
                      icon: Icons.check,
                      label: "Mark as Delivered",
                      boxColor: CustomTheme.accent,
                      constraints: constraints,
                      onTap: () async {
                        Map<String, dynamic>? body = {
                          "USER_ID": resolvedOrderData["CUST_USER_ID"],
                          "MERCH_ID": resolvedOrderData["MERCH_ID"],
                          "DELIVERY_BOY_ID":
                              resolvedOrderData["DELIVERY_BOY_ID"],
                          "DELIVERY_BOY_LAT":
                              resolvedOrderData["DELIVERY_BOY_LAT"],
                          "DELIVERY_BOY_LONG":
                              resolvedOrderData["DELIVERY_BOY_LONG"],
                          "DELIVERY_STATUS":
                              resolvedOrderData["DELIVERY_STATUS"],
                          "CUST_ORDER_STATUS":
                              resolvedOrderData["CUST_ORDER_STATUS"],
                          "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
                        };
                        body["DELIVERY_STATUS"] =
                            Constants.deliveryStatusDelivered;
                        body["CUST_ORDER_STATUS"] =
                            Constants.orderStatusDelivered;
                        hitOrderCardApi(data: body);
                        // context.read<ManageOrdersCubit>().update(body);
                      },
                    ),
                    ((resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                            "Not Requested")
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _buildBigButton(
                              constraints: constraints,
                              icon: Icons.currency_rupee_sharp,
                              label: "Payment",
                              onTap: () async {
                                cubit?.invokeAction(
                                  widgetArgs: widgetArgs,
                                  action: [
                                    {
                                      "actionType": "navigate",
                                      "navigationType": "push",
                                      "pageUrl": "/request-payment",
                                      "refresh": true,
                                      "pageArgs": {
                                        "ORDER_DATA": resolvedOrderData
                                      },
                                    }
                                  ],
                                );
                              },
                              boxColor: CustomTheme.accent,
                            ),
                          )
                        : const SizedBox.shrink(),
                    ((resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                "Requested" ||
                            (resolvedOrderData['ORDER_PAYMENT_STATUS']) ==
                                "Paid")
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: GestureDetector(
                              onTap: () {
                                updatedData["ORDER_PAYMENT_STATUS"] = "4";
                                hitUpdatePaymentStatusApi(data: updatedData);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check,
                                    size: 14,
                                    color: CustomTheme.accent,
                                  ),
                                  const SizedBox(width: 6),
                                  MiText.internal(
                                    cubit: cubit,
                                    widgetArgs: widgetArgs,
                                    text: "Mark Payment as Received",
                                    size: 14,
                                    weight: 600,
                                    color: "green",
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ],
                );
              }),
            ];
            break;
          }
        case Constants.orderStatusRejected:
          buttons = [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "Order Recieved at",
                  size: 14,
                  weight: 500,
                ),
                const SizedBox(height: 8),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
                      resolvedOrderData['CUST_ORDER_CREATED_DATE'])),
                  weight: 500,
                ),
                const SizedBox(height: 12),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "Order Rejected at",
                  size: 14,
                  weight: 500,
                ),
                const SizedBox(height: 8),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
                      resolvedOrderData['CUST_ORDER_MODIFIED_DATE'])),
                  weight: 500,
                ),
              ],
            )
          ];
          break;
        case Constants.orderStatusDelivered:
          buttons = [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "Order Recieved at",
                  size: 14,
                  weight: 500,
                ),
                const SizedBox(height: 8),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
                      resolvedOrderData['CUST_ORDER_CREATED_DATE'])),
                  weight: 500,
                ),
                const SizedBox(height: 12),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "Order Delivered at",
                  size: 14,
                  weight: 500,
                ),
                const SizedBox(height: 8),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
                      resolvedOrderData['CUST_ORDER_MODIFIED_DATE'])),
                  weight: 500,
                ),
              ],
            )
          ];
          break;
        default:
          {
            break;
          }
      }
    }
    if (get(status) != PageState.success) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () {
            bool? resolvedShowOrderSummary = get(showOrderSummary) ?? false;
            update(showOrderSummary, !resolvedShowOrderSummary);
            resolvedShowOrderSummary = get(showOrderSummary);
          },
          child: Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 16),
            width: constraints.maxWidth,
            decoration: BoxDecoration(
              color: CustomTheme.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: CustomTheme.cardShadow,
                  blurRadius: 14,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: "Order ID: ${resolvedOrderData['CUST_ORDER_ID']}",
                  weight: 700,
                  size: 16,
                ),
                const SizedBox(height: 8),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text:
                      "Payment Status: ${resolvedOrderData["ORDER_PAYMENT_STATUS"]}",
                  weight: 600,
                  size: 14,
                ),
                (resolveParam(isDeliveryCard) == false &&
                        resolvedOrderData["DELIVERY_BOY_FIRST_NAME"] != null)
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text:
                              "Delivered By: ${resolvedOrderData["DELIVERY_BOY_FIRST_NAME"]} ${resolvedOrderData["DELIVERY_BOY_LAST_NAME"]}",
                          weight: 600,
                          size: 14,
                        ),
                      )
                    : const SizedBox.shrink(),
                (resolvedOrderData["CUST_ORDER_TYPE"] == "InStore")
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text:
                              "Order Type: ${resolvedOrderData["CUST_ORDER_TYPE"]}",
                          weight: 600,
                          size: 14,
                        ),
                      )
                    : const SizedBox.shrink(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: constraints.maxWidth * 0.7,
                      child: MiText.internal(
                        cubit: cubit,
                        widgetArgs: widgetArgs,
                        weight: 400,
                        text:
                            "${resolvedOrderData['USER_FIRST_NAME']} ${resolvedOrderData['USER_LAST_NAME']}",
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Uri phoneno = Uri.parse(
                            'tel:${resolvedOrderData["CUST_ORDER_PHONE"]}');
                        launchUrl(phoneno);
                      },
                      child: Icon(
                        Icons.phone,
                        size: 24,
                        color: CustomTheme.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: constraints.maxWidth * 0.75,
                      child: MiText.internal(
                        cubit: cubit,
                        maxLines: 5,
                        widgetArgs: widgetArgs,
                        weight: 400,
                        text: resolvedOrderData["CUST_ORDER_ADDRESS"],
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        cubit?.invokeAction(
                          action: [
                            {
                              "actionType": "navigate",
                              "navigationType": "push",
                              "pageUrl": "/order-details",
                              "refresh": true,
                              "pageArgs": {
                                "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"]
                                    .toString()
                              }
                            }
                          ],
                          widgetArgs: widgetArgs,
                        );
                      },
                      child: Icon(
                        Icons.location_on_rounded,
                        size: 24,
                        color: CustomTheme.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                (get(showOrderSummary))
                    ? _buildOrderSummary(resolvedOrderData, constraints)
                    : const SizedBox.shrink(),
                DottedLine(
                  direction: Axis.horizontal,
                  dashColor: CustomTheme.t1,
                  dashGapLength: 6,
                  dashLength: 10,
                ),
                (resolveParam(isDeliveryCard) == false)
                    ? _buildOrderDetails(
                        resolvedOrderData,
                        get(showOrderDetails),
                        cubit,
                      )
                    : const SizedBox.shrink(),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: "Total",
                      weight: 700,
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.currency_rupee,
                          color: CustomTheme.t1,
                          size: 16,
                        ),
                        MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: resolvedOrderData["CUST_ORDER_TOTAL_PRICE"]
                              .toString(),
                          size: 22,
                          weight: 700,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(
                  thickness: 1,
                  endIndent: 0,
                  height: 0,
                  color: CustomTheme.t1,
                ),
                const SizedBox(height: 8),
                ...buttons,
                const SizedBox(height: 8),
                _buildShowHideSummary()
              ],
            ),
          ),
        );
      },
    );
  }

  void hitOrderCardApi({required Map<String, dynamic> data}) {
    if (data['CUST_ORDER_STATUS'] == Constants.orderStatusDelivered) {
      data["CUST_ORDER_ID"] = data["ORDER_ID"];
      cubit?.invokeAction(
        action: [
          {
            "actionType": "apiCall",
            "apiWorkflow": "order",
            "apiAction": "updateStatusByOrderId",
            "path": "/gl",
            "data": data
          },
          {
            "actionType": "apiCall",
            "apiWorkflow": "delivery",
            "apiAction": "updateStatus",
            "path": "/gl",
            "data": data
          },
          {"actionType": "markAsDelivered"},
          {"actionType": "refresh"}
        ],
        widgetArgs: widgetArgs,
      );
    } else {
      cubit?.invokeAction(
        action: [
          {
            "actionType": "apiCall",
            "apiWorkflow": "order",
            "apiAction": "updateStatusByOrderId",
            "path": "/gl",
            "data": data
          },
          {"actionType": "refresh"}
        ],
        widgetArgs: widgetArgs,
      );
    }
  }

  void hitUpdatePaymentStatusApi({required Map<String, dynamic> data}) {
    cubit?.invokeAction(
      action: [
        {
          "actionType": "apiCall",
          "apiWorkflow": "order",
          "apiAction": "updateOrderPaymentStatus",
          "path": "/gl",
          "data": data
        },
        {"actionType": "refresh"}
      ],
      widgetArgs: widgetArgs,
    );
  }

  void hitDeliveryCardApi({required Map<String, dynamic> data}) {
    data["CUST_ORDER_ID"] = data["ORDER_ID"];
    cubit?.invokeAction(
      action: [
        {
          "actionType": "apiCall",
          "apiWorkflow": "order",
          "apiAction": "updateStatusByOrderId",
          "path": "/gl",
          "data": data
        },
        {
          "actionType": "apiCall",
          "apiWorkflow": "delivery",
          "apiAction": "updateStatus",
          "path": "/gl",
          "data": data
        },
        {"actionType": "acceptOrder"},
        {"actionType": "refresh"}
      ],
      widgetArgs: widgetArgs,
    );
  }

  Widget _buildSmallButton({
    required Color boxColor,
    required IconData icon,
    required String text,
    required Function() onTap,
    required BoxConstraints constraints,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        // padding: EdgeInsets.symmetric(horizontal: 36, vertical: 14),
        width: constraints.maxWidth * 0.47,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: boxColor,
          boxShadow: [
            BoxShadow(
              color: CustomTheme.cardShadow,
              blurRadius: 15,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: CustomTheme.t2,
              ),
              const SizedBox(width: 5),
              MiText.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                text: text,
                weight: 700,
                color: "t2",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBigButton({
    required IconData icon,
    required String label,
    required Function() onTap,
    required Color boxColor,
    required BoxConstraints constraints,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: constraints.maxWidth * 0.98,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: boxColor,
          boxShadow: [
            BoxShadow(
              color: CustomTheme.cardShadow,
              blurRadius: 15,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.only(top: 14, bottom: 14),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: CustomTheme.t2,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: CustomTheme.t2,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // List<Widget> setButtonList(Map<String, dynamic> resolvedOrderData,
  //     bool resolvedIsDeliveryCard, List<Widget> buttons) {
  //   if (resolvedIsDeliveryCard == false) {
  //     Map<String, dynamic> body = {
  //       "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
  //       "USER_ID": resolvedOrderData["CUST_USER_ID"],
  //       "MERCH_ID": resolvedOrderData["MERCH_ID"],
  //       "DELIVERY_BOY_ID": resolvedOrderData["DELIVERY_BOY_ID"],
  //       "DELIVERY_BOY_LAT": resolvedOrderData["DELIVERY_BOY_LAT"],
  //       "DELIVERY_BOY_LONG": resolvedOrderData["DELIVERY_BOY_LONG"],
  //       "DELIVERY_STATUS": resolvedOrderData["DELIVERY_STATUS"],
  //       "CUST_ORDER_STATUS": resolvedOrderData["CUST_ORDER_STATUS"],
  //       "CUST_ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
  //     };
  //     switch (resolvedOrderData['DELIVERY_STATUS']) {
  //       case Constants.deliveryStatusAssigned:
  //         buttons = [
  //           LayoutBuilder(builder: (context, constraints) {
  //             return Row(
  //               children: [
  //                 _buildSmallButton(
  //                   boxColor: CustomTheme.red,
  //                   icon: Icons.close,
  //                   text: "Reject",
  //                   constraints: constraints,
  //                   onTap: () {
  //                     body["DELIVERY_STATUS"] =
  //                         Constants.deliveryStatusCancelled;
  //                     body["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusInProgress;
  //                     hitDeliveryCardApi(data: body);
  //                   },
  //                 ),
  //                 const Spacer(),
  //                 _buildSmallButton(
  //                   boxColor: CustomTheme.green,
  //                   icon: Icons.check,
  //                   text: "Accept",
  //                   constraints: constraints,
  //                   onTap: () {
  //                     body["DELIVERY_STATUS"] =
  //                         Constants.deliveryStatusInProgress;
  //                     body["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusOutForDelivery;
  //                     hitDeliveryCardApi(data: body);
  //                   },
  //                 ),
  //               ],
  //             );
  //           }),
  //         ];
  //         break;
  //       case Constants.orderStatusInProgress:
  //         {
  //           buttons = [
  //             _buildBigButton(
  //               icon: Icons.map,
  //               label: "Show Directions",
  //               onTap: () async {
  //                 cubit?.invokeAction(
  //                   action: [
  //                     {
  //                       "actionType": "navigate",
  //                       "navigationType": "push",
  //                       "pageName": "order-details",
  //                       "pageArgs": {
  //                         "ORDER_ID": body["CUST_ORDER_ID"].toString()
  //                       }
  //                     },
  //                     {"actionType": "refresh"}
  //                   ],
  //                   widgetArgs: widgetArgs,
  //                 );
  //               },
  //               boxColor: CustomTheme.accent,
  //             )
  //           ];
  //           break;
  //         }
  //       default:
  //         {
  //           break;
  //         }
  //     }
  //   } else {
  //     Map<String, dynamic> updatedData = {
  //       "CUST_ORDER_STATUS": resolvedOrderData['CUST_ORDER_STATUS'],
  //       "CUST_ORDER_ID": resolvedOrderData['CUST_ORDER_ID'],
  //       "MERCH_ID": resolvedOrderData[Constants.merchId],
  //     };
  //     switch (resolvedOrderData['CUST_ORDER_STATUS']) {
  //       case Constants.orderStatusPending:
  //         buttons = [
  //           LayoutBuilder(builder: (context, constraints) {
  //             return Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 _buildSmallButton(
  //                   boxColor: CustomTheme.red,
  //                   icon: Icons.close,
  //                   text: "Reject",
  //                   constraints: constraints,
  //                   onTap: () {
  //                     updatedData["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusRejected;
  //                     hitOrderCardApi(data: updatedData);
  //                   },
  //                 ),
  //                 SizedBox(width: constraints.maxWidth * 0.05),
  //                 _buildSmallButton(
  //                   boxColor: CustomTheme.green,
  //                   icon: Icons.check,
  //                   text: "Accept",
  //                   constraints: constraints,
  //                   onTap: () {
  //                     updatedData["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusInProgress;
  //                     hitOrderCardApi(data: updatedData);
  //                   },
  //                 ),
  //               ],
  //             );
  //           })
  //         ];
  //         break;
  //       case Constants.orderStatusInProgress:
  //         {
  //           buttons = [
  //             _buildBigButton(
  //               icon: Icons.check,
  //               label: "Deliver Now",
  //               onTap: () async {
  //                 cubit?.invokeAction(
  //                   action: [
  //                     {
  //                       "actionType": "navigate",
  //                       "navigationType": "push",
  //                       "pageName": "assign-team",
  //                       "pageArgs": resolvedOrderData
  //                     },
  //                     {"actionType": "refresh"}
  //                   ],
  //                   widgetArgs: widgetArgs,
  //                 );
  //               },
  //               boxColor: CustomTheme.accent,
  //             ),
  //           ];
  //           break;
  //         }
  //       case Constants.orderStatusAwaitingDelivery:
  //         {
  //           buttons = [
  //             Column(
  //               children: [
  //                 _buildBigButton(
  //                   icon: Icons.access_time_rounded,
  //                   label: Constants.orderStatusAwaitingDelivery,
  //                   onTap: () {}, // no ontap
  //                   boxColor: CustomTheme.t3,
  //                 ),
  //                 const SizedBox(
  //                   height: 16,
  //                 ),
  //                 _buildBigButton(
  //                   icon: Icons.edit,
  //                   label: "Edit Delivery Person",
  //                   onTap: () async {
  //                     cubit?.invokeAction(
  //                       action: [
  //                         {
  //                           "actionType": "navigate",
  //                           "navigationType": "push",
  //                           "pageName": "assign-team",
  //                           "pageArgs": resolvedOrderData
  //                         },
  //                         {"actionType": "refresh"}
  //                       ],
  //                       widgetArgs: widgetArgs,
  //                     );
  //                   },
  //                   boxColor: CustomTheme.accent,
  //                 ),
  //                 const SizedBox(height: 16),
  //                 _buildBigButton(
  //                   icon: Icons.check,
  //                   label: "Mark as Delivered",
  //                   boxColor: CustomTheme.accent,
  //                   onTap: () async {
  //                     Map<String, dynamic>? body = {
  //                       "USER_ID": resolvedOrderData["CUST_USER_ID"],
  //                       "MERCH_ID": resolvedOrderData["MERCH_ID"],
  //                       "DELIVERY_BOY_ID": resolvedOrderData["DELIVERY_BOY_ID"],
  //                       "DELIVERY_BOY_LAT":
  //                           resolvedOrderData["DELIVERY_BOY_LAT"],
  //                       "DELIVERY_BOY_LONG":
  //                           resolvedOrderData["DELIVERY_BOY_LONG"],
  //                       "DELIVERY_STATUS": resolvedOrderData["DELIVERY_STATUS"],
  //                       "CUST_ORDER_STATUS":
  //                           resolvedOrderData["CUST_ORDER_STATUS"],
  //                       "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
  //                     };
  //                     body["DELIVERY_STATUS"] =
  //                         Constants.deliveryStatusDelivered;
  //                     body["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusDelivered;
  //                     hitOrderCardApi(data: body);
  //                     // context.read<ManageOrdersCubit>().update(body);
  //                   },
  //                 ),
  //               ],
  //             )
  //           ];
  //           break;
  //         }
  //       case Constants.orderStatusOutForDelivery:
  //         {
  //           buttons = [
  //             Column(
  //               children: [
  //                 _buildBigButton(
  //                   icon: Icons.gps_fixed_rounded,
  //                   label: "Track Order",
  //                   onTap: () async {
  //                     cubit?.invokeAction(
  //                       action: [
  //                         {
  //                           "actionType": "navigate",
  //                           "navigationType": "push",
  //                           "pageName": "order-details",
  //                           "pageArgs": {
  //                             "ORDER_ID":
  //                                 resolvedOrderData["CUST_ORDER_ID"].toString()
  //                           }
  //                         },
  //                         {"actionType": "refresh"}
  //                       ],
  //                       widgetArgs: widgetArgs,
  //                     );
  //                   }, //opens map
  //                   boxColor: CustomTheme.accent,
  //                 ),
  //                 const SizedBox(height: 16),
  //                 _buildBigButton(
  //                   icon: Icons.check,
  //                   label: "Mark as Delivered",
  //                   boxColor: CustomTheme.accent,
  //                   onTap: () async {
  //                     Map<String, dynamic>? body = {
  //                       "USER_ID": resolvedOrderData["CUST_USER_ID"],
  //                       "MERCH_ID": resolvedOrderData["MERCH_ID"],
  //                       "DELIVERY_BOY_ID": resolvedOrderData["DELIVERY_BOY_ID"],
  //                       "DELIVERY_BOY_LAT":
  //                           resolvedOrderData["DELIVERY_BOY_LAT"],
  //                       "DELIVERY_BOY_LONG":
  //                           resolvedOrderData["DELIVERY_BOY_LONG"],
  //                       "DELIVERY_STATUS": resolvedOrderData["DELIVERY_STATUS"],
  //                       "CUST_ORDER_STATUS":
  //                           resolvedOrderData["CUST_ORDER_STATUS"],
  //                       "ORDER_ID": resolvedOrderData["CUST_ORDER_ID"],
  //                     };
  //                     body["DELIVERY_STATUS"] =
  //                         Constants.deliveryStatusDelivered;
  //                     body["CUST_ORDER_STATUS"] =
  //                         Constants.orderStatusDelivered;
  //                     hitOrderCardApi(data: body);
  //                     // context.read<ManageOrdersCubit>().update(body);
  //                   },
  //                 ),
  //               ],
  //             ),
  //           ];
  //           break;
  //         }
  //       case Constants.orderStatusRejected:
  //         buttons = [
  //           Column(
  //             children: [
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: "Order Recieved at",
  //                 size: 14,
  //                 weight: 500,
  //               ),
  //               const SizedBox(height: 8),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
  //                     resolvedOrderData['CUST_ORDER_CREATED_DATE'])),
  //                 weight: 500,
  //               ),
  //               const SizedBox(height: 12),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: "Order Rejected at",
  //                 size: 14,
  //               ),
  //               const SizedBox(height: 8),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
  //                     resolvedOrderData['CUST_ORDER_MODIFIED_DATE'])),
  //                 weight: 500,
  //               ),
  //             ],
  //           )
  //         ];
  //         break;
  //       case Constants.orderStatusDelivered:
  //         buttons = [
  //           Column(
  //             children: [
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: "Order Recieved at",
  //                 size: 14,
  //                 weight: 500,
  //               ),
  //               const SizedBox(height: 8),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
  //                     resolvedOrderData['CUST_ORDER_CREATED_DATE'])),
  //                 weight: 500,
  //               ),
  //               const SizedBox(height: 12),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: "Order Rejected at",
  //                 size: 14,
  //               ),
  //               const SizedBox(height: 8),
  //               MiText.internal(
  //                 cubit: cubit,
  //                 widgetArgs: widgetArgs,
  //                 text: DateFormat('d MMM, h:mm a').format(DateTime.parse(
  //                     resolvedOrderData['CUST_ORDER_MODIFIED_DATE'])),
  //                 weight: 500,
  //               ),
  //             ],
  //           )
  //         ];
  //         break;
  //       default:
  //         {
  //           break;
  //         }
  //     }
  //   }
  //   return buttons;
  // }

  Widget _buildShowHideSummary() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            bool? resolvedShowOrderSummary = get(showOrderSummary) ?? false;
            update(showOrderSummary, !resolvedShowOrderSummary);
            resolvedShowOrderSummary = get(showOrderSummary);
          },
          child: Text(
            (get(showOrderSummary))
                ? "Hide Order Summary"
                : "Show Order Summary",
            style: TextStyle(
              color: CustomTheme.accent,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        // SizedBox(width: 10),
        Icon(
          (get(showOrderSummary))
              ? Icons.arrow_drop_up_rounded
              : Icons.arrow_drop_down_rounded,
          color: CustomTheme.accent,
          size: 35,
        ),
      ],
    );
  }

  Widget _buildOrderDetails(
    Map<String, dynamic> orderData,
    bool showDetails,
    MiCubit? cubit,
  ) {
    return InkWell(
      onTap: () {
        update(showOrderDetails, !showDetails);
        showDetails = get(showOrderDetails);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6),
            child: Row(
              children: [
                Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: CustomTheme.t1,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 4),
                  child: Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: CustomTheme.t1,
                    ),
                  ),
                ),
                Text(
                  '${orderData['CUST_ORDER_SUBTOTAL'] ?? orderData['CUST_ORDER_TOTAL_PRICE']}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: CustomTheme.t1,
                  ),
                ),
              ],
            ),
          ),
          showDetails
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildDiscountDetails(orderData),
                    const SizedBox(height: 4),
                    buildChargesDetails(orderData),
                    const SizedBox(height: 6),
                  ],
                )
              : Column(
                  children: [
                    if (orderData['CUST_ORDER_TOTAL_CHARGE'] != null &&
                        orderData['CUST_ORDER_TOTAL_CHARGE'] != 0)
                      Row(
                        children: [
                          Text(
                            'Additional Charges',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: CustomTheme.t4,
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(top: 6, right: 4),
                            child: Text(
                              '₹',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: CustomTheme.t4,
                              ),
                            ),
                          ),
                          Text(
                            '${orderData['CUST_ORDER_TOTAL_CHARGE'] ?? 0}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: CustomTheme.t4,
                            ),
                          ),
                        ],
                      ),
                    if (orderData['CUST_ORDER_TOTAL_DISCOUNT'] != null)
                      Row(
                        children: [
                          Text(
                            'Additional Discount',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: CustomTheme.t4,
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(top: 6, right: 4),
                            child: Text(
                              '₹',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: CustomTheme.t4,
                              ),
                            ),
                          ),
                          Text(
                            '${orderData['CUST_ORDER_TOTAL_DISCOUNT'] ?? 0}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: CustomTheme.t4,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
          ((orderData['CUST_ORDER_TOTAL_CHARGE'] != null &&
                      orderData['CUST_ORDER_TOTAL_CHARGE'] != 0) ||
                  (orderData['CUST_ORDER_TOTAL_DISCOUNT'] != null &&
                      orderData['CUST_ORDER_TOTAL_DISCOUNT'] != 0))
              ? Text(
                  !showDetails ? 'View Details' : 'Hide Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: CustomTheme.accent,
                  ),
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget buildChargesDetails(
    Map<String, dynamic> orderData,
  ) {
    if (orderData['CHARGE'] == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Charges',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: CustomTheme.t1,
          ),
        ),
        for (Map charge in orderData['CHARGE'] ?? [])
          Row(
            children: [
              Text(
                '${charge['CHARGE_GROUP']}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: CustomTheme.t4,
                ),
              ),
              if (charge['CUST_ORDER_DETAIL_ITEM_ID'] != null)
                SizedBox(
                  width: 100,
                  child: Text(
                    ' (${charge['CHARGE_ITEM_NAME']})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: CustomTheme.t4,
                    ),
                  ),
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 4),
                child: Text(
                  '₹',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: CustomTheme.t4,
                  ),
                ),
              ),
              Text(
                '${charge['ITEM_CHARGE']}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: CustomTheme.t4,
                ),
              ),
            ],
          ),
        Row(
          children: [
            Text(
              'Total Charges',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: CustomTheme.t1,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 4),
              child: Text(
                '₹',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: CustomTheme.t1,
                ),
              ),
            ),
            Text(
              '${orderData['CUST_ORDER_TOTAL_CHARGE'] ?? 0}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: CustomTheme.t1,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildDiscountDetails(
    Map<String, dynamic> orderData,
  ) {
    if (orderData['DISCOUNT'] == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discounts & Offers',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: CustomTheme.t1,
          ),
        ),
        for (Map discount in orderData['DISCOUNT'] ?? [])
          if (discount['ITEM_DISCOUNT'] != null &&
              discount['ITEM_DISCOUNT'] != 0)
            Row(
              children: [
                (discount['CUST_ORDER_DETAIL_ITEM_ID'] != null)
                    ? SizedBox(
                        width: 100,
                        child: Text(
                          ' (${discount['DISCOUNT_ITEM_NAME']})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: CustomTheme.t4,
                          ),
                        ),
                      )
                    : SizedBox(
                        width: 200,
                        child: Text(
                          ' Other Discounts',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: CustomTheme.t4,
                          ),
                        ),
                      ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 4),
                  child: Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: CustomTheme.t4,
                    ),
                  ),
                ),
                Text(
                  '${discount['ITEM_DISCOUNT']}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: CustomTheme.t4,
                  ),
                ),
              ],
            ),
        Row(
          children: [
            Text(
              'Total Discounts',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: CustomTheme.t1,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 4),
              child: Text(
                '₹',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: CustomTheme.t1,
                ),
              ),
            ),
            Text(
              '${orderData['CUST_ORDER_TOTAL_DISCOUNT'] ?? 0}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: CustomTheme.t1,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderSummary(
    Map<String, dynamic> resolvedOrderData,
    BoxConstraints constraints,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MiText.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          text: "Order Summary",
          size: 14,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < resolvedOrderData['ITEMS'].length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildOrderSummaryElement(
                constraints, resolvedOrderData['ITEMS'][i]),
          ),
      ],
    );
  }

  Widget _buildOrderSummaryElement(
    BoxConstraints constraints,
    Map<String, dynamic> data,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth * 0.50,
                  child: MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: data["CUST_ORDER_DETAIL_ITEM_NAME"],
                    size: 18,
                  ),
                ),
                data['CUST_ORDER_DETAIL_TAG_NAME'] == null
                    ? const SizedBox.shrink()
                    : Container(
                        decoration: BoxDecoration(
                            // color: HexColor("00FFFF"),
                            color:
                                HexColor(data["CUST_ORDER_DETAIL_TAG_COLOUR"]),
                            borderRadius: BorderRadius.circular(25)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: data["CUST_ORDER_DETAIL_TAG_NAME"],
                          // "TAG 1",
                          size: 12,
                          weight: 600,
                        ),
                      )
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                ((data["CUST_ORDER_DETAIL_ITEM_CODE"] != null &&
                        data["CUST_ORDER_DETAIL_ITEM_CODE"] != ""))
                    ? Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: data["CUST_ORDER_DETAIL_ITEM_CODE"],
                          size: 16,
                          weight: 500,
                        ),
                      )
                    : const SizedBox.shrink(),
                Icon(
                  Icons.currency_rupee_outlined,
                  color: CustomTheme.t1,
                  size: 16,
                ),
                MiText.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  text: data["CUST_ORDER_DETAIL_ITEM_PRICE"].toString(),
                  size: 16,
                  weight: 400,
                ),
              ],
            ),
          ],
        ),
        MiText.internal(
          cubit: cubit,
          widgetArgs: widgetArgs,
          text: "x${data["CUST_ORDER_DETAIL_QTY"]}",
          size: 20,
          weight: 400,
        ),
      ],
    );
  }
}

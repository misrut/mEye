import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/constants/Constants.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidgetOld.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class MiButtomSheet extends MiStatefulWidgetOld {
  final ParamDeprecated<Map, Map>? orderData;

  const MiButtomSheet({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    this.orderData,
  });

  static final DraggableScrollableController _scrollController =
      DraggableScrollableController();

  final StateVariable<bool> showOrderDetails =
      const StateVariable('showOrderDetails', false);

  @override
  List<StateVariable> get getStateVariables => [showOrderDetails];

  @override
  Future<void> initState() async {}

  @override
  String get uniqueKey => 'bottomSheet';

  @override
  Widget buildStatefulWidget(BuildContext context) {
    Map? resolveOrderData = resolveParam(orderData);
    String? merchType = context.read<AppBloc>().state.user?['MERCHANT_TYPE'];
    String? currentUserRole = context.read<AppBloc>().state.user?['MERCH_ROLE'];
    String? currentUserId = context.read<AppBloc>().state.user?['USER_ID'];
    String? currentUserType = context.read<AppBloc>().state.user?['USER_TYPE'];
    return DraggableScrollableSheet(
      controller: _scrollController,
      minChildSize: 0.5,
      initialChildSize: 0.65,
      maxChildSize: 0.8,
      snap: false,
      expand: true,
      builder: (
        BuildContext context,
        ScrollController scrollController,
      ) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Column(
            children: [
              _buildBottomSheet(
                data: resolveOrderData ?? {},
                currentUserRole: currentUserRole,
                currentUserId: currentUserId,
                currentUserType: currentUserType,
                merchType: merchType,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheet({
    required Map data,
    required String? currentUserRole,
    required String? currentUserId,
    required String? currentUserType,
    required String? merchType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: CustomTheme.bgColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(27),
        ),
      ),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: LayoutBuilder(builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Container(
                  height: 6,
                  width: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7E7E7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            Center(
              child: _handleUserRoleToShowButton(
                data: data,
                currentUserRole: currentUserRole,
                currentUserId: currentUserId,
                merchType: merchType,
              ),
            ),
            Text(
              'Current Order',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: CustomTheme.t1,
              ),
            ),
            const SizedBox(height: 18),
            _buildBoldText(
                text: "Order ID: ${data["CUST_ORDER_ID"].toString()}"),
            if (currentUserType != Constants.userTypeCustomer)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _buildTextAndIcon(
                  text1: (currentUserType == Constants.userTypeMerchant)
                      ? "${data["USER_FIRST_NAME"]} ${data["USER_LAST_NAME"]}"
                      : "${data["DELIVERY_BOY_FIRST_NAME"]} ${data["DELIVERY_BOY_LAST_NAME"]}",
                  text2: (currentUserType == Constants.userTypeMerchant)
                      ? "${data["CUST_ORDER_PHONE"]}"
                      : '${data["DELIVERY_BOY_PHONE"]}',
                  icon: Icons.phone,
                  constraints: constraints,
                  onTap: () {
                    Uri phoneno = Uri.parse(
                        (currentUserType == Constants.userTypeMerchant)
                            ? "tel:${data["CUST_ORDER_PHONE"]}"
                            : 'tel:${data["DELIVERY_BOY_PHONE"]}');
                    launchUrl(phoneno);
                  },
                ),
              ),
            if (data["CUSTOM_MSG"] != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabelText(text: "Customer Instructions"),
                    Text(
                      "${data["CUSTOM_MSG"]}",
                      style: TextStyle(
                        color: CustomTheme.t4,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            if (currentUserType == Constants.userTypeCustomer)
              if (data["DELIVERY_BOY_FIRST_NAME"] != null)
                (data["DELIVERY_BOY_STATUS"] == "Permanent")
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _buildTextAndIcon(
                          text1: (currentUserType == Constants.userTypeMerchant)
                              ? "${data["USER_FIRST_NAME"]} ${data["USER_LAST_NAME"]}"
                              : "${data["DELIVERY_BOY_FIRST_NAME"]} ${data["DELIVERY_BOY_LAST_NAME"]}",
                          text2: '',
                          icon: Icons.phone,
                          constraints: constraints,
                          onTap: () {
                            Uri phoneno = Uri.parse(
                                (currentUserType == Constants.userTypeMerchant)
                                    ? "tel:${data["CUST_ORDER_PHONE"]}"
                                    : 'tel:${data["DELIVERY_BOY_PHONE"]}');
                            launchUrl(phoneno);
                          },
                        ),
                      ),
            (data["CUST_ORDER_ADDRESS"] == null ||
                    data["MERCH_ADDR_LN_1"] == null)
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _buildTextAndIcon(
                      text1: (currentUserType == Constants.userTypeMerchant)
                          ? "${data["CUST_ORDER_ADDRESS"]}"
                          : "${data["MERCH_ADDR_LN_1"] + data["MERCH_ADDR_LN_2"]}",
                      text2: '',
                      icon: Icons.location_on_rounded,
                      constraints: constraints,
                      onTap: () {},
                    ),
                  ),
            (data["CUST_ORDER_STATUS"] == Constants.orderStatusOutForDelivery)
                ? (currentUserId.toString() ==
                        data["DELIVERY_BOY_ID"].toString())
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          _buildLabelText(text: "Delivered From"),
                          const SizedBox(height: 12),
                          _buildTextAndIcon(
                            text1: "${data["MERCH_NAME"]}",
                            text2: '',
                            icon: Icons.phone,
                            constraints: constraints,
                            onTap: () {
                              Uri phoneno =
                                  Uri.parse('tel:${data["MERCH_PHONE"]}');
                              launchUrl(phoneno);
                            },
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          DottedLine(
                            direction: Axis.horizontal,
                            dashColor: CustomTheme.t1,
                            dashGapLength: 6,
                            dashLength: 10,
                          ),
                          const SizedBox(height: 16),
                          _buildLabelText(text: "Delivery By"),
                          const SizedBox(height: 12),
                          _buildTextAndIcon(
                            text1:
                                "${data["DELIVERY_BOY_FIRST_NAME"]} ${data["DELIVERY_BOY_LAST_NAME"]}",
                            text2: '',
                            icon: Icons.phone,
                            constraints: constraints,
                            onTap: () {
                              Uri phoneno = Uri.parse(
                                  'tel:${data["DELIVERY_BOY_PHONE"]}');
                              launchUrl(phoneno);
                            },
                          ),
                        ],
                      )
                : const SizedBox.shrink(),
            const SizedBox(height: 16),
            _buildLabelText(text: "Order Summary"),
            const SizedBox(height: 8),
            for (int i = 0; i < data["ITEMS"].length; i++)
              _buildOrderSummaryElement(
                data['ITEMS'][i],
              ),
            const SizedBox(height: 12),
            DottedLine(
              direction: Axis.horizontal,
              dashColor: CustomTheme.t1,
              dashGapLength: 6,
              dashLength: 10,
            ),
            const SizedBox(height: 12),

            _buildOrderDetails(data, get(showOrderDetails), cubit),
            // BuildAdditionalOrderDetailsElement(
            //   orderData: data,
            //   showOrderSummary: true,
            // ),

            if (data['CUST_ORDER_TOTAL_PRICE'] != null)
              _buildTextIconText(
                text1: "Total",
                text2: "${data['CUST_ORDER_TOTAL_PRICE']}",
                icon: Icons.currency_rupee,
              ),
            const SizedBox(height: 12),
            if (data['CUST_ORDER_TOTAL_PRICE'] != null)
              Divider(
                thickness: 1,
                endIndent: 0,
                height: 0,
                color: CustomTheme.t1,
              ),
            const SizedBox(height: 16),
          ],
        );
      }),
    );
  }

  Widget _buildOrderDetails(
    Map orderData,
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
                if (orderData['CUST_ORDER_SUBTOTAL'] != null)
                  Text(
                    'Subtotal',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: CustomTheme.t1,
                    ),
                  ),
                const Spacer(),
                if (orderData['CUST_ORDER_SUBTOTAL'] != null)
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
                if (orderData['CUST_ORDER_SUBTOTAL'] != null)
                  Text(
                    '${orderData['CUST_ORDER_SUBTOTAL']}',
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
    Map orderData,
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
    Map orderData,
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

  Widget _handleUserRoleToShowButton({
    required Map data,
    required String? currentUserRole,
    required String? currentUserId,
    required String? merchType,
  }) {
    switch (currentUserRole) {
      case Constants.userRoleOwner:
        if (merchType != "DELIVERY") {
          return _buildMarkAsDeliveredButton(data: data);
        }
        return const SizedBox.shrink();
      case Constants.userRoleDeliveryBoy:
        if (data["CUST_ORDER_STATUS"] == Constants.orderStatusOutForDelivery &&
            data["DELIVERY_BOY_ID"].toString() == currentUserId) {
          print(data["CUST_ORDER_STATUS"]);
          print(data["DELIVERY_BOY_ID"]);
          print(currentUserId);
          return _buildMarkAsDeliveredButton(data: data);
        }
        return const SizedBox.shrink();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMarkAsDeliveredButton({required Map data}) {
    return InkWell(
      onTap: () {
        Map? body = {
          "USER_ID": data["CUST_USER_ID"],
          "MERCH_ID": data["MERCH_ID"],
          "DELIVERY_BOY_ID": data["DELIVERY_BOY_ID"],
          "DELIVERY_BOY_LAT": data["DELIVERY_BOY_LAT"],
          "DELIVERY_BOY_LONG": data["DELIVERY_BOY_LONG"],
          "DELIVERY_STATUS": data["DELIVERY_STATUS"],
          "CUST_ORDER_STATUS": data["CUST_ORDER_STATUS"],
          "CUST_ORDER_ID": data["CUST_ORDER_ID"],
          "ORDER_ID": data["CUST_ORDER_ID"],
        };
        body["DELIVERY_STATUS"] = Constants.deliveryStatusDelivered;
        body["CUST_ORDER_STATUS"] = Constants.orderStatusDelivered;
        cubit?.invokeAction(
          action: [
            {
              "actionType": "apiCall",
              "apiWorkflow": "order",
              "apiAction": "updateStatusByOrderId",
              "path": "/gl",
              "data": body
            },
            {
              "actionType": "apiCall",
              "apiWorkflow": "delivery",
              "apiAction": "updateStatus",
              "path": "/gl",
              "data": body
            },
            {
              "actionType": "markAsDelivered",
            },
            {
              "actionType": "navigate",
              "navigationType": "pop",
            },
          ],
          widgetArgs: widgetArgs,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: 330,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: CustomTheme.accent,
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
                Icons.check,
                size: 22,
                color: CustomTheme.t2,
              ),
              const SizedBox(width: 5),
              Text(
                'Mark as Delivered',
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

  Widget _buildTextIconText(
      {required String text1, required String text2, required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          text1,
          style: TextStyle(
            color: CustomTheme.t1,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        Row(
          children: [
            Icon(
              icon,
              color: CustomTheme.t1,
              size: 16,
            ),
            Text(
              text2,
              style: TextStyle(
                color: CustomTheme.t1,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLabelText({required String text}) {
    return Text(
      text,
      style: TextStyle(
        color: CustomTheme.t5,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBoldText({
    required String text,
  }) {
    return MiText.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      text: text,
      size: 16,
      weight: 700,
    );
  }

  Widget _buildTextAndIcon({
    required String text1,
    required String text2,
    required IconData icon,
    required Function() onTap,
    required BoxConstraints constraints,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: constraints.maxWidth * 0.75,
              child: Text(
                text1,
                style: TextStyle(
                  color: CustomTheme.t1,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            !(text2 == '')
                ? SizedBox(
                    width: constraints.maxWidth * 0.75,
                    child: Text(
                      text2,
                      style: TextStyle(
                        color: CustomTheme.t4,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        ),
        const Spacer(),
        InkWell(
          onTap: onTap,
          child: Icon(
            icon,
            size: 24,
            color: CustomTheme.accent,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummaryElement(
    Map data,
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
                  child: MiText.internal(
                    cubit: cubit,
                    widgetArgs: widgetArgs,
                    text: data["CUST_ORDER_DETAIL_ITEM_NAME"],
                    size: 16,
                  ),
                ),
                const SizedBox(width: 16),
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
                          weight: 400,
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
                          weight: 400,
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
          size: 16,
          weight: 400,
        ),
      ],
    );
  }
}

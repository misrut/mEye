import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meye/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';
import 'package:url_launcher/url_launcher_string.dart';

class OrderCard extends ChatMessageCard {
  const OrderCard({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.data,
    required super.active,
    required super.action,
  });

  @override
  Widget? buildCardBody(BuildContext context) {
    final String displayOrderId = (data['CUSTOM_INVOICE_ID'] ??
            data['custom_invoice_id'] ??
            data['CUST_ORDER_ID'])
        .toString();
    final bool hasCustomInvoiceId = (data['CUSTOM_INVOICE_ID'] ??
                data['custom_invoice_id'])
            ?.toString()
            .trim()
            .isNotEmpty ==
        true;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            Text(
              hasCustomInvoiceId ? displayOrderId : '#$displayOrderId',
              style: TextStyle(
                fontSize: 16,
                color: resolveColor('t1'),
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            data['CUST_ORDER_TOTAL_PRICE'] == null
                ? const SizedBox.shrink()
                : Row(
                    children: [
                      Text(
                        '₹',
                        style: TextStyle(
                          fontSize: 14,
                          color: resolveColor('t1'),
                        ),
                      ),
                      Text(
                        '${data['CUST_ORDER_TOTAL_PRICE']}',
                        style: TextStyle(
                          fontSize: 18,
                          color: resolveColor('t1'),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${data['MERCH_NAME']}',
              style: TextStyle(
                fontSize: 16,
                color: resolveColor('t1'),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                launchUrlString('tel:${data['MERCH_PHONE']}');
              },
              child: Icon(
                Icons.call,
                size: 27,
                color: active ? resolveColor('accent') : resolveColor('t3'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order Status',
                  style: TextStyle(
                    fontSize: 14,
                    color: resolveColor('t4'),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${data['CUST_ORDER_STATUS']}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: resolveColor('t1'),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: active ? resolveColor('accent') : resolveColor('t3'),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                data['CUST_ORDER_STATUS'] == 'PreBook'
                    ? Icons.arrow_forward_ios_rounded
                    : Icons.my_location_rounded,
                size: 24,
                color: resolveColor('white'),
              ),
            ),
          ],
        ),
        ((data['CUST_ORDER_STATUS'] != 'PreBook') &&
                (data['CUST_ORDER_STATUS'] != 'Delivered') &&
                ((data['PAYMENT_STATUS'] == 'Active') ||
                    (data['ORDER_PAYMENT_STATUS'] == 'Requested')))
            ? GestureDetector(
                onTap: () {
                  _showPaymentMessage(data);
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    'View Payment Options',
                    style: TextStyle(
                      fontSize: 14,
                      color: active
                          ? resolveColor('darkAccent')
                          : resolveColor('t3'),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink()
      ],
    );
  }

  FutureOr<void>? _showPaymentMessage(Map orderData) {
    if (orderData["PAYMENT_LINK"] != null) {
      return cubit?.invokeAction(
        action: [
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "sentByClient": true,
              "text": "View Payment Options.",
            }
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text":
                  "Please Pay Rs.\${PAYMENT_TOTAL} via the given payment link below.",
            }
          },
          {
            "condition": ["isNull", "\${PAYMENT_MESSAGE}"],
            "true": null,
            "false": {
              "actionType": "addMessage",
              "message": {
                "component": "message",
                "text": "\${PAYMENT_MESSAGE}",
              }
            },
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": "Payment link: \${PAYMENT_LINK}",
              "messageType": "action",
              "actions": [
                {
                  "label": "Copy Link",
                  "large": true,
                  "action": {
                    "actionType": "copyToClipboard",
                    "copyText": "\${PAYMENT_LINK}"
                  }
                },
                {
                  "label": "Tap to pay",
                  "large": true,
                  "action": {"actionType": "openUrl", "url": "\${PAYMENT_LINK}"}
                },
              ]
            }
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": "Once paid, please mark as paid",
              "messageType": "action",
              "actions": [
                {
                  "label": "Mark as Paid",
                  "large": true,
                  "action": [
                    {
                      "actionType": "apiCall",
                      "path": "/gl",
                      "apiWorkflow": "order",
                      "apiAction": "updateOrderPaymentStatus",
                      "data": {
                        "ORDER_PAYMENT_STATUS": "Paid",
                        "CUST_ORDER_ID": "\${CUST_ORDER_ID}",
                        "MERCH_ID": "\${MERCH_ID}"
                      }
                    },
                    {
                      "actionType": "addMessage",
                      "message": {
                        "component": "message",
                        "sentByClient": true,
                        "text": "Mark as Paid",
                      }
                    },
                    {
                      "actionType": "addMessage",
                      "message": {
                        "component": "message",
                        "text": "Thanks for paying.",
                      }
                    },
                  ]
                },
              ]
            }
          },
        ],
        widgetArgs: widgetArgs,
      );
    } else {
      return cubit?.invokeAction(
        action: [
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "sentByClient": true,
              "text": "View Payment Options.",
            }
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": "This order supports Cash on Delivery.",
            }
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text":
                  "Please pay Rs.\${CUST_ORDER_TOTAL_PRICE} by scaning the following QR or via the UPI ID given below.",
            }
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": "UPI ID: \${UPI_ID}",
              "messageType": "action",
              "actions": [
                {
                  "label": "Copy UPI ID",
                  "large": true,
                  "action": {
                    "actionType": "copyToClipboard",
                    "copyText": "\${UPI_ID}"
                  }
                },
              ]
            }
          },
          {
            "condition": ["isNull", "\${PAYMENT_QR}"],
            "true": {
              "actionType": "addMessage",
              "message": {
                "component": "message",
                "text": "UPI ID: \${UPI_ID}",
                "messageType": "action",
                "actions": [
                  {
                    "label": "Copy UPI ID",
                    "large": true,
                    "action": {
                      "actionType": "copyToClipboard",
                      "copyText": "\${UPI_ID}"
                    }
                  },
                ]
              }
            },
            "false": {
              "actionType": "addMessage",
              "message": {
                "component": "message",
                "messageType": "image",
                "imageUrl": "\${PAYMENT_QR}",
              }
            },
          },
          {
            "actionType": "addMessage",
            "message": {
              "component": "message",
              "text": "Once paid, please mark as paid",
              "messageType": "action",
              "actions": [
                {
                  "label": "Mark as Paid",
                  "large": true,
                  "action": [
                    {
                      "actionType": "apiCall",
                      "path": "/gl",
                      "apiWorkflow": "order",
                      "apiAction": "updateOrderPaymentStatus",
                      "data": {
                        "ORDER_PAYMENT_STATUS": "Paid",
                        "CUST_ORDER_ID": "\${CUST_ORDER_ID}",
                        "MERCH_ID": "\${MERCH_ID}"
                      }
                    },
                    {
                      "actionType": "addMessage",
                      "message": {
                        "component": "message",
                        "sentByClient": true,
                        "text": "Mark as Paid",
                      }
                    },
                    {
                      "actionType": "addMessage",
                      "message": {
                        "component": "message",
                        "text": "Thanks for paying.",
                      }
                    },
                  ]
                },
              ]
            }
          },
        ],
        widgetArgs: widgetArgs,
      );
    }
  }
}

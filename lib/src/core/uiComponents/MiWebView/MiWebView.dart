import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:universal_html/html.dart' as html;

class MiWebViewWidget extends StatefulWidget {
  final MiCubit cubit;
  final String? url;
  final String? html;
  final dynamic onCloseAction;
  final String? onCloseDataKey;
  final List javascriptHandlers;
  final List webEventListeners;

  const MiWebViewWidget({
    super.key,
    required this.cubit,
    this.url,
    this.html,
    this.onCloseAction,
    this.onCloseDataKey,
    this.javascriptHandlers = const [],
    this.webEventListeners = const [],
  });

  @override
  State<MiWebViewWidget> createState() => _MiWebViewWidgetState();
}

class _MiWebViewWidgetState extends State<MiWebViewWidget> {
  final GlobalKey webViewKey = GlobalKey();

  InAppWebViewController? webViewController;
  InAppWebViewSettings settings = InAppWebViewSettings(
    isInspectable: kDebugMode,
    mediaPlaybackRequiresUserGesture: false,
    allowsInlineMediaPlayback: true,
    iframeAllow: "camera; microphone",
    iframeAllowFullscreen: true,
  );

  PullToRefreshController? pullToRefreshController;
  String url = "";
  String? title;
  double progress = 0;
  final urlController = TextEditingController();

  void closeWebView() async {
    if (context.mounted) {
      Navigator.pop(context);
    }
    if (widget.onCloseAction != null) {
      widget.cubit.invokeAction(
        action: widget.onCloseAction,
        widgetArgs: null,
      );
    }
  }

  String? decodeBase64(String base64String) {
    try {
      // Base64 decode
      final decodedBytes = base64.decode(base64String);
      final decodedString = utf8.decode(decodedBytes);

      print('Decoded String: $decodedString');
      return decodedString;
    } catch (e) {
      print('Error decoding Base64: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        closeWebView();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: title == null ? null : Text(title!),
          leading: BackButton(
            onPressed: () async {
              closeWebView();
            },
          ),
        ),
        body: InAppWebView(
          key: webViewKey,
          initialData: (widget.html != null && widget.html! != '')
              ? InAppWebViewInitialData(data: widget.html!)
              : null,
          initialUrlRequest:
              widget.url != null ? URLRequest(url: WebUri(widget.url!)) : null,
          initialSettings: settings,
          pullToRefreshController: pullToRefreshController,
          onWebViewCreated: (controller) {
            webViewController = controller;
          },
          onLoadStart: (controller, url) {
            setState(() {
              this.url = url.toString();
              urlController.text = this.url;
            });
          },
          onLoadStop: (controller, url) async {
            pullToRefreshController?.endRefreshing();
            setState(() {
              this.url = url.toString();
              urlController.text = this.url;
            });

            if (!kIsWeb) {
              // Register closeWebView handler
              controller.addJavaScriptHandler(
                handlerName: 'closeWebView',
                callback: (args) async {
                  if (widget.onCloseDataKey != null) {
                    widget.cubit.updateData(
                      key: widget.onCloseDataKey!,
                      value: args,
                      widgetArgs: null,
                    );
                  }
                  closeWebView();
                },
              );
              // Register all handlers
              for (Map handler in widget.javascriptHandlers) {
                controller.addJavaScriptHandler(
                  handlerName: handler['handlerName'],
                  callback: (args) async {
                    if (handler['argsKey'] != null) {
                      widget.cubit.updateData(
                        key: handler['argsKey'],
                        value: args,
                        widgetArgs: null,
                      );
                    }
                    if (handler['action'] != null) {
                      await widget.cubit.invokeAction(
                        action: handler['action'],
                        widgetArgs: null,
                      );
                    }
                    if (handler['returnData'] != null) {
                      var returnData =
                          widget.cubit.resolve(handler['returnData']);
                      return returnData;
                    }
                  },
                );
              }
            } else {
              print("webEventListeners in : ${widget.webEventListeners}");
              // Listen for the DEBUG_EVENT from the iframe
              for (Map eventListener in widget.webEventListeners) {
                html.window.addEventListener(eventListener['eventName'],
                    (event) async {
                  final message = event as html.MessageEvent;
                  print("message data : ${message.data}");
                  print("data type : ${message.data.runtimeType}");
                  Map? eventData;
                  String? decodedString = decodeBase64(message.data);
                  if (decodedString != null) {
                    if (decodedString.startsWith('{')) {
                      eventData = json.decode(decodedString);
                    }
                  } else {
                    if (decodedString!.startsWith('{')) {
                      eventData = json.decode(decodedString);
                    }
                    eventData = json.decode(message.data);
                  }
                  if (eventListener['eventDataKey'] != null) {
                    widget.cubit.updateData(
                      key: eventListener['eventDataKey'],
                      value: eventData,
                      widgetArgs: null,
                    );
                  }
                  if (eventListener['action'] != null) {
                    dynamic action =
                        widget.cubit.resolve(eventListener['action']);
                    if (action is String && action == 'closeWebView') {
                      closeWebView();
                    } else {
                      await widget.cubit.invokeAction(
                        action: eventListener['action'],
                        widgetArgs: null,
                      );
                    }
                  }
                });
              }
            }
          },
          onCloseWindow: (controller) async {},
          onPermissionRequest: (controller, request) async {
            return PermissionResponse(
                resources: request.resources,
                action: PermissionResponseAction.GRANT);
          },
          shouldOverrideUrlLoading: (controller, navigationAction) async {
            var uri = navigationAction.request.url!;

            if (![
              "http",
              "https",
              "file",
              "chrome",
              "data",
              "javascript",
              "about"
            ].contains(uri.scheme)) {
              if (await canLaunchUrl(uri)) {
                // Launch the App
                await launchUrl(
                  uri,
                );
                // and cancel the request
                return NavigationActionPolicy.CANCEL;
              }
            }

            return NavigationActionPolicy.ALLOW;
          },
          onReceivedError: (controller, request, error) {
            pullToRefreshController?.endRefreshing();
          },
          onProgressChanged: (controller, progress) {
            if (progress == 100) {
              pullToRefreshController?.endRefreshing();
            }
            setState(() {
              this.progress = progress / 100;
              urlController.text = url;
            });
          },
          onUpdateVisitedHistory: (controller, url, androidIsReload) {
            setState(() {
              this.url = url.toString();
              urlController.text = this.url;
            });
          },
          onConsoleMessage: (controller, consoleMessage) {
            if (kDebugMode) {
              print(consoleMessage);
            }
          },
        ),
      ),
    );
  }
}

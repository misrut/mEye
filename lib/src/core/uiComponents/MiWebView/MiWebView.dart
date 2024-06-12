import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
// import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
// import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
// import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
// import 'package:misrut_core/src/core/models/Param.dart';
// import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:url_launcher/url_launcher.dart';

// class MiWebView extends MiStatelessWidget {
//   final Param<String, String>? url;
//   final Param<String, String>? resultKey;

//   const MiWebView({
//     super.key,
//     required super.cubit,
//     required super.widgetArgs,
//     required super.padding,
//     required super.margin,
//     required super.alignment,
//     required super.color,
//     required super.width,
//     required super.height,
//     required this.url,
//     required this.resultKey,
//   });

//   MiWebView.internal({
//     super.key,
//     super.cubit,
//     super.widgetArgs,
//     String? color,
//     num? width,
//     num? height,
//     List? padding,
//     List? margin,
//     String? alignment,
//     String? url,
//     String? resultKey,
//   })  : url = Param(url),
//         resultKey = Param(resultKey),
//         super(
//           color: Param(color, cubit?.themeRepository.helper.get),
//           width: Param(width, DoubleHelper.get),
//           height: Param(height, DoubleHelper.get),
//           padding: Param(padding, EdgeInsetsHelper.get),
//           margin: Param(margin, EdgeInsetsHelper.get),
//           alignment: Param(alignment, AlignmentHelper.get),
//         );

//   @override
//   Widget buildWidget(BuildContext context) {
//     var resolvedUrl = resolveParam(url);
//     if (resolvedUrl != null) {
//       return MiWebViewWidget(
//         cubit: cubit!,
//         url: resolvedUrl,
//         onClosed: (Map result) {},
//       );
//     }
//     return const Text('Invalid url');
//   }
// }

class MiWebViewWidget extends StatefulWidget {
  final MiCubit cubit;
  final String url;
  final dynamic onCloseAction;
  final String? onCloseDataKey;
  final List javascriptHandlers;

  const MiWebViewWidget({
    super.key,
    required this.cubit,
    required this.url,
    this.onCloseAction,
    this.onCloseDataKey,
    this.javascriptHandlers = const [],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: title == null ? null : Text(title!),
        leading: BackButton(
          onPressed: () async {
            await webViewController?.evaluateJavascript(source: """
                window.close();
              """);
          },
        ),
      ),
      body: InAppWebView(
        key: webViewKey,
        initialUrlRequest: URLRequest(url: WebUri(widget.url)),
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
              await controller.evaluateJavascript(source: """
                window.close();
              """);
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
                  var returnData = widget.cubit.resolve(handler['returnData']);
                  return returnData;
                }
              },
            );
          }
        },
        onCloseWindow: (controller) async {
          if (widget.onCloseAction != null) {
            widget.cubit.invokeAction(
              action: widget.onCloseAction,
              widgetArgs: null,
            );
          }
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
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
    );
  }
}

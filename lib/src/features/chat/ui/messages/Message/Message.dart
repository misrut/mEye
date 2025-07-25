import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
// import 'package:misrut_core/src/theme/theme.dart';

class Message extends MiStatelessWidget {
  final int? index;
  final Param<String, String>? text;
  final Param<String, String>? profilePhoto;
  final Param<List, List>? actions;
  final Param<bool, bool>? sentByClient;
  final Param<int, int>? delay;
  final Param<String, String>? textStyle;
  final Param<int, int>? maxLines;

  const Message({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.index,
    required this.text,
    required this.profilePhoto,
    required this.actions,
    required this.sentByClient,
    required this.delay,
    this.textStyle,
    this.maxLines,
  });

  const Message.empty({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.index,
    this.text,
    this.profilePhoto,
    this.actions,
    this.sentByClient,
    this.delay,
    this.textStyle,
    this.maxLines,
  });

  dynamic getMessageData(String? key) {
    if (index != null) {
      return (cubit as ChatCubit?)
          ?.getMessageData(index: index!, key: key, widgetArgs: {});
    }
  }

  void updateMessageData(String? key, dynamic value) {
    if (index != null && key != null) {
      (cubit as ChatCubit?)?.updateMessageData(
          index: index!, key: key, value: value, widgetArgs: {});
    }
  }

  bool checkIfActive() {
    int inactiveIndex = ((cubit as ChatCubit?)?.getInactiveIndex() ?? 0);
    if ((index ?? 0) <= inactiveIndex) {
      return false;
    }
    return true;
  }

  bool get loadWithDelay => true;

  EdgeInsets get messagePadding => const EdgeInsets.fromLTRB(0, 0, 40, 10);

  EdgeInsets get sentByClientMessagePadding =>
      const EdgeInsets.fromLTRB(56, 8, 0, 24);

  Color messageColor(bool sentByClient) {
    if (sentByClient) {
      return resolveColor('secondary50') ?? Colors.white;
    }
    return Colors.white;
  }

  Border? messageBorder(bool sentByClient) {
    return null;
    // if (sentByClient) {
    //   return null;
    // }
    // return Border.all(
    //   strokeAlign: BorderSide.strokeAlignInside,
    //   color: resolveColor('neutral95') ?? Colors.black,
    //   width: 1,
    // );
  }

  @override
  Widget buildWidget(BuildContext context) {
    bool resolvedSentByClient = resolveParam(sentByClient) ?? false;
    if (loadWithDelay) {
      bool loaded = false;
      if (getMessageData('loaded') == true ||
          resolveParam(sentByClient) == true) {
        loaded = true;
      }
      if (!loaded) {
        return buildLoadingMessage();
      }
    }
    bool active = checkIfActive();
    if (!resolvedSentByClient) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (resolveParam(profilePhoto) != null)
              Container(
                height: 32,
                width: 32,
                margin: const EdgeInsets.only(right: 12, bottom: 20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: resolveColor('white'),
                ),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                child: MiNetworkImage.internal(
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  // imageUrl: resolveParam(profilePhoto),
                  imageUrl: "https://www.misrut.com//mrimg/misrut_logo.png",
                ),
              ),
            Flexible(
              child: Container(
                alignment: Alignment.centerLeft,
                padding: messagePadding,
                child: buildMessage(
                  context: context,
                  sentByClient: resolvedSentByClient,
                  active: active,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        alignment:
            resolvedSentByClient ? Alignment.centerRight : Alignment.centerLeft,
        padding:
            resolvedSentByClient ? sentByClientMessagePadding : messagePadding,
        child: buildMessage(
          context: context,
          sentByClient: resolvedSentByClient,
          active: active,
        ),
      ),
    );
  }

  Widget? buildMessage({
    required BuildContext context,
    required bool sentByClient,
    required bool active,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (resolveParam(text) != null)
              Container(
                padding: sentByClient
                    ? const EdgeInsets.fromLTRB(14, 10, 14, 14)
                    : const EdgeInsets.fromLTRB(2, 0, 14, 10),
                decoration: BoxDecoration(
                  color: messageColor(sentByClient),
                  // boxShadow: CustomTheme.shadow100,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(sentByClient ? 20 : 4),
                    topRight: Radius.circular(sentByClient ? 4 : 20),
                    bottomLeft: const Radius.circular(20),
                    bottomRight: const Radius.circular(20),
                  ),
                  border: messageBorder(sentByClient),
                ),
                child: buildMessageBody(
                  context: context,
                  constraints: constraints,
                  active: active,
                  sentByClient: sentByClient,
                ),
              ),
            Builder(
              builder: (context) {
                Widget? cards = buildCards(
                  context: context,
                  active: active,
                );
                if (cards == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(
                      top: resolveParam(text) != null ? 8 : 0, bottom: 4),
                  child: cards,
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget? buildMessageBody({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
    required bool sentByClient,
  }) {
    var resolvedStyle = resolveParamToString(textStyle);
    var resolvedColor = sentByClient ? 't2' : 'onSurface';
    return MiText.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      text: resolveParamToString(text) ?? '',
      style: resolvedStyle ?? 'bodyLarge',
      maxLines: resolveParam(maxLines) ?? 4,
      color: resolvedColor,
    );
  }

  Widget? buildCards({
    required BuildContext context,
    required bool active,
  }) {
    return null;
  }

  Widget buildLoadingMessage() {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(bottom: 10, left: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
        decoration: BoxDecoration(
          color: messageColor(false),
          // boxShadow: CustomTheme.customBoxShadow,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                width: 60,
                padding: const EdgeInsets.only(right: 10, bottom: 10),
                child: SpinKitThreeBounce(
                  color: resolveColor('secondary50'),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

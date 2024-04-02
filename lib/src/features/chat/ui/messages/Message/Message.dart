import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
import 'package:misrut_core/src/theme/theme.dart';

class Message extends MiStatelessWidget {
  final int? index;
  final Param<String, String>? text;
  final Param<List, List>? actions;
  final Param<bool, bool>? sentByClient;
  final Param<int, int>? delay;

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
    required this.actions,
    required this.sentByClient,
    required this.delay,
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
    this.actions,
    this.sentByClient,
    this.delay,
  });

  dynamic getMessageData(String? key) {
    return (cubit as ChatCubit?)
        ?.getMessageData(index: index!, key: key, widgetArgs: {});
  }

  void updateMessageData(String? key, dynamic value) {
    if (key != null) {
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

  EdgeInsets get messagePadding => const EdgeInsets.fromLTRB(0, 0, 56, 10);

  EdgeInsets get sentByClientMessagePadding =>
      const EdgeInsets.fromLTRB(56, 8, 0, 18);

  Color messageColor(bool sentByClient) {
    if (sentByClient) {
      return resolveColor('accent') ?? Colors.white;
    }
    return resolveColor('white') ?? Colors.white;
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
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 14),
      decoration: BoxDecoration(
        color: messageColor(sentByClient),
        boxShadow: CustomTheme.customBoxShadow,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(sentByClient ? 15 : 4),
          topRight: Radius.circular(sentByClient ? 4 : 15),
          bottomLeft: const Radius.circular(15),
          bottomRight: const Radius.circular(15),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (resolveParam(text) != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    resolveParamToString(text) ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      color: sentByClient
                          ? resolveColor('t2')
                          : resolveColor('t1'),
                    ),
                  ),
                ),
              Builder(
                builder: (context) {
                  Widget? cards = buildMessageBody(
                    context: context,
                    constraints: constraints,
                    active: active,
                  );
                  if (cards == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: cards,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget? buildMessageBody({
    required BuildContext context,
    required BoxConstraints constraints,
    required bool active,
  }) {
    return null;
  }

  Widget buildLoadingMessage() {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(bottom: 10, left: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(17, 14, 9, 4),
        decoration: BoxDecoration(
          color: CustomTheme.white,
          boxShadow: CustomTheme.customBoxShadow,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(15),
            bottomLeft: Radius.circular(15),
            bottomRight: Radius.circular(15),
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
                  color: CustomTheme.accent,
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

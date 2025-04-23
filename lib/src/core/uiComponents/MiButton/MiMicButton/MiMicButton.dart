import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';

class MiMicButton extends MiStatelessWidget {
  final Param<dynamic, dynamic>? action;
  final Param<Color, String>? iconColor;
  final Param<Color, String>? backgroundColor;
  final Param<String, String>? base64ReturnKey;

  const MiMicButton({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.action,
    required this.iconColor,
    required this.backgroundColor,
    required this.base64ReturnKey,
  });

  MiMicButton.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic action,
    String? iconColor,
    String? backgroundColor,
    String? base64ReturnKey, // 👈 New param added to internal
  })  : action = Param(action),
        iconColor = Param(iconColor),
        backgroundColor = Param(backgroundColor),
        base64ReturnKey = Param(base64ReturnKey),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  Widget buildWidget(BuildContext context) {
    final resolvedAction = resolveParam(action);
    final micIconColor = resolveParam(iconColor) ?? Colors.white;
    final micBgColor = resolveParam(backgroundColor) ?? Colors.redAccent;
    final recorder = AudioRecorder();
    final overlay = Overlay.of(context);
    var resolvedBase64ReturnKey;

    OverlayEntry? overlayEntry;

    void showOverlay() {
      overlayEntry = OverlayEntry(
        builder: (context) => Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.6),
            child: Center(
              child: Container(
                height: 500,
                width: 500,
                decoration: BoxDecoration(
                  color: micBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.graphic_eq, color: Colors.red, size: 60),
                    SizedBox(height: 10),
                    Text("Listening...",
                        style: TextStyle(color: Colors.green, fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      overlay.insert(overlayEntry!);
    }

    void hideOverlay() {
      overlayEntry?.remove();
      overlayEntry = null;
    }

    return GestureDetector(
      onLongPressStart: (_) async {
        if (await Permission.microphone.request().isGranted) {
          final dir = await getTemporaryDirectory();
          resolvedBase64ReturnKey = resolveParam(base64ReturnKey);
          final filePath =
              "${dir.path}/misrut_recording_${DateTime.now().millisecondsSinceEpoch}.m4a";

          showOverlay();

          await recorder.start(
            const RecordConfig(
              encoder: AudioEncoder.aacLc,
              bitRate: 128000,
              sampleRate: 44100,
            ),
            path: filePath,
          );
        }
      },
      onLongPressEnd: (_) async {
        final path = await recorder.stop();

        hideOverlay();

        if (path != null && resolvedAction != null) {
          final fileBytes = await File(path).readAsBytes();
          final base64Audio = base64Encode(fileBytes);
          await cubit?.invokeAction(
            action: [
              {
                "actionType": "updateData",
                "key": base64ReturnKey,
                "value": base64Audio
              },
              resolvedAction
            ],
            widgetArgs: widgetArgs,
          );
        }
      },
      child: Container(
        width: resolveParam(width)?.toDouble() ?? 64,
        height: resolveParam(height)?.toDouble() ?? 64,
        decoration: BoxDecoration(
          backgroundBlendMode: BlendMode.darken,
          color: micBgColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.mic, color: micIconColor, size: 32),
      ),
    );
  }
}

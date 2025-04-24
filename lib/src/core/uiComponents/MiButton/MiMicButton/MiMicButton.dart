import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:waveform_flutter/waveform_flutter.dart' as wave;

class MiMicButton extends MiStatelessWidget {
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<String, String> iconColor = const Param('iconColor');
  final Param<String, String> backgroundColor = const Param('backgroundColor');
  final Param<String, String> base64ReturnKey = const Param('base64ReturnKey');
  final Param<bool, String> showOverlay = const Param('showOverlay');

  static const String componentName = 'miMicButton';
  @override
  String get getComponentName => componentName;

  const MiMicButton({
    super.key,
    required super.componentConfig,
  });

  const MiMicButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  MiMicButton.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    dynamic action,
    String? iconColor,
    String? backgroundColor,
    String? base64ReturnKey,
    String? showOverlay,
  }) : super(
          componentConfig: ComponentConfig(
            cubit: cubit,
            widgetArgs: widgetArgs,
            config: {
              'color': color,
              'width': width,
              'height': height,
              'padding': padding,
              'margin': margin,
              'alignment': alignment,
              'action': action,
              'iconColor': iconColor,
              'backgroundColor': backgroundColor,
              'base64ReturnKey': base64ReturnKey,
              'showOverlay': showOverlay,
            },
          ),
        );

  @override
  Widget buildWidget(BuildContext context) {
    final resolvedAction = resolveParam(action);
    final actionKey = getRawValue(action);
    final micIconColor = resolveColor(resolveParam(iconColor)) ?? Colors.white;
    final micBgColor =
        resolveColor(resolveParam(backgroundColor)) ?? Colors.redAccent;
    final shouldShowOverlay = resolveParam(showOverlay) ?? false;
    final recorder = AudioRecorder();
    final overlay = Overlay.of(context);
    var resolvedBase64ReturnKey;

    OverlayEntry? overlayEntry;

    void showOverlayUI() {
      if (!shouldShowOverlay) return;

      // Create a stream of random amplitude values
      final Stream<wave.Amplitude> amplitudeStream =
          wave.createRandomAmplitudeStream();

      overlayEntry = OverlayEntry(
        builder: (context) => Positioned.fill(
          child: Scaffold(
            body: Container(
              color: Colors.black.withOpacity(0.6),
              child: Center(
                child: Container(
                  height: 450,
                  width: 450,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                          height: 200,
                          width: 200,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: Center(
                            child: wave.AnimatedWaveList(
                              stream: amplitudeStream,
                              barBuilder: (animation, amplitude) =>
                                  wave.WaveFormBar(
                                maxHeight : 10,
                                animation: animation,
                                amplitude: amplitude,
                                color: micBgColor,
                              ),
                            ),
                          )),
                      const SizedBox(height: 12),
                      const Text(
                        "Listening...",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      overlay.insert(overlayEntry!);
    }

    void hideOverlayUI() {
      if (overlayEntry != null) {
        overlayEntry?.remove();
        overlayEntry = null;
      }
    }

    return GestureDetector(
      onLongPressStart: (_) async {
        if (await Permission.microphone.request().isGranted) {
          final dir = await getTemporaryDirectory();
          resolvedBase64ReturnKey = resolveParam(base64ReturnKey);
          final filePath =
              "${dir.path}/misrut_recording_${DateTime.now().millisecondsSinceEpoch}.m4a";

          showOverlayUI();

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

        hideOverlayUI();

        if (path != null && resolvedAction != null) {
          final fileBytes = await File(path).readAsBytes();
          final base64Audio = base64Encode(fileBytes);
          await cubit?.invokeAction(
            action: [
              {
                "actionType": "updateData",
                "key": getRawValue(base64ReturnKey),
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

@Deprecated(
    "Use MiMicButton.builder instead. This class will be removed by the end of February 2025")
class MiMicButtonBuilder implements IMiWidgetBuilder {
  static const componentName = 'miMicButton';

  @override
  Widget build(
    Map component,
    MiFactory factory,
    MiCubit cubit,
    Map widgetArgs,
  ) {
    return MiMicButton(
      componentConfig: ComponentConfig(
        config: component,
        cubit: cubit,
        widgetArgs: widgetArgs,
      ),
    );
  }
}

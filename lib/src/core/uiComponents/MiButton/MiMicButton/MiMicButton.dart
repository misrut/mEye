import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/utils/ImageUploadUtil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:waveform_flutter/waveform_flutter.dart' as wave;
import 'package:http/http.dart' as http;

class MiMicButton extends MiStatelessWidget {
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<String, String> iconColor = const Param('iconColor');
  final Param<String, String> backgroundColor = const Param('backgroundColor');
  final Param<String, String> base64ReturnKey = const Param('base64ReturnKey');
  final Param<bool, String> showOverlay = const Param('showOverlay');
  final Param<String, String> folderPath = const Param("folderPath");
  final Param<String, String> fileName = const Param("fileName");
  final Param<bool, bool> public = const Param("public");
  final Param<Map, Map> signedUrlApi = const Param("signedUrlApi");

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

  static Future<String> getSignedUrl({
    required Map? signedUrlApi,
    required String filePath,
    required String contentType,
    required MiCubit cubit,
    required Map? widgetArgs,
  }) async {
    try {
      var resolvedSignedUrlApi = signedUrlApi;
      if (resolvedSignedUrlApi != null) {
        var apiData = resolvedSignedUrlApi['data'] ?? {};
        String filePathKey = DataUtil.extractKey(
            key: resolvedSignedUrlApi['filePathKey'] ?? 'FILE_PATH');
        apiData[filePathKey] = filePath;
        String contentTypeKey = DataUtil.extractKey(
            key: resolvedSignedUrlApi['contentTypeKey'] ?? 'CONTENT_TYPE');
        apiData[contentTypeKey] = contentType;
        Map apiCall = {
          "actionType": "apiCall",
          "path": resolvedSignedUrlApi['path'],
          "data": apiData
        };
        apiCall['stateKey'] = '\${response}';
        Map? tempData = {};
        tempData = await cubit.executeAction(
          action: apiCall,
          data: tempData,
          widgetArgs: {},
          executeStartAndEnd: false,
        );
        var response = tempData['response'];
        if (response == null) {
          throw MiException(errorCode: 'UploadFailed');
        }
        String resultUrlKey = '\${DATA.URL}';
        // ignore: use_build_context_synchronously
        String signedUrl = DataUtil.getValue(
          key: resultUrlKey,
          data: response,
          extraArgs: widgetArgs,
          context: cubit.context,
        );
        return signedUrl;
      }
    } catch (_) {
      rethrow;
    }
    throw MiException(errorCode: 'UploadFailed');
  }

  Future<Map<String, dynamic>> uploadAudioFile({
    required String localAudioFilePath,
    required Map signedUrlApi,
    required String folderPath,
    required bool isPublic,
    required MiCubit cubit,
    Map? widgetArgs,
  }) async {
    try {
      final file = XFile(localAudioFilePath);
      final bytes = await file.readAsBytes();
      const contentType =
          "audio/m4a"; // or audio/mpeg, depending on your format

      // 1. Create a filename
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.m4a";
      final fullPath = "$folderPath/$fileName";

      // 2. Prepare signed URL API request
      final requestData = Map<String, dynamic>.from(signedUrlApi['data'] ?? {});
      requestData[signedUrlApi['filePathKey'] ?? 'filePath'] = fullPath;
      requestData[signedUrlApi['contentTypeKey'] ?? 'contentType'] =
          contentType;

      // 3. Make API call to get signed URL
      String signedUrl = await ImageUploadUtil.getSignedUrl(
          signedUrlApi: signedUrlApi,
          filePath: fullPath,
          contentType: contentType,
          cubit: cubit,
          widgetArgs: widgetArgs);

      // 4. Upload audio file to S3 via PUT
      await ImageUploadUtil.uploadFileToS3(
        signedUrl: signedUrl,
        file: file,
        public: resolveParam(public) ?? false,
      );

      // 5. Convert to Base64
      final base64Audio = base64Encode(bytes);

      return {
        "filePath": fullPath,
        "url": signedUrl.split('?').first, // Clean S3 URL without query params
        "base64": base64Audio,
      };
    } catch (e, st) {
      debugPrint("Audio upload failed: $e\n$st");
      rethrow;
    }
  }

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
    final resolvedfolderPath = resolveParam(folderPath) ?? '';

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
                                maxHeight: 10,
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
        final status = await Permission.microphone.status;
        if (status == PermissionStatus.granted) {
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
        }
        else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Please grant microphone permission"),
            ),
          );
        }

      },
      onLongPressEnd: (_) async {
        final path = await recorder.stop();
        final result = uploadAudioFile(
          localAudioFilePath: path!,
          signedUrlApi: resolveParam(signedUrlApi)!,
          folderPath: resolvedfolderPath ?? '',
          isPublic: false,
          cubit: cubit!,
          widgetArgs: widgetArgs,
        );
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

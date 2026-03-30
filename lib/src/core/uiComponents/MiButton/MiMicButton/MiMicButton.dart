import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart' as mi;
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/utils/ImageUploadUtil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:vibration/vibration.dart';
import 'package:waveform_flutter/waveform_flutter.dart' as wave;

import '../../../models/MiException.dart';

class MiMicButton extends MiStatefulWidget {
  final Param<dynamic, dynamic> action = const Param('action');
  final Param<String, String> base64ReturnKey = const Param('base64ReturnKey');
  final Param<bool, String> showOverlay = const Param('showOverlay');
  final Param<String, String> folderPath = const Param("folderPath");
  final Param<String, String> fileName = const Param("fileName");
  final Param<Map, Map> signedUrlApi = const Param("signedUrlApi");
  final Param<bool, bool> showMicButtonApiLoader =
      const Param("showMicButtonApiLoader");
  final Param<double, num> buttonSize =
      const Param("buttonSize", helper: DoubleHelper.get);
  final Param<double, num> iconSize =
      const Param("iconSize", helper: DoubleHelper.get);
  final Param<Color, String> borderColor = const Param("borderColor");

  const MiMicButton({
    super.key,
    required super.componentConfig,
  });

  const MiMicButton.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'miMicButton';
  @override
  String get getComponentName => componentName;

  @override
  State<MiMicButton> createState() => _MiMicButtonState();
}

class _MiMicButtonState extends MiWidgetState<MiMicButton> {
  Param<bool, bool> public = const Param("public");
  Param<bool, String> showOverlay = const Param("showOverlay");
  Param<String, String> folderPath = const Param("folderPath");
  Param<String, String> backgroundColor = const Param("backgroundColor");
  Param<String, String> micIconColor = const Param("micIconColor");
  Param<String, String> fileName = const Param("fileName");
  Param<Map, Map> signedUrlApi = const Param("signedUrlApi");
  Param<bool, bool> showMicButtonApiLoader =
      const Param("showMicButtonApiLoader");
  Param<Color, String> borderColor = const Param("borderColor");
  bool isExpanded = false;
  @override
  void initState() {
    super.initState();
  }

  static Future<String> getSignedUrl({
    required Map? signedUrlApi,
    required String filePath,
    required String contentType,
    required mi.MiCubit cubit,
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
    required mi.MiCubit cubit,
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
    final recorder = AudioRecorder();
    final overlay = Overlay.of(context);

    OverlayEntry? overlayEntry;

    void showOverlayUI(Widget content) {
      if (resolveParam(showOverlay) == false) return;

      // Create a stream of random amplitude values
      final Stream<wave.Amplitude> amplitudeStream =
          wave.createRandomAmplitudeStream();

      overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                const Spacer(),
                Container(
                    height: 50,
                    width: 400,
                    decoration: const BoxDecoration(
                      shape: BoxShape.rectangle,
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(40, 0, 60, 0),
                      child: Center(child: content),
                    )),
                const SizedBox(height: 85),
              ],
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

    // Widget for the "Listening..." state with waveform
    Widget buildListeningWidget() {
      final Stream<wave.Amplitude> amplitudeStream =
          wave.createRandomAmplitudeStream();
      return Center(
        child: wave.AnimatedWaveList(
          stream: amplitudeStream,
          barBuilder: (animation, amplitude) => wave.WaveFormBar(
            maxHeight: 3,
            animation: animation,
            amplitude: amplitude,
            color: resolveColor('accent') ?? Colors.red,
          ),
        ),
      );
    }

    // Widget for the "Uploading..." state with a loader
    Widget buildLoadingWidget() {
      return Center(
          child: CircularProgressIndicator(
        color: resolveColor('accent') ?? Colors.red,
        strokeWidth: 2,
      ));
    }

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Hold the button to record, release to send",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: Colors.black87,
            duration: Duration(seconds: 2),
          ),
        );
      },
      onLongPressStart: (_) async {
        Vibration.vibrate(amplitude: 128);
        final status = await Permission.microphone.status;
        if (status == PermissionStatus.granted) {
          if (await Permission.microphone.request().isGranted) {
            final dir = await getTemporaryDirectory();
            final filePath =
                "${dir.path}/misrut_recording_${DateTime.now().millisecondsSinceEpoch}.m4a";

            showOverlayUI(buildListeningWidget());

            await recorder.start(
              const RecordConfig(
                encoder: AudioEncoder.aacLc,
                bitRate: 128000,
                sampleRate: 44100,
              ),
              path: filePath,
            );
          }
        } else {
          await Permission.microphone.request();
        }
      },
      onLongPressEnd: (_) async {
        Vibration.cancel();
        final path = await recorder.stop();
        uploadAudioFile(
          localAudioFilePath: path!,
          signedUrlApi: resolveParam(signedUrlApi)!,
          folderPath: resolveParam(folderPath) ?? '',
          isPublic: resolveParam(public) ?? false,
          cubit: cubit!,
          widgetArgs: widgetArgs,
        );
        hideOverlayUI();

        if (resolveParam(widget.action) != null) {
          final fileBytes = await File(path).readAsBytes();
          final base64Audio = base64Encode(fileBytes);
          //showloader
          if (resolveParam(showMicButtonApiLoader) == true) {
            showOverlayUI(buildLoadingWidget());
          }
          if (kDebugMode) {
            debugPrint(
                'MiMicButton: showMicButtonApiLoader=${resolveParam(showMicButtonApiLoader)}');
          }
          await cubit?.invokeAction(
            action: [
              {
                "actionType": "updateData",
                "key": getRawValue(widget.base64ReturnKey),
                "value": base64Audio
              },
              resolveParam(widget.action)
            ],
            widgetArgs: widgetArgs,
          );
          hideOverlayUI();
          //endloader
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: resolveParam(widget.buttonSize) ?? 50,
        height: resolveParam(widget.buttonSize) ?? 50,
        decoration: BoxDecoration(
          color: resolveColor(resolveParam(backgroundColor)) ?? Colors.red,
          shape: BoxShape.circle,
          border: resolveParam(widget.borderColor) != null
              ? Border.all(
                  color: resolveParam(widget.borderColor) ?? Colors.red,
                  width: 1,
                )
              : null,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.mic,
            color: resolveColor(resolveParam(micIconColor)) ?? Colors.white,
            size: resolveParam(widget.iconSize) ?? 32),
      ),
    );
  }
}

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:waveform_flutter/waveform_flutter.dart' as wave;

/// Wraps [child] so that [onTap] is called when the child area is tapped,
/// instead of the child's own gesture detector (e.g. button action).
class _TapOverride extends StatelessWidget {
  const _TapOverride({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}

class MiAudioRecorder extends MiStatefulWidget {
  final Param<String, String> icon = const Param('icon');
  final Param<String, String> iconColor = const Param('iconColor');
  final Param<String, String> backgroundColor = const Param('backgroundColor');
  final Param<Widget, Map> stopButton =
      const Param('stopButton', requiresBuild: true);
  final Param<Widget, Map> saveButton =
      const Param('saveButton', requiresBuild: true);
  /// API config for POST meeting/start. Must have path, data (optional), meetingIdKey, uploadIdKey, objectKeyKey (optional).
  final Param<Map, Map> meetingStartApi = const Param('meetingStartApi');
  /// API config for POST get-part-url. Must have path, data (use \${meetingId}, \${uploadId}, \${partNumber}), presignedUrlKey.
  final Param<Map, Map> meetingGetPartUrlApi =
      const Param('meetingGetPartUrlApi');
  /// API config for POST meeting/complete. Must have path, data (use \${meetingId}, \${uploadId}, \${parts}).
  final Param<Map, Map> meetingCompleteApi = const Param('meetingCompleteApi');
  final Param<double, num> buttonSize =
      const Param('buttonSize', helper: DoubleHelper.get);
  final Param<double, num> iconSize =
      const Param('iconSize', helper: DoubleHelper.get);
  final Param<Color, String> borderColor = const Param('borderColor');

  const MiAudioRecorder({
    super.key,
    required super.componentConfig,
  });

  const MiAudioRecorder.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'miAudioRecorder';
  @override
  String get getComponentName => componentName;

  @override
  State<MiAudioRecorder> createState() => _MiAudioRecorderState();
}

class _MiAudioRecorderState extends MiWidgetState<MiAudioRecorder> {
  Param<String, String> backgroundColor = const Param('backgroundColor');
  Param<String, String> micIconColor = const Param('iconColor');

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _isRecording = false;

  // Multipart upload state
  String? meetingId;
  String? uploadId;
  String? objectKey;
  int nextPartNumber = 1;
  List<Map<String, dynamic>> uploadedParts = [];
  final BytesBuilder buffer = BytesBuilder();
  static const int partSize = 5 * 1024 * 1024; // 5 MB
  bool uploadInProgress = false;

  StreamSubscription<Uint8List>? _streamSubscription;
  final StreamController<Uint8List> _recorderStreamController =
      StreamController<Uint8List>.broadcast();
  final StreamController<wave.Amplitude> _waveformController =
      StreamController<wave.Amplitude>.broadcast();
  Timer? _waveformTimer;

  @override
  void dispose() {
    _streamSubscription?.cancel();
    _recorderStreamController.close();
    _waveformTimer?.cancel();
    _waveformController.close();
    _recorder.closeRecorder();
    super.dispose();
  }

  /// Waveform uses a periodic stream while recording (flutter_sound stream doesn't provide amplitude).
  void _startWaveformStream() {
    _waveformTimer?.cancel();
    _waveformTimer = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (!_waveformController.isClosed && _isRecording) {
        _waveformController.add(wave.Amplitude(
          current: 30.0 + (DateTime.now().millisecond % 40),
          max: 100,
        ));
      }
    });
  }

  void _stopWaveformStream() {
    _waveformTimer?.cancel();
    _waveformTimer = null;
  }

  /// Call meeting/start via cubit apiCall. Returns map with meetingId, uploadId, objectKey.
  Future<Map<String, dynamic>?> _callMeetingStart() async {
    final api = resolveParam(widget.meetingStartApi);
    if (api == null || cubit == null) return null;
    final path = api['path'] as String?;
    if (path == null) return null;
    final Map<String, dynamic> action = {
      'actionType': 'apiCall',
      'path': path,
      'data': Map<String, dynamic>.from(api['data'] ?? {}),
      'stateKey': r'${response}',
      'showLoader': false,
    };
    Map? tempData = {};
    try {
      tempData = await cubit!.executeAction(
        action: action,
        data: tempData,
        widgetArgs: widgetArgs,
        executeStartAndEnd: false,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MiAudioRecorder: meetingStart failed: $e');
      }
      return null;
    }
    final response = tempData['response'];
    if (response == null || response is! Map) return null;
    final meetingIdKey = (api['meetingIdKey'] ?? 'meetingId') as String?;
    final uploadIdKey = (api['uploadIdKey'] ?? 'uploadId') as String?;
    final objectKeyKey = api['objectKeyKey'] as String?;
    final meetingId = DataUtil.getValue(
      key: meetingIdKey,
      data: response,
      extraArgs: widgetArgs,
      context: cubit!.context,
    ) as String?;
    final uploadId = DataUtil.getValue(
      key: uploadIdKey,
      data: response,
      extraArgs: widgetArgs,
      context: cubit!.context,
    ) as String?;
    final objectKeyVal = objectKeyKey != null
        ? DataUtil.getValue(
            key: objectKeyKey,
            data: response,
            extraArgs: widgetArgs,
            context: cubit!.context,
          )
        : null;
    if (meetingId == null || uploadId == null) return null;
    return {
      'meetingId': meetingId,
      'uploadId': uploadId,
      'objectKey': objectKeyVal,
    };
  }

  /// Call get-part-url via cubit apiCall. Returns presigned URL string.
  /// Config data may use \${meetingId}, \${uploadId}, \${partNumber}; we pass these in data.
  Future<String?> _callGetPartUrl(
    String meetingId,
    String uploadId,
    int partNumber,
  ) async {
    final api = resolveParam(widget.meetingGetPartUrlApi);
    if (api == null || cubit == null) return null;
    final path = api['path'] as String?;
    if (path == null) return null;
    final Map<String, dynamic> action = {
      'actionType': 'apiCall',
      'path': path,
      'data': api['data'] ?? {},
      'stateKey': r'${response}',
      'showLoader': false,
    };
    final Map<String, dynamic> tempData = {
      'meetingId': meetingId,
      'uploadId': uploadId,
      'partNumber': partNumber,
    };
    try {
      final result = await cubit!.executeAction(
        action: action,
        data: tempData,
        widgetArgs: widgetArgs,
        executeStartAndEnd: false,
      );
      final response = result['response'];
      if (response == null || response is! Map) return null;
      final presignedUrlKey =
          (api['presignedUrlKey'] ?? 'presignedUrl') as String?;
      return DataUtil.getValue(
        key: presignedUrlKey,
        data: response,
        extraArgs: widgetArgs,
        context: cubit!.context,
      ) as String?;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('MiAudioRecorder: getPartUrl failed: $e');
      }
      return null;
    }
  }

  /// Call meeting/complete via cubit apiCall.
  /// Config data may use \${meetingId}, \${uploadId}, \${parts}; we pass these in data.
  Future<bool> _callMeetingComplete(
    String meetingId,
    String uploadId,
    List<Map<String, dynamic>> parts,
  ) async {
    final api = resolveParam(widget.meetingCompleteApi);
    if (api == null || cubit == null) return false;
    final path = api['path'] as String?;
    if (path == null) return false;
    final Map<String, dynamic> action = {
      'actionType': 'apiCall',
      'path': path,
      'data': api['data'] ?? {},
      'stateKey': r'${response}',
      'showLoader': false,
    };
    final Map<String, dynamic> tempData = {
      'meetingId': meetingId,
      'uploadId': uploadId,
      'parts': parts,
    };
    try {
      await cubit!.executeAction(
        action: action,
        data: tempData,
        widgetArgs: widgetArgs,
        executeStartAndEnd: false,
      );
      return true;
    } catch (e) {
      debugPrint('MiAudioRecorder meetingComplete failed: $e');
      return false;
    }
  }

  Future<void> _uploadNextPart() async {
    if (uploadInProgress) return;
    if (buffer.length < partSize) return;

    uploadInProgress = true;
    final partNumber = nextPartNumber;
    Uint8List partBytes;
    final all = buffer.toBytes();
    if (all.length <= partSize) {
      partBytes = all;
      buffer.clear();
    } else {
      partBytes = Uint8List.sublistView(all, 0, partSize);
      buffer.clear();
      buffer.add(all.sublist(partSize));
    }

    const maxRetries = 2;
    final mid = meetingId;
    final uid = uploadId;
    if (mid == null || uid == null) {
      uploadInProgress = false;
      return;
    }
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        debugPrint('MiAudioRecorder: Uploading part $partNumber');
        final presignedUrl = await _callGetPartUrl(mid, uid, partNumber);
        if (presignedUrl == null || presignedUrl.isEmpty) {
          throw Exception('get-part-url returned no presignedUrl');
        }

        final putRes = await http.put(
          Uri.parse(presignedUrl),
          headers: {'Content-Type': 'application/octet-stream'},
          body: partBytes,
        );
        if (putRes.statusCode != 200) {
          throw Exception('PUT part failed: ${putRes.statusCode}');
        }
        final etag = putRes.headers['etag'] ?? putRes.headers['ETag'];
        if (etag == null) throw Exception('Missing ETag in response');
        uploadedParts.add({'partNumber': partNumber, 'etag': etag});
        nextPartNumber++;
        debugPrint('MiAudioRecorder: Part uploaded');
        break;
      } catch (e) {
        debugPrint(
            'MiAudioRecorder: Upload part failed (attempt ${attempt + 1}): $e');
        if (attempt == maxRetries - 1) {
          debugPrint('MiAudioRecorder: Part upload gave up after retries');
        }
      }
    }

    uploadInProgress = false;
    if (buffer.length >= partSize) {
      unawaited(_uploadNextPart());
    }
  }

  void _onRecorderData(Uint8List chunk) {
    buffer.add(chunk);
    if (buffer.length >= partSize) {
      unawaited(_uploadNextPart());
    }
  }

  Future<void> _startRecording() async {
    final status = await Permission.microphone.status;
    if (status != PermissionStatus.granted) {
      await Permission.microphone.request();
      return;
    }
    try {
      debugPrint('MiAudioRecorder: Recording started');
      final startResult = await _callMeetingStart();
      if (startResult == null) {
        throw Exception('meeting/start API failed or returned invalid data');
      }
      meetingId = startResult['meetingId'] as String?;
      uploadId = startResult['uploadId'] as String?;
      objectKey = startResult['objectKey'] as String?;
      if (meetingId == null || uploadId == null) {
        throw Exception('meeting/start missing meetingId or uploadId');
      }
      nextPartNumber = 1;
      uploadedParts.clear();
      buffer.clear();
      debugPrint('MiAudioRecorder: Multipart upload created');

      await _recorder.openRecorder();
      _streamSubscription?.cancel();
      _streamSubscription =
          _recorderStreamController.stream.listen(_onRecorderData);

      await _recorder.startRecorder(
        codec: Codec.opusWebM,
        bitRate: 128000,
        sampleRate: 44100,
        toStream: _recorderStreamController.sink,
      );

      _isRecording = true;
      _startWaveformStream();
      setState(() {});
    } catch (e) {
      debugPrint('MiAudioRecorder start failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;
    try {
      await _recorder.stopRecorder();
      _streamSubscription?.cancel();
      _streamSubscription = null;
      _stopWaveformStream();
      _isRecording = false;

      while (buffer.length > 0) {
        final chunk = buffer.length > partSize ? partSize : buffer.length;
        final all = buffer.toBytes();
        buffer.clear();
        final partBytes = all.length <= chunk ? all : all.sublist(0, chunk);
        if (all.length > chunk) buffer.add(all.sublist(chunk));

        uploadInProgress = true;
        final mid = meetingId;
        final uid = uploadId;
        const maxRetries = 2;
        for (var attempt = 0; attempt < maxRetries; attempt++) {
          try {
            final partNumber = nextPartNumber;
            debugPrint('MiAudioRecorder: Uploading part $partNumber');
            final presignedUrl = mid != null && uid != null
                ? await _callGetPartUrl(mid, uid, partNumber)
                : null;
            if (presignedUrl == null || presignedUrl.isEmpty) {
              throw Exception('get-part-url returned no presignedUrl');
            }

            final putRes = await http.put(
              Uri.parse(presignedUrl),
              headers: {'Content-Type': 'application/octet-stream'},
              body: partBytes,
            );
            if (putRes.statusCode != 200) {
              throw Exception('PUT part failed: ${putRes.statusCode}');
            }
            final etag = putRes.headers['etag'] ?? putRes.headers['ETag'];
            if (etag == null) throw Exception('Missing ETag');
            uploadedParts.add({'partNumber': partNumber, 'etag': etag});
            nextPartNumber++;
            debugPrint('MiAudioRecorder: Part uploaded');
            break;
          } catch (e) {
            debugPrint(
                'MiAudioRecorder: Final part upload failed (attempt ${attempt + 1}): $e');
          }
        }
        uploadInProgress = false;
      }

      debugPrint('MiAudioRecorder: Completing upload');
      final mid = meetingId;
      final uid = uploadId;
      if (mid != null && uid != null) {
        final ok = await _callMeetingComplete(mid, uid, uploadedParts);
        if (ok) {
          debugPrint('MiAudioRecorder: Upload completed');
        } else {
          debugPrint('MiAudioRecorder: Complete failed');
        }
      }
    } catch (e) {
      debugPrint('MiAudioRecorder stop failed: $e');
    }

    meetingId = null;
    uploadId = null;
    objectKey = null;
    nextPartNumber = 1;
    uploadedParts.clear();
    buffer.clear();
    setState(() {});
  }

  Future<void> _saveToLocalStorage() async {
    if (_isRecording) {
      await _stopRecording();
    }
  }

  @override
  Widget buildWidget(BuildContext context) {
    final resolvedStopButton = resolveParam(widget.stopButton);
    final resolvedSaveButton = resolveParam(widget.saveButton);
    final micButtonSize = resolveParam(widget.buttonSize) ?? 50;
    final iconSize = resolveParam(widget.iconSize) ?? 32;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _isRecording
              ? null
              : () async {
                  await _startRecording();
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: micButtonSize,
            height: micButtonSize,
            decoration: BoxDecoration(
              color: resolveColor(resolveParam(backgroundColor)) ??
                  resolveColor('primary') ??
                  Colors.red,
              shape: BoxShape.circle,
              border: resolveParam(widget.borderColor) != null
                  ? Border.all(
                      color: resolveParam(widget.borderColor) ?? Colors.grey,
                      width: 1,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mic,
              color: resolveColor(resolveParam(micIconColor)) ?? Colors.white,
              size: iconSize,
            ),
          ),
        ),
        if (_isRecording) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            width: double.infinity,
            child: Center(
              child: wave.AnimatedWaveList(
                stream: _waveformController.stream,
                barBuilder: (animation, amplitude) => wave.WaveFormBar(
                  maxHeight: 4,
                  animation: animation,
                  amplitude: amplitude,
                  color: resolveColor('accent') ??
                      resolveColor('primary') ??
                      Colors.blue,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (resolvedStopButton != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _TapOverride(
                    onTap: _stopRecording,
                    child: resolvedStopButton,
                  ),
                ),
              if (resolvedSaveButton != null)
                _TapOverride(
                  onTap: _saveToLocalStorage,
                  child: resolvedSaveButton,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

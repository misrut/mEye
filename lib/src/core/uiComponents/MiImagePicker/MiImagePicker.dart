import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'; // Required for kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart'; // Required for GoRouter
import 'package:image_picker/image_picker.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

// Core imports
import 'package:meye/src/core/helpers/DoubleHelper.dart';
import 'package:meye/src/core/models/ComponentConfig.dart';
import 'package:meye/src/core/models/Param.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart'; // Required for MiNetworkImage
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/core/utils/ImageCompressionPreset.dart';
import 'package:meye/src/core/utils/ImageFileUtil.dart';
import 'package:meye/src/core/utils/ImagePickerUtil.dart';
import 'package:meye/src/core/utils/ImageUploadUtil.dart';
import 'package:meye/src/features/snackbar/ui/MiSnackBar.dart';

import 'MiImagePickerTagPage.dart';

class MiImagePicker extends MiStatefulWidget {
  final Param<dynamic, String> imagePath = const Param("imagePath");
  final Param<String, String> folderPath = const Param("folderPath");
  final Param<String, String> fileName = const Param("fileName");
  final Param<bool, bool> public = const Param("public");
  final Param<bool, bool> allowMultiple = const Param("allowMultiple");
  final Param<int, int> maxImages = const Param("maxImages");
  final Param<Map, Map> signedUrlApi = const Param("signedUrlApi");
  final Param<String, String> label = const Param("label");
  final Param<String, String> description = const Param("description");
  final Param<String, String> imageTaggingKey = const Param("imageTaggingKey");
  final Param<String, String> imageTaggingLabel =
      const Param("imageTaggingLabel");
  final Param<String, String> imageTaggingTextFieldLabel =
      const Param("imageTaggingTextFieldLabel");
  final Param<bool, bool> localPreview = const Param("localPreview");
  final Param<double, num> maxUploadSize =
      const Param("maxUploadSize", helper: DoubleHelper.get); // In KBs
  final Param<List, List> allowedExtensions = const Param("allowedExtensions");
  final Param<bool, bool> skipEditor = const Param("skipEditor");
  final Param<String, String> compressionLevel =
      const Param("compressionLevel");

  const MiImagePicker({
    super.key,
    required super.componentConfig,
  });

  const MiImagePicker.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'imagePicker';
  @override
  String get getComponentName => componentName;

  @override
  State<MiImagePicker> createState() => _MiImagePickerState();
}

class _MiImagePickerState extends MiWidgetState<MiImagePicker> {
  List imageMaps = [];

  @override
  void initState() {
    super.initState();
    List updatedImageMaps = [];
    var resolvedImagePath = resolveParam(widget.imagePath);
    if (resolvedImagePath is List) {
      for (var imagePath in resolvedImagePath) {
        updatedImageMaps.add(ImageUploadUtil.getImageMapFromPath(imagePath));
      }
    } else if (resolvedImagePath is String) {
      updatedImageMaps
          .add(ImageUploadUtil.getImageMapFromPath(resolvedImagePath));
    }
    imageMaps = updatedImageMaps;
  }

  // Re-sync previews when imagePath is changed from outside the picker.
  // Skipped while an upload is in progress; processImagePickerResult owns that state.
  void _syncFromState() {
    if (imageMaps.any((map) => map['state'] == 'uploading')) return;

    var resolvedImagePath = resolveParam(widget.imagePath);
    List<String> externalPaths;
    if (resolvedImagePath is String) {
      externalPaths = [resolvedImagePath];
    } else if (resolvedImagePath is List) {
      externalPaths = resolvedImagePath
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    } else {
      externalPaths = [];
    }

    List<String> localPaths = imageMaps
        .where((map) => map['state'] == 'uploaded' && map['s3Path'] != null)
        .map((map) => map['s3Path'] as String)
        .toList();

    if (listEquals(externalPaths, localPaths)) return;
    imageMaps = externalPaths
        .map((path) => ImageUploadUtil.getImageMapFromPath(path))
        .toList();
  }

  Future<void> processImagePickerResult({
    required BuildContext context,
    required dynamic imagePickerResult,
  }) async {
    try {
      if (!mounted) return; // Check if widget is active

      if (imagePickerResult is XFile) {
        imagePickerResult = [imagePickerResult];
      }
      if (imagePickerResult == null || imagePickerResult is! List) {
        return;
      }

      List updatedImageMaps = imageMaps.toList();
      List imagesToUpload = [];
      var resolvedMaxUploadSize = resolveParam(widget.maxUploadSize);
      final resolvedCompressionLevel = resolveParam(widget.compressionLevel);
      final compressionPreset =
          ImageCompressionPreset.resolve(resolvedCompressionLevel);

      for (var xFile in imagePickerResult) {
        // The route limit covers every file. The level's own limit covers images
        // only (level 'none' uploads the original, so it keeps a ceiling).
        final num? maxSizeKb = resolvedMaxUploadSize ??
            (ImageFileUtil.isImage(xFile as XFile)
                ? compressionPreset.maxImageSizeKb
                : null);
        if (maxSizeKb != null) {
          double sizeInKb = await xFile.length() / 1024;
          if (sizeInKb > maxSizeKb) {
            if (mounted) {
              MiSnackBar.showErrorSnackBar(
                cubit: cubit!,
                message:
                    'File too large! Max: ${(maxSizeKb / 1024).toStringAsFixed(1)}MB',
              );
            }
            continue;
          }
        }
        imagesToUpload.add(xFile);
        updatedImageMaps.add(ImageUploadUtil.getImageMapFromXFile(xFile));
      }

      if (imagesToUpload.isNotEmpty) {
        if (!resolvedAllowMultiple) {
          updatedImageMaps = [updatedImageMaps.last];
        }

        if (mounted) {
          setState(() {
            imageMaps = updatedImageMaps;
          });
        }

        // Videos and documents pass through; web compression stays in memory.
        for (int i = 0; i < imagesToUpload.length; i++) {
          imagesToUpload[i] = await ImageFileUtil.compressImage(
            imagesToUpload[i],
            level: resolvedCompressionLevel,
          );
        }
      }

      // Perform Upload
      List uploadedImageMaps = await ImageUploadUtil.uploadLocalImages(
        imagesToUpload: imagesToUpload,
        folderPath: resolveParam(widget.folderPath) ?? '',
        fileName: resolveParam(widget.fileName),
        signedUrlApi: resolveParam(widget.signedUrlApi)!,
        public: resolveParam(widget.public) ?? false,
        cubit: cubit!,
        widgetArgs: widgetArgs,
        compressionLevel: resolvedCompressionLevel,
      );

      // === CRITICAL FIX: Check mounted before updating UI after async upload ===
      if (!mounted) return;

      updatedImageMaps.removeWhere((e) => e['state'] == 'uploading');
      for (int i = 0; i < uploadedImageMaps.length; i++) {
        uploadedImageMaps[i]['state'] = 'uploaded';
        updatedImageMaps.add(uploadedImageMaps[i]);
      }

      updateImagePath(updatedImageMaps);
      setState(() {
        imageMaps = updatedImageMaps;
      });
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('MiImagePicker: upload error: $e');
        debugPrint('MiImagePicker: stack: $stackTrace');
      }

      if (mounted) {
        setState(() {
          imageMaps.removeWhere((map) => map['state'] == 'uploading');
        });
        MiSnackBar.showErrorSnackBar(
          cubit: cubit!,
          message: 'Upload failed: $e',
        );
      }
    }
  }

  void updateImagePath(dynamic imageMaps, {bool includeNotUploaded = false}) {
    ImagePickerUtil.updateImagePath(
      imageMaps: imageMaps,
      allowMultiple: resolvedAllowMultiple,
      cubit: cubit,
      imagePathKey: getRawValue(widget.imagePath)!,
      widgetArgs: widgetArgs,
      includeNotUploaded: includeNotUploaded,
    );
  }

  Future<void> pickImage({
    required BuildContext context,
    required ImageSource source,
    bool isVideo = false,
  }) async {
    final ImagePicker picker = ImagePicker();
    dynamic imagePickerResult;
    int? imageQuality;
    double? maxHeight;
    double? maxWidth;

    if (resolveParam(widget.maxUploadSize) == null) {
      imageQuality = 100;
      final double? cameraMaxDimension = ImageCompressionPreset.resolve(
        resolveParam(widget.compressionLevel),
      ).cameraMaxDimension;
      maxHeight = cameraMaxDimension;
      maxWidth = cameraMaxDimension;
    }

    if (source == ImageSource.camera) {
      if (isVideo) {
        imagePickerResult = await picker.pickVideo(
          source: ImageSource.camera,
          maxDuration: const Duration(minutes: 1),
        );
      } else {
        imagePickerResult = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: imageQuality,
          maxHeight: maxHeight,
          maxWidth: maxWidth,
        );
      }
    } else {
      imagePickerResult = await ImageFileUtil.pickFiles(
        allowedExtensions:
            resolveParam(widget.allowedExtensions)?.cast<String>() ??
                ['jpg', 'png', 'jpeg', 'webp', 'mp4', 'mov', 'avi', 'mkv'],
        allowMultiple: resolvedAllowMultiple,
      );
    }

    if (imagePickerResult == null || !context.mounted) return;

    List<XFile> files = imagePickerResult is XFile
        ? [imagePickerResult]
        : List<XFile>.from(imagePickerResult);

    if (files.isEmpty) return;
    List<XFile> editedFiles = [];
    final bool skipEditorResolved = resolveParam(widget.skipEditor) == true;

    for (var file in files) {
      if (skipEditorResolved || !ImageFileUtil.isImage(file)) {
        editedFiles.add(file);
        continue;
      }

      Uint8List data = await file.readAsBytes();
      if (!context.mounted) return;
      Uint8List? editedImageBytes = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            body: ProImageEditor.memory(
              data,
              callbacks: ProImageEditorCallbacks(
                onImageEditingComplete: (Uint8List bytes) async {
                  Navigator.pop(context, bytes);
                },
              ),
            ),
          ),
        ),
      );

      if (editedImageBytes != null) {
        editedFiles.add(await ImageFileUtil.createEditedImage(editedImageBytes));
      } else {
        editedFiles.add(file);
      }
    }

    if (context.mounted) {
      await processImagePickerResult(
        context: context,
        imagePickerResult: editedFiles,
      );
    }
  }

  void removeImage(int index) {
    List updatedImageMaps = imageMaps;
    updatedImageMaps.removeAt(index);
    updateImagePath(updatedImageMaps, includeNotUploaded: true);
    setState(() {
      imageMaps = updatedImageMaps;
    });
  }

  bool get resolvedAllowMultiple => resolveParam(widget.allowMultiple) ?? true;

  @override
  Widget buildWidget(BuildContext context) {
    return BlocBuilder(
      bloc: cubit,
      builder: (context, state) {
        _syncFromState();
        List imageMaps = this.imageMaps;
        return Container(
          decoration: BoxDecoration(
            color: resolveColor('white') ?? Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: resolveColor('primary') ?? Colors.grey,
              width: 0.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                _buildAddButton(context),
                _buildTaggingButton(context),
                _buildMaxSizeLabel(context),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (int i = 0; i < imageMaps.length; i++)
                      Container(
                        height: 100,
                        width: 100,
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade200,
                        ),
                        child: Stack(
                          children: <Widget>[
                            SizedBox(
                              height: 100,
                              width: 100,
                              child: buildImage(imageMaps[i]),
                            ),
                            if (imageMaps[i]['state'] == 'uploading')
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withOpacity(0.4),
                                  child: Center(
                                    child: SizedBox(
                                      height: 60,
                                      width: 60,
                                      child: SpinKitCircle(
                                        color: resolveColor('white'),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              right: 1,
                              child: GestureDetector(
                                onTap: () {
                                  removeImage(i);
                                },
                                child: Icon(
                                  Icons.cancel,
                                  color: resolveColor('red'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (imageMaps.isNotEmpty) const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildImage(Map imageMap) {
    // 1. Determine Extension safely
    String extension = imageMap['extension'] ?? '';
    final String? s3Path = imageMap['s3Path'];
    final String? localPath = imageMap['localPath'];

    // If local extension is missing, guess from the S3 URL
    if ((extension.isEmpty || extension == 'bin') && s3Path != null) {
      extension = s3Path.split('.').last;
    }

    // 2. CHECK FOR VIDEO
    // We use isVideoFile logic here manually to check extension
    final lowerExt = extension.toLowerCase();
    final isVideo = ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(lowerExt);

    if (isVideo) {
      // Determine which path to use (Local takes priority for faster preview)
      final path = localPath ?? s3Path;

      if (path != null) {
        return VideoThumbnailWidget(
          path: path,
          isLocal: localPath != null,
        );
      }
    }

    // 3. Handle Unsupported / Document Formats (Text & Icon fallback)
    if (!['png', 'jpg', 'jpeg', 'webp'].contains(lowerExt)) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey.shade100,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              lowerExt == 'xlsx' || lowerExt == 'xls' || lowerExt == 'csv'
                  ? Icons.table_chart
                  : lowerExt == 'pdf'
                      ? Icons.picture_as_pdf
                      : Icons.insert_drive_file,
              color: resolveColor('primary') ?? Colors.teal,
              size: 32,
            ),
            const SizedBox(height: 4),
            Text(
              extension.toUpperCase(),
              style: TextStyle(
                color: resolveColor('t2') ?? Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    // 4. Handle Local Preview (Image)
    if (localPath != null) {
      return kIsWeb
          ? Image.network(localPath, fit: BoxFit.cover)
          : Image.file(File(localPath), fit: BoxFit.cover);
    }

    // 5. Render Server Image
    return MiNetworkImage.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      imageUrl: s3Path,
    );
  }

  Widget _buildAddButton(BuildContext context) {
    var resolvedLabel = resolveParam(widget.label);
    var resolvedDescription = resolveParam(widget.description);
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          barrierColor: Colors.black.withOpacity(0.25),
          backgroundColor: Colors.transparent,
          builder: (popupContext) {
            return _buildBottomPopUp(context);
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (resolvedLabel != null)
                    Text(resolvedLabel,
                        style: TextStyle(
                            fontSize: 15,
                            color: resolveColor('t1'),
                            fontWeight: FontWeight.w500)),
                  if (resolvedDescription != null)
                    Text(resolvedDescription,
                        style: TextStyle(
                            fontSize: 14, color: resolveColor('t4'))),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.cloud_upload_outlined,
                size: 24, color: resolveColor('primary')),
            const SizedBox(width: 6),
            Text(
              "Upload",
              style: TextStyle(
                color: resolveColor('primary'),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaggingButton(BuildContext context) {
    if (getRawValue(widget.imageTaggingKey) == null) {
      return const SizedBox.shrink();
    }
    var resolvedImageTaggingKey = resolveParam(widget.imageTaggingKey);
    var resolvedImageTaggingLabel =
        resolveParam(widget.imageTaggingLabel) ?? "Add Tag";
    var resolvedImageTaggingTextFieldLabel =
        resolveParam(widget.imageTaggingTextFieldLabel) ?? "Tag";
    return InkWell(
      onTap: () async {
        var popData = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MiImagePickerTagPage(
              pageArgs: {
                "imageTaggingLabel": resolvedImageTaggingLabel,
                "imageTaggingTextFieldLabel":
                    resolvedImageTaggingTextFieldLabel,
                "tag": resolvedImageTaggingKey,
              },
            ),
          ),
        );
        if (popData?['TAG'] != null) {
          cubit?.updateData(
            key: getRawValue(widget.imageTaggingKey)!,
            value: popData['TAG'],
            widgetArgs: widgetArgs,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        child: Row(
          children: [
            Text(
              resolvedImageTaggingKey != null
                  ? "$resolvedImageTaggingTextFieldLabel: $resolvedImageTaggingKey"
                  : resolvedImageTaggingLabel,
              style: TextStyle(
                color: resolveColor('primary'),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.add, size: 22, color: resolveColor('primary')),
          ],
        ),
      ),
    );
  }

  Widget _buildMaxSizeLabel(BuildContext context) {
    return ImagePickerUtil.buildMaxSizeLabel(
      maxUploadSize: resolveParam(widget.maxUploadSize),
      resolveColor: resolveColor,
    );
  }

  Widget _buildBottomPopUp(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            (!kIsWeb)
                ? ListTile(
                    leading: Icon(Icons.camera_alt_outlined,
                        color: resolveColor('t1')),
                    title: Text('Camera (Photo)',
                        style:
                            TextStyle(fontSize: 17, color: resolveColor('t1'))),
                    onTap: () {
                      GoRouter.of(context).pop();
                      pickImage(context: context, source: ImageSource.camera);
                    },
                  )
                : const SizedBox.shrink(),
            (!kIsWeb)
                ? ListTile(
                    leading: Icon(Icons.videocam_outlined,
                        color: resolveColor('t1')),
                    title: Text('Camera (Video)',
                        style:
                            TextStyle(fontSize: 17, color: resolveColor('t1'))),
                    onTap: () {
                      GoRouter.of(context).pop();
                      pickImage(
                          context: context,
                          source: ImageSource.camera,
                          isVideo: true);
                    },
                  )
                : const SizedBox.shrink(),
            (!kIsWeb)
                ? const Divider(indent: 10, endIndent: 10, thickness: 1.5)
                : const SizedBox.shrink(),
            ListTile(
              leading: Icon(Icons.add_photo_alternate_outlined,
                  color: resolveColor('t1')),
              title: Text('Gallery',
                  style:
                      TextStyle(fontSize: 17, color: resolveColor('t1'))),
              onTap: () {
                GoRouter.of(context).pop();
                pickImage(context: context, source: ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class VideoThumbnailWidget extends StatefulWidget {
  final String path;
  final bool isLocal;

  const VideoThumbnailWidget(
      {super.key, required this.path, required this.isLocal});

  @override
  State<VideoThumbnailWidget> createState() => _VideoThumbnailWidgetState();
}

class _VideoThumbnailWidgetState extends State<VideoThumbnailWidget> {
  Uint8List? _thumbnailBytes;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateThumbnail();
  }

  Future<void> _generateThumbnail() async {
    try {
      if (kIsWeb) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      // Skip Remote URLs (S3) to prevent "setDataSource failed" crashes
      if (!widget.isLocal) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final uint8list = await VideoThumbnail.thumbnailData(
        video: widget.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 200,
        quality: 50,
        timeMs: 1000,
      );

      if (mounted) {
        setState(() {
          _thumbnailBytes = uint8list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error generating thumbnail: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_thumbnailBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(
            _thumbnailBytes!,
            fit: BoxFit.cover,
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      );
    }

    // Fallback if thumbnail fails (or if S3 video where we skipped generation)
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam, size: 30, color: Colors.grey),
            const SizedBox(height: 4),
            const Text("VIDEO",
                style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

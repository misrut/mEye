import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/utils/ImageUploadUtil.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:mime/mime.dart';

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

class _MiImagePickerState extends MiState<MiImagePicker> {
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

  Future<void> processImagePickerResult({
    required BuildContext context,
    required dynamic imagePickerResult,
  }) async {
    try {
      if (imagePickerResult is XFile) {
        imagePickerResult = [imagePickerResult];
      }
      if (imagePickerResult == null || imagePickerResult is! List) {
        return;
      }

      List updatedImageMaps = imageMaps.toList();
      List imagesToUpload = [];
      var resolvedMaxUploadSize = resolveParam(widget.maxUploadSize);

      for (var xFile in imagePickerResult) {
        if (resolvedMaxUploadSize != null) {
          double sizeInKb = await (xFile as XFile).length() / 1024;
          if (sizeInKb > resolvedMaxUploadSize) {
            Future.delayed(const Duration(milliseconds: 200)).then((value) {
              MiSnackBar.showErrorSnackBar(
                cubit: cubit!,
                message: 'File exceeds max upload size!',
              );
            });
            continue;
          }
        }
        imagesToUpload.add(xFile);
        updatedImageMaps.add(ImageUploadUtil.getImageMapFromXFile(xFile));
      }

      if (imagesToUpload.isNotEmpty && context.mounted) {
        if (!resolvedAllowMultiple) {
          updatedImageMaps = [updatedImageMaps.last];
        }
        setState(() {
          imageMaps = updatedImageMaps;
        });

        // Compress images to WebP
        for (int i = 0; i < imagesToUpload.length; i++) {
          final xFile = imagesToUpload[i];
          final originalFile = File(xFile.path);
          final webpPath =
              '${originalFile.parent.path}/${DateTime.now().millisecondsSinceEpoch}.webp';

          try {
            final webpFile = await FlutterImageCompress.compressAndGetFile(
              originalFile.path,
              webpPath,
              quality: 65,
              format: CompressFormat.webp,
              minWidth: 500,
              minHeight: 800,
              inSampleSize: 2,
            );

            if (webpFile != null) {
              imagesToUpload[i] = XFile(webpFile.path);
              debugPrint("Compressed image saved: ${webpFile.path}");
            } else {
              debugPrint("Compression failed, using original: ${originalFile.path}");
            }
          } catch (e) {
            debugPrint("Compression error: $e");
          }
        }
      }

      List uploadedImageMaps = await ImageUploadUtil.uploadLocalImages(
        imagesToUpload: imagesToUpload,
        folderPath: resolveParam(widget.folderPath) ?? '',
        fileName: resolveParam(widget.fileName),
        signedUrlApi: resolveParam(widget.signedUrlApi)!,
        public: resolveParam(widget.public) ?? false,
        cubit: cubit!,
        widgetArgs: widgetArgs,
      );

      updatedImageMaps.removeWhere((e) => e['state'] == 'uploading');
      for (int i = 0; i < uploadedImageMaps.length; i++) {
        uploadedImageMaps[i]['state'] = 'uploaded';
        updatedImageMaps.add(uploadedImageMaps[i]);
      }

      updateImagePath(updatedImageMaps);
      setState(() {
        imageMaps = updatedImageMaps;
      });
    } catch (e) {
      if (cubit?.context.mounted ?? false) {
        Future.delayed(const Duration(milliseconds: 200)).then((value) {
          MiSnackBar.showErrorSnackBar(
            cubit: cubit!,
            message: 'Upload failed, please try again!',
          );
        });
      }
    }
  }

  void updateImagePath(dynamic imageMaps, {bool includeNotUploaded = false}) {
    dynamic updatedImagePath;
    for (var imageMap in imageMaps) {
      if (includeNotUploaded || (imageMap['state'] == 'uploaded')) {
        if (resolvedAllowMultiple) {
          updatedImagePath ??= [];
          updatedImagePath.add(imageMap['s3Path']);
        } else {
          updatedImagePath = imageMap['s3Path'];
        }
      }
    }
    cubit?.updateData(
      key: getRawValue(widget.imagePath)!,
      value: updatedImagePath,
      widgetArgs: widgetArgs,
    );
  }

  Future<void> pickImage({
    required BuildContext context,
    required ImageSource source,
  }) async {
    final ImagePicker picker = ImagePicker();
    dynamic imagePickerResult;
    int? imageQuality;
    double? maxHeight;
    double? maxWidth;

    if (resolveParam(widget.maxUploadSize) == null) {
      imageQuality = 100;
      maxHeight = 1000;
      maxWidth = 1000;
    }

    if (source == ImageSource.camera) {
      imagePickerResult = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        maxHeight: maxHeight,
        maxWidth: maxWidth,
      );
    } else {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: resolveParam(widget.allowedExtensions)?.cast<String>() ??
            ['jpg', 'png', 'jpeg', 'webp'],
        allowMultiple: resolvedAllowMultiple,
      );
      imagePickerResult = result?.xFiles ?? [];
    }

    if (imagePickerResult != null) {
      List<XFile> files = imagePickerResult is XFile ? [imagePickerResult] : List<XFile>.from(imagePickerResult);
      List<XFile> editedFiles = [];
      for (var file in files) {
        Uint8List data = await file.readAsBytes();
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
          // Save edited image to temp file
          final tempDir = Directory.systemTemp;
          final tempFile = await File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg').create();
          await tempFile.writeAsBytes(editedImageBytes);
          editedFiles.add(XFile(tempFile.path));
        } else {
          // If user cancels editing, use original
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

    if (context.mounted) {
      processImagePickerResult(
        context: context,
        imagePickerResult: imagePickerResult,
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
    if (!['png', 'jpg', 'jpeg', 'webp'].contains(imageMap['extension'])) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          imageMap['extension'].toUpperCase(),
          style: TextStyle(
            color: resolveColor('t2'),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    if (imageMap['localPath'] != null) {
      return kIsWeb
          ? Image.network(imageMap['localPath'], fit: BoxFit.cover)
          : Image.file(File(imageMap['localPath']), fit: BoxFit.cover);
    }

    return MiNetworkImage.internal(
      cubit: cubit,
      widgetArgs: widgetArgs,
      imageUrl: imageMap['s3Path'],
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
        ),)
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
        ),)
      );
  }

  Widget _buildMaxSizeLabel(BuildContext context) {
    var resolvedMaxUploadSize = resolveParam(widget.maxUploadSize);
    if (resolvedMaxUploadSize != null) {
      String label = 'Maximum upload size: ';
      RegExp regex = RegExp(r'([.]*0)(?!.*\d)');
      if (resolvedMaxUploadSize >= 1024) {
        String sizeStr = (resolvedMaxUploadSize / 1024)
            .toStringAsFixed(1)
            .replaceAll(regex, '');
        label += '$sizeStr MB';
      } else {
        String sizeStr =
            resolvedMaxUploadSize.toStringAsFixed(1).replaceAll(regex, '');
        label += '$sizeStr KB';
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: resolveColor('t3'),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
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
                    title: Text('Camera',
                        style:
                            TextStyle(fontSize: 17, color: resolveColor('t1'))),
                    onTap: () async {
                      await pickImage(
                          context: context, source: ImageSource.camera);
                      if (context.mounted) GoRouter.of(context).pop();
                    },
                  )
                : const SizedBox.shrink(),
            (!kIsWeb)
                ? const Divider(indent: 10, endIndent: 10, thickness: 1.5)
                : const SizedBox.shrink(),
            ListTile(
              leading:
                  Icon(Icons.add_photo_alternate_outlined, color: resolveColor('t1')),
              title: Text('Gallery',
                  style:
                      TextStyle(fontSize: 17, color: resolveColor('t1'))),
              onTap: () async {
                await pickImage(context: context, source: ImageSource.gallery);
                if (context.mounted) GoRouter.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

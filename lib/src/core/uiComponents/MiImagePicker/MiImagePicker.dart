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
        // Validate max upload size
        if (resolvedMaxUploadSize != null) {
          double sizeInKb = await (xFile as XFile).length() / 1024;
          if (sizeInKb > resolvedMaxUploadSize) {
            String errorMessage = 'File exceeds max upload size!';
            Future.delayed(const Duration(milliseconds: 200)).then((value) {
              MiSnackBar.showErrorSnackBar(
                cubit: cubit!,
                message: errorMessage,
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
        // Upload images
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
        // Update imagePath
        updateImagePath(updatedImageMaps);
        setState(() {
          imageMaps = updatedImageMaps;
        });
      }
    } catch (e) {
      if (cubit?.context.mounted ?? false) {
        String errorMessage = 'Upload failed, please try again!';
        Future.delayed(const Duration(milliseconds: 200)).then((value) {
          MiSnackBar.showErrorSnackBar(
            cubit: cubit!,
            message: errorMessage,
          );
        });
      }
      List updatedImageMaps = imageMaps.toList();
      for (int i = 0; i < updatedImageMaps.length; i++) {
        if (updatedImageMaps[i]['state'] != 'uploaded') {
          updatedImageMaps.removeAt(i);
        }
      }
      setState(() {
        imageMaps = updatedImageMaps;
      });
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
        allowedExtensions:
            resolveParam(widget.allowedExtensions)?.cast<String>() ??
                ['jpg', 'png', 'jpeg'],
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

  String? get singleImagePath => resolveParam(widget.imagePath) as String?;
  List<String> get multipleImagePaths =>
      (resolveParam(widget.imagePath) ?? []).cast<String>();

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
            child: Center(
              child: SizedBox(
                // height: 200,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    _buildAddButton(context),
                    _buildTaggingButton(context),
                    _buildMaxSizeLabel(context),
                    const SizedBox(height: 12),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 16,
                      spacing: 16,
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
                    (imageMaps.isNotEmpty)
                        ? const SizedBox(height: 24)
                        : const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color getPreviewColorByExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return Colors.red;
      case 'csv':
        return Colors.blue;
      case 'xlsx':
        return Colors.green;
      default:
        return Colors.grey[800]!;
    }
  }

  Widget buildImage(Map imageMap) {
    if (!['png', 'jpg', 'jpeg'].contains(imageMap['extension'])) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: getPreviewColorByExtension(imageMap['extension']),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                imageMap['extension'].toString().toUpperCase(),
                style: TextStyle(
                  color: resolveColor('t2'),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                imageMap['name'],
                style: TextStyle(
                  color: resolveColor('t1'),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (imageMap['localPath'] != null) {
      if (!kIsWeb) {
        return Image.file(
          File(
            imageMap['localPath'],
          ),
          fit: BoxFit.cover,
        );
      } else {
        return Image.network(
          imageMap['localPath'],
          fit: BoxFit.cover,
        );
      }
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
        // pickImageFromGallery();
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
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (resolvedLabel != null)
                        Text(
                          resolvedLabel,
                          style: TextStyle(
                            color: resolveColor('t1'),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      if (resolvedDescription != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            resolvedDescription,
                            style: TextStyle(
                              color: resolveColor('t4'),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 24,
                      color: resolveColor('primary'),
                    ),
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
              ],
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
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (resolvedImageTaggingKey != null) ...[
                  Text(
                    "$resolvedImageTaggingTextFieldLabel: $resolvedImageTaggingKey",
                    style: TextStyle(
                      color: resolveColor('t1'),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.edit,
                    size: 20,
                    color: resolveColor('primary'),
                  ),
                ] else ...[
                  Text(
                    resolvedImageTaggingLabel,
                    style: TextStyle(
                      color: resolveColor('primary'),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      // decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.add,
                    size: 22,
                    color: resolveColor('primary'),
                  ),
                ]
              ],
            ),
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
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: resolveColor('t3'),
            fontWeight: FontWeight.w400,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildBottomPopUp(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            (!kIsWeb)
                ? ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.camera_alt_outlined,
                        color: resolveColor('t1')),
                    title: Text(
                      'Camera',
                      style: TextStyle(fontSize: 17, color: resolveColor('t1')),
                    ),
                    onTap: () async {
                      await pickImage(
                        context: context,
                        source: ImageSource.camera,
                      );
                      if (context.mounted) GoRouter.of(context).pop();
                    },
                  )
                : const SizedBox.shrink(),
            (!kIsWeb)
                ? const Divider(
                    indent: 10,
                    endIndent: 10,
                    height: 8,
                    thickness: 1.5,
                  )
                : const SizedBox.shrink(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.add_photo_alternate_outlined,
                  color: resolveColor('t1')),
              title: Text(
                'Gallery',
                style: TextStyle(fontSize: 17, color: resolveColor('t1')),
              ),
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

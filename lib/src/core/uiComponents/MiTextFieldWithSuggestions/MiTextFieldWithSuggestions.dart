import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiRow/MiRow.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidget.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';
import 'package:misrut_core/src/core/utils/ImageUploadUtil.dart';
import 'package:misrut_core/src/core/utils/ImagePickerUtil.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';
import 'dart:io';
import 'dart:typed_data';

class MiTextFieldWithSuggestions extends MiStatelessWidget {
  final Param<List, List> suggestions = const Param('suggestions');
  final Param<Widget, Widget> micButton =
      const Param('micButton', requiresBuild: true);
  final Param<String, String> textFieldValue = const Param('textFieldValue');
  final Param<String, String> label = const Param('label');
  final Param<dynamic, dynamic> action = const Param('action');

  // Image upload configuration
  final Param<Map, Map> cameraConfig = const Param("cameraConfig");

  static const String componentName = 'textFieldWithSuggestions';

  @override
  String get getComponentName => componentName;

  const MiTextFieldWithSuggestions({
    super.key,
    required super.componentConfig,
  });

  MiTextFieldWithSuggestions.internal({
    super.key,
    MiCubit? cubit,
    Map? widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? suggestions,
    Widget? micButton,
    String? textFieldValue,
    String? label,
    dynamic action,
    // Image upload parameters
    Map? cameraConfig,
  }) : super(
            componentConfig: ComponentConfig(
          cubit: cubit,
          widgetArgs: widgetArgs,
          config: {
            "color": color,
            "width": width,
            "height": height,
            "padding": padding,
            "margin": margin,
            "alignment": alignment,
            "suggestions": suggestions,
            "micButton": micButton,
            "textFieldValue": textFieldValue,
            "label": label,
            "action": action,
            "cameraConfig": cameraConfig,
          },
        ));

  const MiTextFieldWithSuggestions.builder(ComponentConfig componentConfig,
      {super.key})
      : super(componentConfig: componentConfig);

  Widget _buildMessageSend(BuildContext context) {
    var micButton = resolveParam(this.micButton);
    String currentText = resolveParam(textFieldValue) ?? "";
    bool isTextEmpty = currentText.isEmpty;
    var resolvedLabel = resolveParam(label) ?? 'Ask me anything, search!';

    // Calculate button conditions
    bool hasText = !isTextEmpty;
    bool canSend = hasText; // Only show send button when text is typed
    bool showMic = isTextEmpty && micButton != null;

    return Row(
      children: [
        // Text field with decoration, expands to fill available space
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: CustomTheme.cardShadow,
                  blurRadius: 15,
                  offset: const Offset(4, 4),
                ),
              ],
              color: resolveColor('white'),
              borderRadius: BorderRadius.circular(8),
            ),
            child: MiTextFormField.internal(
              cubit: cubit,
              widgetArgs: widgetArgs,
              borderRadius: 8,
              fillColor: 'white',
              value: getRawValue(textFieldValue),
              label: resolvedLabel,
              labelBehavior: 'hide',
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Camera button - ALWAYS show if cameraConfig is provided (no other condition)
        if (resolveParam(cameraConfig) != null) ...[
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                barrierColor: Colors.black.withOpacity(0.25),
                backgroundColor: Colors.transparent,
                builder: (popupContext) {
                  return ImagePickerUtil.buildBottomPopUp(
                    context: context,
                    resolveColor: resolveColor,
                    pickImage: pickImage,
                  );
                },
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: resolveColor('secondary50'),
                shape: BoxShape.circle,
              ),
              height: 44,
              width: 44,
              alignment: Alignment.center,
              child: Icon(
                Icons.camera_alt,
                color: resolveColor('t2'),
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],

        // Mic button - ONLY show when text field is EMPTY
        if (showMic) ...[
          Container(
            decoration: BoxDecoration(
              color: resolveColor('secondary'),
              shape: BoxShape.circle,
            ),
            height: 44,
            width: 44,
            alignment: Alignment.center,
            child: micButton,
          ),
          const SizedBox(width: 6),
        ],

        // Send button - Show ONLY when text is typed (not when only images exist)
        if (canSend)
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              cubit?.invokeAction(
                action: resolveParam(action),
                widgetArgs: widgetArgs,
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: resolveColor('secondary50'),
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              height: 44,
              width: 44,
              child: Icon(
                Icons.send,
                color: resolveColor('t2'),
                size: 20,
              ),
            ),
          ),
      ],
    );
  }

  // Image upload methods
  String get imageStorageKey {
    var config = resolveParam(cameraConfig) ?? {};
    String key = config['uploadedImagesPath'] ?? '_UPLOADED_IMAGES';
    // Ensure key has ${} prefix for proper cubit storage
    if (!key.startsWith('\$')) {
      key = '\${$key}';
    }
    return key;
  }

  List get imageMaps {
    var images = cubit?.getData(key: imageStorageKey, widgetArgs: widgetArgs);
    List currentImageMaps = images is List ? images : [];

    // Initialize from imagePath if storage is empty and imagePath exists
    if (currentImageMaps.isEmpty) {
      var config = resolveParam(cameraConfig) ?? {};
      var imagePath = config['imagePath'];
      if (imagePath != null) {
        var resolvedImagePath = resolve(imagePath);
        List initializedImageMaps = [];
        if (resolvedImagePath is List) {
          for (var path in resolvedImagePath) {
            if (path is String) {
              initializedImageMaps
                  .add(ImageUploadUtil.getImageMapFromPath(path));
            }
          }
        } else if (resolvedImagePath is String) {
          initializedImageMaps
              .add(ImageUploadUtil.getImageMapFromPath(resolvedImagePath));
        }
        if (initializedImageMaps.isNotEmpty) {
          cubit?.updateData(
            key: imageStorageKey,
            value: initializedImageMaps,
            widgetArgs: widgetArgs,
          );
          return initializedImageMaps;
        }
      }
    }

    return currentImageMaps;
  }

  Future<void> pickImage({
    required BuildContext context,
    required ImageSource source,
  }) async {
    var config = resolveParam(cameraConfig) ?? {};

    // First, pick images using ImagePicker
    final ImagePicker picker = ImagePicker();
    dynamic imagePickerResult;
    int? imageQuality;
    double? maxHeight;
    double? maxWidth;

    if (config['maxUploadSize'] == null) {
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
        allowedExtensions: config['allowedExtensions']?.cast<String>() ??
            ['jpg', 'png', 'jpeg', 'webp'],
        allowMultiple: config['allowMultiple'] ?? true,
      );
      imagePickerResult = result?.xFiles ?? [];
    }

    if (imagePickerResult == null) return;

    // Convert to list of XFile
    List<XFile> files = imagePickerResult is XFile
        ? [imagePickerResult]
        : List<XFile>.from(imagePickerResult);

    // Edit each image using ProImageEditor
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
        final tempDir = Directory.systemTemp;
        final tempFile = await File(
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg',
        ).create();
        await tempFile.writeAsBytes(editedImageBytes);
        editedFiles.add(XFile(tempFile.path));
      } else {
        editedFiles.add(file);
      }
    }

    // Process the edited files
    if (context.mounted) {
      await processImagePickerResult(
        context: context,
        imagePickerResult: editedFiles,
      );
    }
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
      List updatedImageMaps = List.from(imageMaps);
      List imagesToUpload = [];
      var config = resolveParam(cameraConfig) ?? {};
      var resolvedMaxUploadSize = config['maxUploadSize']?.toDouble();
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
        var imageMap = ImageUploadUtil.getImageMapFromXFile(xFile);
        updatedImageMaps.add(imageMap);
      }
      if (imagesToUpload.isNotEmpty && context.mounted) {
        if (!(config['allowMultiple'] ?? true)) {
          updatedImageMaps = [updatedImageMaps.last];
        }
        cubit?.updateData(
          key: imageStorageKey,
          value: updatedImageMaps,
          widgetArgs: widgetArgs,
        );
        // Upload images
        List uploadedImageMaps = await ImageUploadUtil.uploadLocalImages(
          imagesToUpload: imagesToUpload,
          folderPath: config['folderPath'] ?? '',
          fileName: config['fileName'],
          signedUrlApi: config['signedUrlApi']!,
          public: config['public'] ?? false,
          cubit: cubit!,
          widgetArgs: widgetArgs,
        );
        updatedImageMaps.removeWhere((e) => e['state'] == 'uploading');
        for (int i = 0; i < uploadedImageMaps.length; i++) {
          uploadedImageMaps[i]['state'] = 'uploaded';
          updatedImageMaps.add(uploadedImageMaps[i]);
        }
        // Update imagePath
        cubit?.updateData(
          key: imageStorageKey,
          value: updatedImageMaps,
          widgetArgs: widgetArgs,
        );
        // Update imagePath if configured
        updateImagePath(updatedImageMaps);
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
      List updatedImageMaps = List.from(imageMaps);
      for (int i = updatedImageMaps.length - 1; i >= 0; i--) {
        if (updatedImageMaps[i]['state'] != 'uploaded') {
          updatedImageMaps.removeAt(i);
        }
      }
      cubit?.updateData(
        key: imageStorageKey,
        value: updatedImageMaps,
        widgetArgs: widgetArgs,
      );
    }
  }

  void removeImage(int index) {
    List updatedImageMaps = List.from(imageMaps);
    updatedImageMaps.removeAt(index);
    cubit?.updateData(
      key: imageStorageKey,
      value: updatedImageMaps,
      widgetArgs: widgetArgs,
    );
    updateImagePath(updatedImageMaps, includeNotUploaded: true);
  }

  void updateImagePath(dynamic imageMaps, {bool includeNotUploaded = false}) {
    var config = resolveParam(cameraConfig) ?? {};
    var imagePath = config['imagePath'];
    if (imagePath == null) return;

    // imagePath should be a string key (raw value from config, not resolved)
    String? imagePathKey;
    if (imagePath is String) {
      imagePathKey = imagePath;
    } else {
      // If it's not a string, try to convert it
      imagePathKey = imagePath.toString();
    }

    if (imagePathKey.isEmpty) return;

    // Ensure key has ${} prefix for proper cubit storage
    if (!imagePathKey.startsWith('\$')) {
      imagePathKey = '\${$imagePathKey}';
    }

    ImagePickerUtil.updateImagePath(
      imageMaps: imageMaps,
      allowMultiple: config['allowMultiple'] ?? true,
      cubit: cubit,
      imagePathKey: imagePathKey,
      widgetArgs: widgetArgs,
      includeNotUploaded: includeNotUploaded,
    );
  }

  Widget _buildUploadedImages() {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: imageMaps.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Stack(
            children: [
              Container(
                height: 80,
                width: 80,
                clipBehavior: Clip.antiAliasWithSaveLayer,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ImagePickerUtil.buildImage(
                  imageMaps[index],
                  cubit: cubit,
                  widgetArgs: widgetArgs,
                  resolveColor: resolveColor,
                ),
              ),
              if (imageMaps[index]['state'] == 'uploading')
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.4),
                    child: Center(
                      child: SpinKitCircle(color: resolveColor('white')),
                    ),
                  ),
                ),
              Positioned(
                right: -4,
                top: -4,
                child: GestureDetector(
                  onTap: () => removeImage(index),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: resolveColor('white'),
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(Icons.close, size: 16, color: resolveColor('red')),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: cubit?.stream,
      builder: (context, snapshot) {
        var resolvedSuggestions = resolveParam(suggestions);
        List currentImageMaps = imageMaps;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Display uploaded images
            if (currentImageMaps.isNotEmpty) _buildUploadedImages(),
            if (currentImageMaps.isNotEmpty) const SizedBox(height: 12),

            _buildMessageSend(context),
            const SizedBox(height: 22),
            if (resolvedSuggestions != null)
              MiRow.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                alignment: "center",
                spacing: 12,
                runSpacing: 12,
                wrap: true,
                mainAxisAlignment: "center",
                children: [
                  for (var suggestion in resolvedSuggestions)
                    GestureDetector(
                      onTap: () {
                        var action = suggestion['action'];
                        cubit?.invokeAction(
                          action: resolve(action),
                          widgetArgs: widgetArgs,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: Colors.pink,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: MiText.builder(
                          ComponentConfig(
                            cubit: cubit,
                            widgetArgs: widgetArgs,
                            config: {
                              "text": suggestion['label'],
                              "style": "labelLarge",
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              )
          ],
        );
      },
    );
  }
}

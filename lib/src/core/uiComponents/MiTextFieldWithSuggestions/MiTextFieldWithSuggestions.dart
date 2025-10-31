import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';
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

class MiTextFieldWithSuggestions extends MiStatelessWidget {
  final Param<List, List> suggestions = const Param('suggestions');
  final Param<Widget, Widget> micButton =
      const Param('micButton', requiresBuild: true);
  final Param<String, String> textFieldValue = const Param('textFieldValue');
  final Param<String, String> label = const Param('label');
  final Param<dynamic, dynamic> action = const Param('action');

  // Image upload configuration
  final Param<Map, Map> cameraConfig = const Param("cameraConfig");

  static String get componentName => 'textFieldWithSuggestions';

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
              color: resolveColor('accent'),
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
                color: resolveColor('accent'),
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
    print('🔑 DEBUG: Resolved imageStorageKey = $key');
    return key;
  }

  List get imageMaps {
    print('🔍 DEBUG: imageMaps getter called');
    print('🔍 DEBUG: imageStorageKey = $imageStorageKey');
    print('🔍 DEBUG: cubit = $cubit');
    print('🔍 DEBUG: widgetArgs = $widgetArgs');

    // Try to get data directly from cubit state
    if (cubit != null) {
      print('🔍 DEBUG: cubit.state.data = ${cubit!.state.data}');
      print('🔍 DEBUG: Looking for key "$imageStorageKey" in cubit state');
      var directData = cubit!.state.data[imageStorageKey];
      print('🔍 DEBUG: Direct data from state = $directData');
    }

    var images = cubit?.getData(key: imageStorageKey, widgetArgs: widgetArgs);
    print('🔍 DEBUG: images from cubit.getData() = $images');
    print('🔍 DEBUG: images is List = ${images is List}');
    print(
        '🔍 DEBUG: images length = ${images is List ? images.length : 'N/A'}');
    return images is List ? images : [];
  }

  Future<void> pickImage(
      {required BuildContext context, required ImageSource source}) async {
    var config = resolveParam(cameraConfig) ?? {};
    await ImagePickerUtil.pickImage(
      context: context,
      source: source,
      allowMultiple: config['allowMultiple'] ?? true,
      allowedExtensions: config['allowedExtensions']?.cast<String>(),
      maxUploadSize: config['maxUploadSize']?.toDouble(),
      processImagePickerResult: processImagePickerResult,
    );
  }

  Future<void> processImagePickerResult({
    required BuildContext context,
    required dynamic imagePickerResult,
  }) async {
    print('🚀 DEBUG: processImagePickerResult called');
    print('🚀 DEBUG: imagePickerResult = $imagePickerResult');
    print(
        '🚀 DEBUG: imagePickerResult type = ${imagePickerResult.runtimeType}');
    try {
      if (imagePickerResult is XFile) {
        imagePickerResult = [imagePickerResult];
        print('🚀 DEBUG: Converted single XFile to list');
      }
      if (imagePickerResult == null || imagePickerResult is! List) {
        print('🚀 DEBUG: No valid images to process, returning');
        return;
      }
      print('🚀 DEBUG: Processing ${imagePickerResult.length} images');
      List updatedImageMaps = List.from(imageMaps);
      print(
          '🚀 DEBUG: Current imageMaps before processing = $updatedImageMaps');
      List imagesToUpload = [];
      var config = resolveParam(cameraConfig) ?? {};
      print('🚀 DEBUG: cameraConfig = $config');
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
        print('🚀 DEBUG: Added imageMap = $imageMap');
      }
      print('🚀 DEBUG: imagesToUpload.length = ${imagesToUpload.length}');
      print('🚀 DEBUG: updatedImageMaps before upload = $updatedImageMaps');
      if (imagesToUpload.isNotEmpty && context.mounted) {
        if (!(config['allowMultiple'] ?? true)) {
          updatedImageMaps = [updatedImageMaps.last];
          print(
              '🚀 DEBUG: Single image mode, updatedImageMaps = $updatedImageMaps');
        }
        print(
            '🚀 DEBUG: Storing initial imageMaps with key = $imageStorageKey');
        print('🚀 DEBUG: Storing value = $updatedImageMaps');
        cubit?.updateData(
          key: imageStorageKey,
          value: updatedImageMaps,
          widgetArgs: widgetArgs,
        );
        print('🚀 DEBUG: Initial storage completed, checking cubit state...');
        if (cubit != null) {
          print(
              '🚀 DEBUG: cubit.state.data after initial storage = ${cubit!.state.data}');
        }
        // Upload images
        print('🚀 DEBUG: Starting upload to S3...');
        List uploadedImageMaps = await ImageUploadUtil.uploadLocalImages(
          imagesToUpload: imagesToUpload,
          folderPath: config['folderPath'] ?? '',
          fileName: config['fileName'],
          signedUrlApi: config['signedUrlApi']!,
          public: config['public'] ?? false,
          cubit: cubit!,
          widgetArgs: widgetArgs,
        );
        print(
            '🚀 DEBUG: Upload completed, uploadedImageMaps = $uploadedImageMaps');
        updatedImageMaps.removeWhere((e) => e['state'] == 'uploading');
        print('🚀 DEBUG: After removing uploading items = $updatedImageMaps');
        for (int i = 0; i < uploadedImageMaps.length; i++) {
          uploadedImageMaps[i]['state'] = 'uploaded';
          updatedImageMaps.add(uploadedImageMaps[i]);
        }
        print('🚀 DEBUG: Final updatedImageMaps = $updatedImageMaps');
        // Update imagePath
        print('🚀 DEBUG: Storing final imageMaps with key = $imageStorageKey');
        print('🚀 DEBUG: Final value to store = $updatedImageMaps');
        cubit?.updateData(
          key: imageStorageKey,
          value: updatedImageMaps,
          widgetArgs: widgetArgs,
        );
        print('🚀 DEBUG: Final storage completed, checking cubit state...');
        if (cubit != null) {
          print(
              '🚀 DEBUG: cubit.state.data after final storage = ${cubit!.state.data}');
        }
        print('🚀 DEBUG: Image storage completed!');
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
  }

  Widget _buildUploadedImages() {
    print('🖼️ DEBUG: _buildUploadedImages called');
    print('🖼️ DEBUG: imageMaps.length = ${imageMaps.length}');
    print('🖼️ DEBUG: imageMaps = $imageMaps');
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
        print('🔄 DEBUG: StreamBuilder rebuild triggered');
        print('🔄 DEBUG: snapshot.hasData = ${snapshot.hasData}');
        print('🔄 DEBUG: snapshot.data = ${snapshot.data}');
        var resolvedSuggestions = resolveParam(suggestions);
        List currentImageMaps = imageMaps;
        print('🔄 DEBUG: currentImageMaps in buildWidget = $currentImageMaps');
        print('🔄 DEBUG: currentImageMaps.length = ${currentImageMaps.length}');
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

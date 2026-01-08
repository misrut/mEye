import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiIcon/MiIcon.dart';
import 'package:misrut_core/src/core/uiComponents/MiText/MiText.dart';
import 'package:misrut_core/src/core/uiComponents/MiTextFormField/MiTextFormField.dart';
import 'package:misrut_core/src/core/uiComponents/PageLayout/PageLayout.dart';
import 'package:misrut_core/src/core/utils/ImageUploadUtil.dart';
import 'package:misrut_core/src/core/utils/ImagePickerUtil.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';
import 'package:misrut_core/src/features/slivers/MiSliverAppBar/MiSliverAppBar.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';
import 'package:misrut_core/src/theme/theme.dart';
import 'dart:io';
import 'dart:typed_data';

class ChatPageLayout extends PageLayout {
  final Param<Widget, Map> header = const Param('header', requiresBuild: true);
  final Param<Map, Map> progressBarConfig = const Param('progressBarConfig');
  final Param<Widget, Map> sidebar =
      const Param('sidebar', requiresBuild: true);
  final Param<Widget, Map> micButton =
      const Param('micButton', requiresBuild: true);
  final Param<Map, Map> cameraConfig = const Param("cameraConfig");

  @override
  Param<Color, String> get bgColor =>
      const Param('bgColor', defaultValue: "white");

  static const String componentName = 'chatPageLayout';
  static const String typeValue = 'chat';

  @override
  String get getComponentName => componentName;

  const ChatPageLayout({
    super.key,
    required super.componentConfig,
  });

  const ChatPageLayout.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  // @override
  // bool get listenToStateChanges => false;

  @override
  List<double> get visualBreakpoints => [600, 768];

  @override
  double getPageBodyWidth(double maxWidth) {
    double pageBodyWidth = maxWidth;
    for (int i = visualBreakpoints.length - 1; i >= 0; i--) {
      double breakpoint = visualBreakpoints[i];
      if (maxWidth > breakpoint) {
        pageBodyWidth = breakpoint;
        break;
      }
    }
    return pageBodyWidth;
  }

  // Image upload methods
  String get imageStorageKey {
    var config = resolveParam(cameraConfig) ?? {};
    String key = config['uploadedImagesPath'] ?? 'CHAT_UPLOADED_IMAGES';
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
        padding: const EdgeInsets.symmetric(horizontal: 19),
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

  // @override
  // Widget responsiveWrapper(BuildContext context, Widget page) {
  //   var resolvedSidebar = resolveParam(sidebar);
  //   if (resolvedSidebar == null) {
  //     return page;
  //   }
  //   return ResponsiveBuilder(
  //     builder: (context, constraints, layout) {
  //       if (layout == LayoutType.compact || layout == LayoutType.medium) {
  //         return page;
  //       } else {
  //         return Row(
  //           children: [
  //             resolvedSidebar,
  //             Flexible(
  //               child: page,
  //             ),
  //           ],
  //         );
  //       }
  //     },
  //   );
  // }

  @override
  Widget responsiveWrapper(BuildContext context, Widget page) {
    var header = resolveParam(this.header);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: CustomPaint(
            painter: SoftGradientPainter(),
            child: Column(
              children: [
                if (header is! MiSliverAppBar && header != null) header,
                Flexible(
                  child: page,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget buildSidebar2(BuildContext context) {
  //   // var resolvedImageUrl = resolveParam(imageUrl);
  //   // var resolvedTitle = resolveParam(title);
  //   // var resolvedTiles = resolveParam(tiles);
  //   // var resolvedButtons = resolveParam(buttons);
  //   // var resolvedBottomTile = resolveParam(bottomTile);
  //   // var resolvedFooter = resolveParam(footer);
  //   var resolvedImageUrl = null;
  //   var resolvedTitle = "Test Title";
  //   var resolvedTiles = resolveComponent(
  //       resolve(componentConfig.config?['sidebar2']?['tiles']));
  //   var resolvedButtons =
  //       resolve(componentConfig.config?['sidebar2']?['buttons']);
  //   var resolvedBottomTile = null;
  //   var resolvedFooter = null;
  //   return Container(
  //     color: resolveColor('primary98'),
  //     width: 344,
  //     height: MediaQuery.of(context).size.height,
  //     padding: const EdgeInsets.all(16),
  //     child: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 20),
  //               resolvedImageUrl == null
  //                   ? const SizedBox.shrink()
  //                   : SizedBox(
  //                       height: 52,
  //                       width: 52,
  //                       child: MiNetworkImage.internal(
  //                         imageUrl: resolvedImageUrl,
  //                       ),
  //                     ),
  //               const Spacer(),
  //               GestureDetector(
  //                 onTap: () {},
  //                 child: MiButton.internal(
  //                   cubit: cubit,
  //                   widgetArgs: widgetArgs,
  //                   icon: "material-symbols:left-panel-open-rounded",
  //                   type: "text",
  //                   color: "primary",
  //                 ),
  //               ),
  //             ],
  //           ),
  //           if (resolvedTiles is Widget) resolvedTiles
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget buildSidebar(BuildContext context) {
  //   // var resolvedImageUrl = resolveParam(imageUrl);
  //   // var resolvedTitle = resolveParam(title);
  //   // var resolvedTiles = resolveParam(tiles);
  //   // var resolvedButtons = resolveParam(buttons);
  //   // var resolvedBottomTile = resolveParam(bottomTile);
  //   // var resolvedFooter = resolveParam(footer);
  //   var resolvedImageUrl = null;
  //   var resolvedTitle = "Test Title";
  //   var resolvedTiles =
  //       resolveComponent(resolve(componentConfig.config?['sidebar']?['tiles']));
  //   var resolvedButtons =
  //       resolve(componentConfig.config?['sidebar']?['buttons']);
  //   var resolvedBottomTile = null;
  //   var resolvedFooter = null;
  //   return Container(
  //     color: resolveColor('primary98'),
  //     width: 344,
  //     height: MediaQuery.of(context).size.height,
  //     padding: const EdgeInsets.all(16),
  //     child: SingleChildScrollView(
  //       child: Column(
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const SizedBox(width: 20),
  //               resolvedImageUrl == null
  //                   ? const SizedBox.shrink()
  //                   : SizedBox(
  //                       height: 52,
  //                       width: 52,
  //                       child: MiNetworkImage.internal(
  //                         imageUrl: resolvedImageUrl,
  //                       ),
  //                     ),
  //               const Spacer(),
  //               GestureDetector(
  //                 onTap: () {},
  //                 child: MiButton.internal(
  //                   cubit: cubit,
  //                   widgetArgs: widgetArgs,
  //                   icon: "material-symbols:left-panel-open-rounded",
  //                   type: "text",
  //                   color: "primary",
  //                 ),
  //               ),
  //             ],
  //           ),
  //           if (resolvedTiles is Widget) resolvedTiles
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget buildPageLayout(BuildContext context, MiState state) {
    var header = resolveParam(this.header);
    var progressBarConfig = resolveParam(this.progressBarConfig);
    return LayoutBuilder(
      builder: (context, constraints) {
        // if ((cubit as ChatCubit).seenOffset != 0) {
        //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        //     (cubit as ChatCubit).scrollToBottom();
        //   });
        // }
        return Stack(
          children: [
            // Positioned.fill(
            //   child: CustomPaint(
            //     painter: SoftGradientPainter(),
            //   ),
            // ),
            Container(
              height: constraints.maxHeight,
              width: constraints.maxWidth,
              child: BlocBuilder<ChatCubit, ChatState>(
                bloc: cubit as ChatCubit,
                builder: (context, state) {
                  return Column(
                    children: [
                      if (header is! MiSliverAppBar && header != null)
                        Column(
                          children: [
                            // header,
                            if (progressBarConfig != null)
                              buildProgressBar(constraints),
                          ],
                        ),
                      Flexible(
                        child: Stack(
                          children: [
                            CustomScrollView(
                              controller: (cubit as ChatCubit).scrollController,
                              slivers: [
                                if (header is MiSliverAppBar) header,
                                if (header is MiSliverAppBar &&
                                    progressBarConfig != null)
                                  SliverToBoxAdapter(
                                    child: buildProgressBar(constraints),
                                  ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 12),
                                ),
                                SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) => state.messages[index],
                                    childCount: state.messages.length,
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: _buildScrollButton(state),
                            ),
                          ],
                        ),
                      ),
                      _buildSuggestions(state),
                      // Display uploaded images (ChatGPT style)
                      if (imageMaps.isNotEmpty) _buildUploadedImages(),
                      if (imageMaps.isNotEmpty) const SizedBox(height: 12),
                      _buildMessageSend(state, context),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  int getCurrentPointIndex(List progressPoints) {
    for (int i = 0; i < progressPoints.length; i++) {
      Map condition = {
        "condition": progressPoints[i]['progressCondition'],
        "true": true,
        "false": false,
      };
      if (resolve(condition) == false) {
        return i;
      }
    }
    return progressPoints.length;
  }

  Widget buildProgressBar(BoxConstraints constraints) {
    Map config = resolveParam(progressBarConfig)!;
    List progressPoints = config['progressPoints'] ?? [];
    if (progressPoints.isEmpty || progressPoints.length == 1) {
      return const SizedBox.shrink();
    }
    int currentPointIndex = getCurrentPointIndex(progressPoints);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      width: constraints.maxWidth,
      decoration: BoxDecoration(
        color: resolveColor('white'),
        // border: Border(
        //   bottom: BorderSide(
        //     color: resolveColor('surfaceContainer') ?? Colors.black,
        //     width: 1,
        //   ),
        // ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < progressPoints.length; i++)
                Flexible(
                  child: Align(
                    alignment: i == 0
                        ? Alignment.centerLeft
                        : i == progressPoints.length - 1
                            ? Alignment.centerRight
                            : Alignment.center,
                    child: MiText.internal(
                      cubit: cubit,
                      widgetArgs: widgetArgs,
                      text: resolve(progressPoints[i]['label']),
                      style: 'labelLarge',
                      color: i < currentPointIndex
                          ? 'black'
                          : i == currentPointIndex
                              ? 'black'
                              : 'outline',
                    ),
                  ),
                ),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  const SizedBox(width: 15),
                  for (int i = 1; i < progressPoints.length; i++)
                    Flexible(
                      flex: 1,
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: resolveColor(i < currentPointIndex
                                  ? null
                                  : i == currentPointIndex
                                      ? null
                                      : 'neutral90') ??
                              Colors.black,
                          gradient: i <= currentPointIndex ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              resolveColor('secondary') ?? Colors.black,
                              resolveColor('tertiary') ?? Colors.black,
                            ],
                          ) : null,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  const SizedBox(width: 15),
                  // Flexible(
                  //   flex: currentPointIndex,
                  //   child: Container(
                  //     height: 6,
                  //     decoration: BoxDecoration(
                  //       color: resolveColor('tertiary'),
                  //       borderRadius: BorderRadius.circular(6),
                  //       border: Border.all(
                  //         color: resolveColor('tertiary') ?? Colors.black,
                  //         width: 1,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // Flexible(
                  //   flex: progressPoints.length - currentPointIndex - 1,
                  //   child: Container(
                  //     height: 6,
                  //     decoration: BoxDecoration(
                  //       color: resolveColor('onSecondary'),
                  //       borderRadius: BorderRadius.circular(6),
                  //       border: Border.all(
                  //         color: resolveColor('outline') ?? Colors.black,
                  //         width: 1,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              Row(
                children: [
                  for (int i = 0; i < progressPoints.length; i++)
                    Flexible(
                      child: Align(
                        alignment: i == 0
                            ? Alignment.centerLeft
                            : i == progressPoints.length - 1
                                ? Alignment.centerRight
                                : Alignment.center,
                        child: Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: resolveColor(i < currentPointIndex
                                    ? null
                                    : i == currentPointIndex
                                        ? null
                                        : 'neutral90') ??
                                Colors.black,
                            gradient: i <= currentPointIndex ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                resolveColor('secondary') ?? Colors.black,
                                resolveColor('tertiary') ?? Colors.black,
                              ],
                            ) : null,
                          ),
                          child: MiIcon.builder(
                            ComponentConfig(
                              cubit: cubit,
                              widgetArgs: widgetArgs,
                              config: {
                                "icon": progressPoints[i]['icon'],
                                "color": i < currentPointIndex
                                    ? 'onSecondary'
                                    : i == currentPointIndex
                                        ? 'onTertiary'
                                        : 'outline',
                                "size": 16,
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(ChatState state) {
    List<Map?> suggestions =
        resolve((state.data['_SUGGESTIONS'] as List? ?? []).cast<Map?>());
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Wrap(
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (Map? suggestion in suggestions)
            if (resolve(suggestion) != null)
              Builder(
                builder: (context) {
                  Map resolvedSuggestion = resolve(suggestion);
                  return GestureDetector(
                    onTap: () {
                      (cubit as ChatCubit?)?.selectSuggestion(
                        suggestion: resolvedSuggestion,
                        widgetArgs: widgetArgs,
                      );
                    },
                    child: Container(
                      // width: 181,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      decoration: BoxDecoration(
                        color: (resolvedSuggestion['priority'] == true)
                            ? resolveColor('secondary')
                            : resolveColor('white'),
                        borderRadius: BorderRadius.circular(40),
                        border: resolvedSuggestion['priority'] == true ? null : Border.all(
                          color: resolveColor('neutral95') ?? Colors.black,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4,
                            offset: Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 0),
                        child: MiText.internal(
                          cubit: cubit,
                          widgetArgs: widgetArgs,
                          text: resolvedSuggestion['text'],
                          // textWidthBasis: TextWidthBasis.parent,
                          style: 'labelLarge',
                          color: (resolvedSuggestion['priority'] == true)
                              ? 'white'
                              : 'secondary',
                        ),
                      ),
                    ),
                  );
                },
              )
        ],
      ),
    );
  }

  Widget _buildMessageSend(ChatState state, BuildContext context) {
    var micButton = resolveParam(this.micButton);
    var resolvedLabel = cubit?.getData(
      key: "\${_TEXT_FIELD_PROPS.label}",
      widgetArgs: null,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 10, 19, 20),
      child: Row(
        children: [
          // Text field - expands to fill available space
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
                borderRadius: BorderRadius.circular(90),
              ),
              child: MiTextFormField.internal(
                cubit: cubit,
                widgetArgs: widgetArgs,
                roundBorders: true,
                fillColor: 'white',
                focusBorderColor: 'secondary',
                controller: (cubit as ChatCubit).chatController,
                focusNode: (cubit as ChatCubit).focusNode,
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
                height: 50,
                width: 50,
                alignment: Alignment.center,
                child: Icon(Icons.camera_alt, color: resolveColor('t2')),
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Wrap mic and send buttons in ListenableBuilder to react to text changes
          ListenableBuilder(
            listenable: (cubit as ChatCubit).chatController,
            builder: (context, _) {
              // Calculate button conditions inside the builder
              bool hasText =
                  (cubit as ChatCubit).chatController.text.isNotEmpty;
              bool hasImages = imageMaps.isNotEmpty;
              bool canSend = hasImages || hasText;
              bool showMic = !hasText && micButton != null;

              return Row(
                children: [
                  // Mic button - ONLY show when text field is EMPTY
                  if (showMic) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: resolveColor('secondary50'),
                        shape: BoxShape.circle,
                      ),
                      height: 50,
                      width: 50,
                      alignment: Alignment.center,
                      child: micButton,
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Send button - Show if text OR images exist
                  if (canSend)
                    InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () {
                        (cubit as ChatCubit).handleTextInput(
                          imageStorageKey: imageStorageKey,
                          widgetArgs: widgetArgs,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: resolveColor('secondary50'),
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        height: 50,
                        width: 50,
                        child: Icon(
                          Icons.send,
                          color: resolveColor('t2'),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScrollButton(ChatState state) {
    return ListenableBuilder(
      listenable: (cubit as ChatCubit).scrollController,
      builder: (context, snapshot) {
        if ((cubit as ChatCubit)
            .scrollController
            .position
            .hasViewportDimension) {
          if ((cubit as ChatCubit).scrollController.offset ==
              (cubit as ChatCubit).scrollController.position.maxScrollExtent) {
            return const SizedBox.shrink();
          }
        }
        return Container(
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.all(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              (cubit as ChatCubit).slowScrollToBottom();
            },
            child: Container(
              decoration: BoxDecoration(
                color: resolveColor('tertiary'),
                shape: BoxShape.circle,
                // boxShadow: customBoxShadow,
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              height: 32,
              width: 32,
              child: Icon(
                Icons.keyboard_double_arrow_down_rounded,
                color: resolveColor('t2'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SoftGradientPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // ----------------------------------------------------------------
    // Configuration based on your Figma HTML export
    // ----------------------------------------------------------------

    // Blob 1: The Yellowish Tone (#FFD177)
    // HTML: left: 199px, top: 576px, blur: 150px
    final Paint yellowPaint = Paint()
      ..color = const Color(0xFFFFD177).withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
    // Note: Sigma 80 approximates a wide CSS blur

    // Blob 2: The Pinkish Tone (#FF86E1)
    // HTML: left: -65px, top: 613px, blur: 250px
    final Paint pinkPaint = Paint()
      ..color = const Color(0xFFFF86E1).withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);

    // ----------------------------------------------------------------
    // Drawing
    // ----------------------------------------------------------------

    // 1. Draw Pink Blob (Bottom Left-ish)
    // Positioning logic: -65px left (offscreen) and lower down.
    canvas.drawCircle(
      Offset(0, size.height * 0.8),
      220, // Radius to mimic the width/spread
      pinkPaint,
    );

    double leftOffset = size.width * 0.8 > size.width - 60 ? size.width * 0.8 : size.width - 60;
    // double leftOffset = size.width * 0.8;

    // 2. Draw Yellow Blob (Bottom Right-ish)
    // Positioning logic: 199px left (roughly center-right) and slightly higher than pink.
    canvas.drawCircle(
      Offset(leftOffset, size.height * 0.7),
      160,
      yellowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // Static background, no need to repaint
  }
}

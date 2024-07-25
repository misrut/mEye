import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiImagePicker/MiImagePickerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/utils/MimeUtil.dart';

import 'MiImagePickerTagPage.dart';

class MiImagePicker extends MiStatefulWidget {
  final Param<dynamic, String>? imagePath;
  final Param<String, String>? folderPath;
  final Param<bool, bool>? public;
  final Param<bool, bool>? allowMultiple;
  final Param<int, int>? maxImages;
  final Param<Map, Map>? signedUrlApi;
  final Param<String, String>? label;
  final Param<String, String>? description;
  final Param<String, String>? imageTaggingKey;
  final Param<String, String>? imageTaggingLabel;
  final Param<String, String>? imageTaggingTextFieldLabel;
  final Param<bool, bool>? localPreview;

  const MiImagePicker({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.imagePath,
    required this.folderPath,
    required this.public,
    required this.allowMultiple,
    required this.maxImages,
    required this.signedUrlApi,
    required this.label,
    required this.description,
    required this.imageTaggingKey,
    required this.imageTaggingLabel,
    required this.imageTaggingTextFieldLabel,
    required this.localPreview,
  });

  MiImagePicker.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? imagePath,
    String? folderPath,
    bool? public,
    bool? allowMultiple,
    int? maxImages,
    Map? signedUrlApi,
    String? label,
    String? description,
    String? imageTaggingKey,
    String? imageTaggingLabel,
    String? imageTaggingTextFieldLabel,
    bool? localPreview,
  })  : imagePath = Param(imagePath),
        folderPath = Param(folderPath),
        public = Param(public),
        allowMultiple = Param(allowMultiple),
        maxImages = Param(maxImages),
        signedUrlApi = Param(signedUrlApi),
        label = Param(label),
        description = Param(description),
        imageTaggingKey = Param(imageTaggingKey),
        imageTaggingLabel = Param(imageTaggingLabel),
        imageTaggingTextFieldLabel = Param(imageTaggingTextFieldLabel),
        localPreview = Param(localPreview),
        super(
          color: Param(color, cubit?.themeRepository.helper.get),
          width: Param(width, DoubleHelper.get),
          height: Param(height, DoubleHelper.get),
          padding: Param(padding, EdgeInsetsHelper.get),
          margin: Param(margin, EdgeInsetsHelper.get),
          alignment: Param(alignment, AlignmentHelper.get),
        );

  @override
  String get componentName => MiImagePickerBuilder.componentName;

  @override
  String get uniqueKey =>
      "${resolveParam(label)?.hashCode.toString()}|${resolveParam(folderPath)?.hashCode.toString()}.";

  final StateVariable<List> images = const StateVariable('images', []);

  @override
  List<StateVariable> get getStateVariables => [images];

  @override
  Future<void> initState() async {
    var resolvedImagePath = resolveParam(imagePath);
    if (resolvedImagePath is List) {
      update(images, resolvedImagePath);
    } else if (resolvedImagePath is String) {
      update(images, [resolvedImagePath]);
    }
  }

  Future<XFile?> compressAndGetFile(XFile file) async {
    String fileName = file.path.split('/').last;
    String targetPath = file.path.replaceAll(fileName,
        '${fileName.split('.').first}_compressed.${fileName.split('.').last}');
    var result = await FlutterImageCompress.compressAndGetFile(
      file.path,
      targetPath,
      quality: 40,
    );
    return result;
  }

  Future<String> getSignedUrl({
    required String filePath,
    required String contentType,
  }) async {
    try {
      var resolvedSignedUrlApi = resolveParam(signedUrlApi);
      if (resolvedSignedUrlApi != null) {
        var apiData = resolvedSignedUrlApi['data'] ?? {};
        String filePathKey = DataUtil.extractKey(
            key: resolvedSignedUrlApi['filePathKey'] ?? 'FILE_PATH');
        apiData[filePathKey] = filePath;
        String contentTypeKey = DataUtil.extractKey(
            key: resolvedSignedUrlApi['contentTypeKey'] ?? 'CONTENT_TYPE');
        apiData[contentTypeKey] = contentType;
        Map<String, dynamic> apiCall = {
          "actionType": "apiCall",
          "path": resolvedSignedUrlApi['path'],
          "data": apiData
        };
        apiCall['stateKey'] = '\${response}';
        Map<String, dynamic>? tempData = {};
        tempData = await cubit?.executeAction(
          action: apiCall,
          data: tempData,
          widgetArgs: {},
        );
        var response = tempData?['response'];
        if (response == null) {
          throw MiException(errorCode: 'UploadFailed');
        }
        String resultUrlKey =
            resolvedSignedUrlApi['resultUrlKey'] ?? '\${DATA.URL}';
        // ignore: use_build_context_synchronously
        String signedUrl = DataUtil.getValue(
          key: resultUrlKey,
          data: response,
          extraArgs: widgetArgs,
          context: cubit!.context,
        );
        return signedUrl;
      }
    } catch (_) {
      rethrow;
    }
    throw MiException(errorCode: 'UploadFailed');
  }

  Future<void> uploadFileToS3({
    required String signedUrl,
    required XFile file,
    required bool public,
  }) async {
    try {
      String extension = file.name.split('.').last;
      String type = MimeUtil.fromExtension(extension);
      int length = await file.length();
      Map<String, dynamic> headers = {
        "Content-Type": type,
        "Content-Length": length.toString(),
        "Access-Control-Allow-Origin": '*',
      };
      if (public) {
        headers["x-amz-acl"] = "public-read";
      }
      Response response = await Dio().put(
        signedUrl,
        options: Options(
          headers: headers,
        ),
        data: file.openRead(),
      );
      if (response.statusCode == 200) {
        return;
      } else {
        throw MiException(errorCode: 'UploadFailed');
      }
    } catch (_) {
      throw MiException(errorCode: 'UploadFailed');
    }
  }

  Future<({String path, String url})> uploadImage({
    required XFile image,
    required bool public,
  }) async {
    try {
      XFile file = image;
      if (!kIsWeb) {
        XFile? compressedFile = await compressAndGetFile(file);
        if (compressedFile != null) {
          file = compressedFile;
        }
      }
      String extension = file.name.split('.').last;
      String resolvedFolderPath = resolveParam(folderPath) ?? '';
      String fileName = "${DateTime.now().millisecondsSinceEpoch}.$extension";
      String filePath = "$resolvedFolderPath/$fileName";
      String contentType = MimeUtil.fromExtension(extension);
      String signedUrl = await getSignedUrl(
        filePath: filePath,
        contentType: contentType,
      );
      await uploadFileToS3(signedUrl: signedUrl, file: file, public: public);
      return (path: filePath, url: signedUrl);
    } catch (_) {
      rethrow;
    }
  }

  Future<List> uploadLocalImages(List imagePickerResult) async {
    try {
      List urls = [];
      for (int i = 0; i < imagePickerResult.length; i++) {
        ({String path, String url}) result = await uploadImage(
          image: imagePickerResult[i],
          public: resolveParam(public) ?? false,
        );
        urls.add(result.path);
      }
      return urls;
    } catch (_) {
      rethrow;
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
      List updatedImages = get(images).toList();
      for (var xFile in imagePickerResult) {
        updatedImages.add('path:${xFile.path}');
      }
      update(images, updatedImages);
      if ((imagePickerResult as List).isNotEmpty && context.mounted) {
        List newUrls = await uploadLocalImages(imagePickerResult);
        if ((resolveParam(localPreview) ?? false) == true) {
          for (int i = 0; i < updatedImages.length; i++) {
            if ((updatedImages[i] as String).startsWith('path:')) {
              updatedImages[i] = "preview_${updatedImages[i]}";
            }
          }
        } else {
          updatedImages.removeWhere((element) => element.startsWith('path:'));
          updatedImages.addAll(newUrls);
        }
        update(images, updatedImages);
        dynamic updatedImagePath;
        if (resolvedAllowMultiple) {
          updatedImagePath = updatedImages;
        } else {
          updatedImagePath = updatedImages.first;
        }
        cubit?.updateData(
          key: imagePath?.value,
          value: updatedImagePath,
          widgetArgs: widgetArgs,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Upload failed, please try again!')));
      }
      List updatedImages = get(images).toList();
      for (int i = 0; i < updatedImages.length; i++) {
        if ((updatedImages[i] as String).startsWith('path:')) {
          updatedImages.removeAt(i);
        }
      }
      update(images, updatedImages);
    }
  }

  Future<void> pickImage({
    required BuildContext context,
    required ImageSource source,
  }) async {
    final ImagePicker picker = ImagePicker();
    dynamic imagePickerResult;
    int imageQuality = 100;
    double maxHeight = 1000;
    double maxWidth = 1000;
    if (source == ImageSource.camera) {
      imagePickerResult = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: imageQuality,
        maxHeight: maxHeight,
        maxWidth: maxWidth,
      );
    } else {
      if (resolvedAllowMultiple) {
        imagePickerResult = await picker.pickMultiImage(
          imageQuality: imageQuality,
          maxHeight: maxHeight,
          maxWidth: maxWidth,
        );
      } else {
        imagePickerResult = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: imageQuality,
          maxHeight: maxHeight,
          maxWidth: maxWidth,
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
    dynamic updatedImagePath;
    if (resolvedAllowMultiple) {
      List updatedUrls = get(images);
      updatedUrls.removeAt(index);
      if (updatedUrls.isNotEmpty) {
        updatedImagePath = updatedUrls;
      } else {
        updatedImagePath = null;
      }
    } else {
      updatedImagePath = null;
    }
    update(images, updatedImagePath ?? []);
    cubit?.updateData(
      key: imagePath?.value,
      value: updatedImagePath,
      widgetArgs: widgetArgs,
    );
  }

  bool get resolvedAllowMultiple => resolveParam(allowMultiple) ?? true;

  String? get singleImagePath => resolveParam(imagePath) as String?;
  List<String> get multipleImagePaths =>
      (resolveParam(imagePath) ?? []).cast<String>();

  @override
  Widget buildStatefulWidget(BuildContext context) {
    return BlocBuilder(
      bloc: cubit,
      builder: (context, state) {
        List<String> images = get(this.images).cast<String>();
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
                    const SizedBox(height: 12),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 16,
                      spacing: 16,
                      children: [
                        for (int i = 0; i < images.length; i++)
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
                                  child: (images[i].startsWith('path:') ||
                                          images[i].startsWith('preview_path:'))
                                      ? (!kIsWeb)
                                          ? Image.file(
                                              File(
                                                images[i].split('path:').last,
                                              ),
                                              fit: BoxFit.cover,
                                            )
                                          : Image.network(
                                              images[i].split('path:').last,
                                              fit: BoxFit.cover,
                                            )
                                      : MiNetworkImage.internal(
                                          cubit: cubit,
                                          widgetArgs: widgetArgs,
                                          imageUrl: images[i],
                                        ),
                                ),
                                if (images[i].startsWith('path:'))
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
                    (images.isNotEmpty)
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

  Widget _buildAddButton(BuildContext context) {
    var resolvedLabel = resolveParam(label);
    var resolvedDescription = resolveParam(description);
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
        ),
      ),
    );
  }

  Widget _buildTaggingButton(BuildContext context) {
    if (imageTaggingKey?.value == null) {
      return const SizedBox.shrink();
    }
    var resolvedImageTaggingKey = resolveParam(imageTaggingKey);
    var resolvedImageTaggingLabel =
        resolveParam(imageTaggingLabel) ?? "Add Tag";
    var resolvedImageTaggingTextFieldLabel =
        resolveParam(imageTaggingTextFieldLabel) ?? "Tag";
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
            key: imageTaggingKey?.value,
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
        ),
      ),
    );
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

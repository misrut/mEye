import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dotted_border/dotted_border.dart';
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
import 'package:misrut_core/src/core/utils/MimeUtil.dart';

class MiImagePicker extends MiStatefulWidget {
  final Param<dynamic, String>? imagePath;
  final Param<String, String>? folderPath;
  final Param<bool, bool>? public;
  final Param<bool, bool>? allowMultiple;
  final Param<int, int>? maxImages;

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
  })  : imagePath = Param(imagePath),
        folderPath = Param(folderPath),
        public = Param(public),
        allowMultiple = Param(allowMultiple),
        maxImages = Param(maxImages),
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
  String get uniqueKey => "${resolveParam(folderPath)?.hashCode.toString()}.";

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
    // Map<String, dynamic> apiCall = {
    //   "actionType": "apiCall",
    //   "path": "/gl",
    //   "apiWorkflow": "file",
    //   "apiAction": "getUploadSignedURL",
    //   "data": {
    //     "FILE_PATH": filePath,
    //     "CONTENT_TYPE": contentType,
    //   }
    // };
    // apiCall['stateKey'] = '\${response}';
    // Map<String, dynamic>? tempData = {};
    // tempData = await cubit?.executeAction(
    //   action: apiCall,
    //   data: tempData,
    //   widgetArgs: {},
    // );
    // var response = tempData?['response'];
    // if (response == null) {
    //   throw MiException(errorCode: 'UploadFailed');
    // }
    // String signedUrl = response['DATA']!;
    Map<String, dynamic>? signedUrlResponse = await cubit?.apiRepository.post(
      path: '/gl',
      data: {
        "workflow": "file",
        "action": "getUploadSignedURL",
        "FILE_PATH": filePath,
        "CONTENT_TYPE": contentType,
      },
    );
    String signedUrl = signedUrlResponse!['DATA']!['URL']!;
    return signedUrl;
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
    } on Exception catch (_) {
      throw MiException(errorCode: 'UploadFailed');
    }
  }

  Future<({String path, String url})> uploadImage({
    required String path,
    required bool public,
  }) async {
    try {
      XFile file = XFile(path);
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

  Future<List> uploadLocalImages(List urls) async {
    try {
      List updatedUrls = urls.toList();
      for (int i = 0; i < urls.length; i++) {
        if ((urls[i] as String).startsWith('path:')) {
          ({String path, String url}) result = await uploadImage(
              path: (urls[i] as String).split('path:').last,
              public: resolveParam(public) ?? false);
          updatedUrls[i] = result.path;
        }
      }
      return updatedUrls;
    } catch (_) {
      rethrow;
    }
  }

  Future<void> processImagePickerResult({
    required BuildContext context,
    required dynamic imagePickerResult,
  }) async {
    try {
      List updatedImages = get(images).toList();
      if (imagePickerResult is List<XFile>) {
        for (var xFile in imagePickerResult) {
          updatedImages.add('path:${xFile.path}');
        }
        updatedImages = updatedImages;
      } else if (imagePickerResult is XFile) {
        updatedImages = ['path:${imagePickerResult.path}'];
      }
      update(images, updatedImages);
      if (updatedImages.isNotEmpty && context.mounted) {
        List urls = await uploadLocalImages(updatedImages);
        update(images, urls);
        dynamic updatedImagePath;
        if (resolvedAllowMultiple) {
          updatedImagePath = urls;
        } else {
          updatedImagePath = urls.first;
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
        List updatedImages = get(images).toList();
        for (int i = 0; i < updatedImages.length; i++) {
          if ((updatedImages[i] as String).startsWith('path:')) {
            updatedImages.removeAt(i);
          }
        }
        update(images, updatedImages);
      }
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
        return DottedBorder(
          color: resolveColor('outline') ?? Colors.grey,
          radius: const Radius.circular(12),
          borderType: BorderType.RRect,
          padding: EdgeInsets.zero,
          dashPattern: const [3, 3],
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(15)),
            child: Center(
              child: SizedBox(
                // height: 200,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAddButton(context),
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
                                  child: images[i].startsWith('path:')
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
    return InkWell(
      onTap: () {
        // pickImageFromGallery();
        showModalBottomSheet(
          context: context,
          barrierColor: Colors.black.withOpacity(0.25),
          backgroundColor: Colors.transparent,
          builder: (context) {
            return _buildBottomPopUp(context);
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Container(
          // padding: EdgeInsets.symmetric(horizontal: 36, vertical: 14),
          width: 98,
          // height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: resolveColor('accent'),
            boxShadow: [
              BoxShadow(
                color: resolveColor('cardShadow') ??
                    Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(4, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.only(top: 11, bottom: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.add,
                size: 20,
                color: resolveColor('t2'),
              ),
              const SizedBox(width: 4),
              Text(
                "Add",
                style: TextStyle(
                  color: resolveColor('t2'),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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

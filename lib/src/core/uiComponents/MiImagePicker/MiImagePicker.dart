import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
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
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiImagePicker/MiImagePickerBuilder.dart';
import 'package:misrut_core/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidgetOld.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/core/utils/MimeUtil.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';

import 'MiImagePickerTagPage.dart';

class MiImagePicker extends MiStatefulWidgetOld {
  final ParamDeprecated<dynamic, String>? imagePath;
  final ParamDeprecated<String, String>? folderPath;
  final ParamDeprecated<bool, bool>? public;
  final ParamDeprecated<bool, bool>? allowMultiple;
  final ParamDeprecated<int, int>? maxImages;
  final ParamDeprecated<Map, Map>? signedUrlApi;
  final ParamDeprecated<String, String>? label;
  final ParamDeprecated<String, String>? description;
  final ParamDeprecated<String, String>? imageTaggingKey;
  final ParamDeprecated<String, String>? imageTaggingLabel;
  final ParamDeprecated<String, String>? imageTaggingTextFieldLabel;
  final ParamDeprecated<bool, bool>? localPreview;
  final ParamDeprecated<double, num>? maxUploadSize; // In KBs
  final ParamDeprecated<List, List>? allowedExtensions;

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
    required this.maxUploadSize,
    required this.allowedExtensions,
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
    num? maxUploadSize,
    List? allowedExtensions,
  })  : imagePath = ParamDeprecated(imagePath),
        folderPath = ParamDeprecated(folderPath),
        public = ParamDeprecated(public),
        allowMultiple = ParamDeprecated(allowMultiple),
        maxImages = ParamDeprecated(maxImages),
        signedUrlApi = ParamDeprecated(signedUrlApi),
        label = ParamDeprecated(label),
        description = ParamDeprecated(description),
        imageTaggingKey = ParamDeprecated(imageTaggingKey),
        imageTaggingLabel = ParamDeprecated(imageTaggingLabel),
        imageTaggingTextFieldLabel =
            ParamDeprecated(imageTaggingTextFieldLabel),
        localPreview = ParamDeprecated(localPreview),
        maxUploadSize = ParamDeprecated(maxUploadSize, DoubleHelper.get),
        allowedExtensions = ParamDeprecated(allowedExtensions),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  String get componentName => MiImagePickerBuilder.componentName;

  @override
  String get uniqueKey =>
      "${resolveParam(label)?.hashCode.toString()}|${resolveParamToString(folderPath)?.hashCode.toString()}.";

  final StateVariable<List> imageMaps = const StateVariable('imageMaps', []);

  @override
  List<StateVariable> get getStateVariables => [imageMaps];

  @override
  Future<void> initState() async {
    List updatedImageMaps = [];
    var resolvedImagePath = resolveParam(imagePath);
    if (resolvedImagePath is List) {
      for (var imagePath in resolvedImagePath) {
        updatedImageMaps.add(getFilePropsFromPath(imagePath));
      }
    } else if (resolvedImagePath is String) {
      updatedImageMaps.add(getFilePropsFromPath(resolvedImagePath));
    }
    update(imageMaps, updatedImageMaps);
  }

  Map getFilePropsFromPath(String path, [bool local = false]) {
    String fileName = path.split('/').last;
    return {
      "name": fileName,
      "extension": fileName.split('.').last,
      "nameWithoutExtension": fileName.split('.').first,
      "localPath": local ? path : null,
      "s3Path": local ? null : path,
      "s3FileName": null,
      "s3SignedUrl": null,
      "state": local ? "uploading" : "uploaded",
    };
  }

  Map getImageMapFromXFile(XFile file) {
    String path = file.path;
    String fileName = file.name;
    return {
      "name": fileName,
      "extension": fileName.split('.').last,
      "nameWithoutExtension": fileName.split('.').first,
      "localPath": path,
      "s3Path": null,
      "s3FileName": null,
      "s3SignedUrl": null,
      "state": "uploading",
    };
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
        Map apiCall = {
          "actionType": "apiCall",
          "path": resolvedSignedUrlApi['path'],
          "data": apiData
        };
        apiCall['stateKey'] = '\${response}';
        Map? tempData = {};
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
      Map headers = {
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
          headers: headers.cast<String, dynamic>(),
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

  Future<Map> uploadImage({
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
      Map imageMap = getImageMapFromXFile(file);
      String resolvedFolderPath = resolveParamToString(folderPath) ?? '';
      String s3FileName =
          "${DateTime.now().millisecondsSinceEpoch}.${imageMap['extension']}";
      String s3Path = "$resolvedFolderPath/$s3FileName";
      String contentType = MimeUtil.fromExtension(imageMap['extension']);
      String signedUrl = await getSignedUrl(
        filePath: s3Path,
        contentType: contentType,
      );
      imageMap['s3FileName'] = s3FileName;
      imageMap['s3Path'] = s3Path;
      imageMap['s3SignedUrl'] = signedUrl;
      await uploadFileToS3(signedUrl: signedUrl, file: file, public: public);
      return imageMap;
    } catch (_) {
      rethrow;
    }
  }

  Future<List> uploadLocalImages(List imagePickerResult) async {
    try {
      List uploadedImages = [];
      for (int i = 0; i < imagePickerResult.length; i++) {
        Map result = await uploadImage(
          image: imagePickerResult[i],
          public: resolveParam(public) ?? false,
        );
        uploadedImages.add(result);
      }
      return uploadedImages;
    } catch (_) {
      rethrow;
    }
  }

  Future<void> processImagePickerResult({
    required BuildContext context,
    required dynamic imagePickerResult,
  }) async {
    try {
      List imagesToUpload = [];
      if (imagePickerResult is XFile) {
        imagePickerResult = [imagePickerResult];
      }
      if (imagePickerResult == null || imagePickerResult is! List) {
        return;
      }
      List updatedImageMaps = get(imageMaps).toList();
      var resolvedMaxUploadSize = resolveParam(maxUploadSize);
      for (var xFile in imagePickerResult) {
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
        updatedImageMaps.add(getImageMapFromXFile(xFile));
      }
      if (imagesToUpload.isNotEmpty && context.mounted) {
        if (!resolvedAllowMultiple) {
          updatedImageMaps = [updatedImageMaps.last];
        }
        update(imageMaps, updatedImageMaps);
        // Upload images
        List uploadedImageMaps = await uploadLocalImages(imagePickerResult);
        updatedImageMaps.removeWhere((e) => e['state'] == 'uploading');
        for (int i = 0; i < uploadedImageMaps.length; i++) {
          uploadedImageMaps[i]['state'] = 'uploaded';
          updatedImageMaps.add(uploadedImageMaps[i]);
        }
        // Update imagePath
        updateImagePath(updatedImageMaps);
        update(imageMaps, updatedImageMaps);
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
      List updatedImageMaps = get(imageMaps).toList();
      for (int i = 0; i < updatedImageMaps.length; i++) {
        if (updatedImageMaps[i]['state'] != 'uploaded') {
          updatedImageMaps.removeAt(i);
        }
      }
      update(imageMaps, updatedImageMaps);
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
      key: imagePath?.value,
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
    if (resolveParam(maxUploadSize) == null) {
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
        allowedExtensions: resolveParam(allowedExtensions)?.cast<String>() ??
            ['jpg', 'png', 'jpeg'],
        allowMultiple: resolvedAllowMultiple,
      );
      imagePickerResult = result?.xFiles ?? [];
    }
    if (context.mounted) {
      processImagePickerResult(
        context: context,
        imagePickerResult: imagePickerResult,
      );
    }
  }

  void removeImage(int index) {
    List updatedImageMaps = get(imageMaps);
    updatedImageMaps.removeAt(index);
    updateImagePath(updatedImageMaps, includeNotUploaded: true);
    update(imageMaps, updatedImageMaps);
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
        List imageMaps = get(this.imageMaps);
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

  Widget buildImage(Map imageMap) {
    if (imageMap['extension'] == 'pdf') {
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
                color: resolveColor('red'),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'PDF',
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

  Widget _buildMaxSizeLabel(BuildContext context) {
    var resolvedMaxUploadSize = resolveParam(maxUploadSize);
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

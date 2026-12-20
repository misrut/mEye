import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/core/utils/ImageCompressionPreset.dart';
import 'package:meye/src/core/utils/ImageFileUtil.dart';
import 'package:meye/src/core/utils/MimeUtil.dart';

class ImageUploadUtil {
  static Map getImageMapFromPath(String path, [bool local = false]) {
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

  static Map getImageMapFromXFile(XFile file) {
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

  static Future<XFile?> compressAndGetFile(XFile file) async {
    if (!ImageFileUtil.supportsFileCompression) return null;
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

  static Future<String> getSignedUrl({
    required Map? signedUrlApi,
    required String filePath,
    required String contentType,
    required MiCubit cubit,
    required Map? widgetArgs,
  }) async {
    try {
      var resolvedSignedUrlApi = signedUrlApi;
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
        // === FIXED: Added backslash before $ ===
        apiCall['stateKey'] = '\${response}'; 
        
        Map? tempData = {};
        tempData = await cubit.executeAction(
          action: apiCall,
          data: tempData,
          widgetArgs: {},
          executeStartAndEnd: false,
        );
        var response = tempData['response'];
        if (response == null) {
          throw MiException(errorCode: 'UploadFailed');
        }
        
        // === FIXED: Added backslash before $ ===
        String resultUrlKey =
            resolvedSignedUrlApi['resultUrlKey'] ?? '\${DATA.URL}';
            
        // ignore: use_build_context_synchronously
        String signedUrl = DataUtil.getValue(
          key: resultUrlKey,
          data: response,
          extraArgs: widgetArgs,
          context: cubit.context,
        );
        return signedUrl;
      }
    } catch (_) {
      rethrow;
    }
    throw MiException(errorCode: 'UploadFailed');
  }

  static Future<void> uploadFileToS3({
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
      };

      if (public) {
        headers["x-amz-acl"] = "public-read";
      }

      // === FIX: Robust Upload for Large Files (Videos) ===
      // 1. Read file as bytes instead of stream (better for dio stability on some devices)
      //    OR keep openRead() but ensure Dio handles it correctly.
      //    Using file.readAsBytes() is safer for mobile unless files are >500MB.
      
      // Option A: Safer for stability (loads into memory, okay for < 100MB videos)
      // Uint8List fileBytes = await file.readAsBytes();
      // dynamic data = fileBytes;

      // Option B: Stream (Better for RAM, but requires precise headers) -> We stick to Stream but increase timeout
      
      Response response = await Dio().put(
        signedUrl,
        data: file.openRead(),
        options: Options(
          headers: headers,
          // 2. Increase Timeout for Videos (Videos take longer!)
          sendTimeout: const Duration(minutes: 10), 
          receiveTimeout: const Duration(minutes: 10),
        ),
        onSendProgress: (count, total) {
           // Optional: Debug print to see if it actually starts uploading
           // debugPrint("Uploading: ${(count/total * 100).toStringAsFixed(0)}%");
        },
      );

      if (response.statusCode == 200) {
        return;
      } else {
        if (kDebugMode) {
          debugPrint("S3 Upload Failed with status: ${response.statusCode}");
        }
        throw MiException(errorCode: 'UploadFailed');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("S3 Exception: $e");
      }
      throw MiException(errorCode: 'UploadFailed');
    }
  }

  static Future<Map> uploadImage({
    required XFile image,
    required String folderPath,
    required String? fileName,
    required Map signedUrlApi,
    required bool public,
    required MiCubit cubit,
    required Map? widgetArgs,
    Object? compressionLevel,
  }) async {
    try {
      XFile file = image;
      final extension = file.name.split('.').last.toLowerCase();
      final preset = ImageCompressionPreset.resolve(compressionLevel);

      // File compression is available on Android, iOS, and macOS.
      if (preset.legacyJpegPass &&
          ImageFileUtil.supportsFileCompression &&
          ['jpg', 'jpeg'].contains(extension)) {
        XFile? compressedFile = await compressAndGetFile(file);
        if (compressedFile != null) {
          file = compressedFile;
        }
      }

      Map imageMap = getImageMapFromXFile(file);
      
      // Resolve the folderPath template variables
      String resolvedFolderPath = DataUtil.getValue(
        key: folderPath,
        data: cubit.state.data,
        extraArgs: widgetArgs,
        context: cubit.context,
      ) as String? ?? folderPath;
      
      String s3FileName =
          "${fileName ?? DateTime.now().millisecondsSinceEpoch}.${imageMap['extension']}";
      String s3Path = "$resolvedFolderPath/$s3FileName";
      
      // Resolve the s3Path template variables (in case s3FileName had templates)
      String resolvedS3Path = DataUtil.getValue(
        key: s3Path,
        data: cubit.state.data,
        extraArgs: widgetArgs,
        context: cubit.context,
      ) as String? ?? s3Path;
      
      String contentType = MimeUtil.fromExtension(imageMap['extension']);
      String signedUrl = await getSignedUrl(
        signedUrlApi: signedUrlApi,
        filePath: resolvedS3Path,
        contentType: contentType,
        cubit: cubit,
        widgetArgs: widgetArgs,
      );
      imageMap['s3FileName'] = s3FileName;
      imageMap['s3Path'] = resolvedS3Path;
      imageMap['s3SignedUrl'] = signedUrl;
      
      // Extract base S3 URL from signed URL (everything before the '?')
      String s3Url = signedUrl.contains('?') 
          ? signedUrl.substring(0, signedUrl.indexOf('?'))
          : signedUrl;
      imageMap['s3Url'] = s3Url;
      
      await uploadFileToS3(
        signedUrl: signedUrl,
        file: file,
        public: public,
      );
      return imageMap;
    } catch (_) {
      rethrow;
    }
  }

  static Future<List> uploadLocalImages({
    required List imagesToUpload,
    required String folderPath,
    required String? fileName,
    required Map signedUrlApi,
    required bool public,
    required MiCubit cubit,
    required Map? widgetArgs,
    Object? compressionLevel,
  }) async {
    try {
      List uploadedImages = [];
      for (int i = 0; i < imagesToUpload.length; i++) {
        Map result = await uploadImage(
          image: imagesToUpload[i],
          public: public,
          folderPath: folderPath,
          fileName: fileName,
          signedUrlApi: signedUrlApi,
          cubit: cubit,
          widgetArgs: widgetArgs,
          compressionLevel: compressionLevel,
        );
        uploadedImages.add(result);
      }
      return uploadedImages;
    } catch (_) {
      rethrow;
    }
  }
}

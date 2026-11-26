import 'dart:convert'; // For Base64 decoding
import 'dart:io';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kDebugMode, kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:meye/src/core/utils/NetworkImageUtil.dart';
import 'package:meye/src/core/utils/PdfFileName.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class ShareAction extends MiAction {
  static const String actionType = 'share';

  const ShareAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    String text = resolve(action['text'], cubit, data, widgetArgs);
    dynamic image = resolve(action['image'], cubit, data, widgetArgs);
    String? base64Image =
        resolve(action['base64Image'], cubit, data, widgetArgs);
    String? pdf = resolve(action['pdf'], cubit, data, widgetArgs);
    String? pdfName =
        resolve(action['pdfName'], cubit, data, widgetArgs) ?? "SharedDocument";
    String? xlsx = resolve(action['xlsx'], cubit, data, widgetArgs);
    String? xlsxName = resolve(action['xlsxName'], cubit, data, widgetArgs) ??
        "SharedDocument";

    // Required on iOS/iPad for the share sheet popover to appear.
    // Use defaultTargetPlatform (not dart:io Platform) so Android and web are unaffected.
    final size = MediaQuery.of(cubit.context).size;
    final Rect? sharePositionOrigin =
        defaultTargetPlatform == TargetPlatform.iOS
            ? Rect.fromLTWH(0, 0, size.width, size.height)
            : null;

    if (pdf != null && kIsWeb) {
      // L3 (DevPlans/shipping-labels/senior-review-before-go-live.md): the mobile path below writes a temp file with
      // dart:io and getTemporaryDirectory, which do not exist in a browser, so "share PDF" did nothing on web.
      // On web the browser downloads the PDF instead (printing's sharePdf does that on web).
      try {
        await Printing.sharePdf(
            bytes: base64.decode(pdf), filename: PdfFileName.of(pdfName));
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ShareAction: error downloading PDF on web: $e');
        }
      }
    } else if (pdf != null) {
      try {
        List<int> pdfBytes = base64.decode(pdf);
        final directory = await getTemporaryDirectory();
        File pdfFile = File('${directory.path}/$pdfName.pdf');
        await pdfFile.writeAsBytes(pdfBytes);

        if (!(await pdfFile.exists())) {
          return data;
        }
        if ((await pdfFile.length()) == 0) {
          return data;
        }
        await Share.shareXFiles(
          [XFile(pdfFile.path, mimeType: 'application/pdf')],
          text: text,
          sharePositionOrigin: sharePositionOrigin,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ShareAction: error decoding/sharing PDF: $e');
        }
      }
    } else if (xlsx != null) {
      try {
        List<int> xlsxBytes = base64.decode(xlsx);
        final directory = await getTemporaryDirectory();
        File xlsxFile = File('${directory.path}/$xlsxName.xlsx');
        await xlsxFile.writeAsBytes(xlsxBytes);

        if (!(await xlsxFile.exists())) {
          return data;
        }
        if ((await xlsxFile.length()) == 0) {
          return data;
        }
        await Share.shareXFiles(
          [
            XFile(
              xlsxFile.path,
              mimeType:
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            )
          ],
          text: text,
          sharePositionOrigin: sharePositionOrigin,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ShareAction: error decoding/sharing XLSX: $e');
        }
      }
    } else if (base64Image != null) {
      try {
        final decodedBytes = base64.decode(base64Image);
        final directory = await getTemporaryDirectory();
        File imageFile = await File('${directory.path}/Image.png')
            .writeAsBytes(decodedBytes);
        await Share.shareXFiles(
          [XFile(imageFile.path)],
          text: text,
          sharePositionOrigin: sharePositionOrigin,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('ShareAction: error decoding/sharing image: $e');
        }
      }
    } else if (image == null) {
      await Share.share(
        text,
        sharePositionOrigin: sharePositionOrigin,
      );
    } else if (image is String) {
      image =
          ImageUrlUtil.resolve(url: image, apiRepository: cubit.apiRepository);
      final response = await http.get(Uri.parse(image));
      final directory = await getTemporaryDirectory();
      File file = await File('${directory.path}/Image.png')
          .writeAsBytes(response.bodyBytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: text,
        sharePositionOrigin: sharePositionOrigin,
      );
    } else if (image is List) {
      if (image.isNotEmpty && image.first is String) {
        image = ImageUrlUtil.resolve(
            url: image.first, apiRepository: cubit.apiRepository);
        final response = await http.get(Uri.parse(image));
        final directory = await getTemporaryDirectory();
        File file = await File('${directory.path}/Image.png')
            .writeAsBytes(response.bodyBytes);
        await Share.shareXFiles(
          [XFile(file.path)],
          text: text,
          sharePositionOrigin: sharePositionOrigin,
        );
      }
    }
    return data;
  }
}

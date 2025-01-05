import 'dart:convert'; // For Base64 decoding
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/utils/NetworkImageUtil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:http/http.dart' as http;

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

    if (pdf != null) {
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
        );
      } catch (e) {
        print("Error decoding or sharing PDF: $e");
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
          [XFile(xlsxFile.path, mimeType: 'application/xlsx')],
          text: text,
        );
      } catch (e) {
        print("Error decoding or sharing xlsx: $e");
      }
    } else if (base64Image != null) {
      try {
        final decodedBytes = base64.decode(base64Image);
        final directory = await getTemporaryDirectory();
        File imageFile = await File('${directory.path}/Image.png')
            .writeAsBytes(decodedBytes);
        await Share.shareXFiles([XFile(imageFile.path)], text: text);
      } catch (e) {
        print("Error decoding or sharing image: $e");
      }
    } else if (image == null) {
      Share.share(text);
    } else if (image is String) {
      image = ImageUrlUtil.resolve(
          url: image, baseUrl: cubit.apiRepository.baseUrl);
      final response = await http.get(Uri.parse(image));
      final directory = await getTemporaryDirectory();
      File file = await File('${directory.path}/Image.png')
          .writeAsBytes(response.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], text: text);
    } else if (image is List) {
      if (image.isNotEmpty && image.first is String) {
        image = ImageUrlUtil.resolve(
            url: image.first, baseUrl: cubit.apiRepository.baseUrl);
        final response = await http.get(Uri.parse(image));
        final directory = await getTemporaryDirectory();
        File file = await File('${directory.path}/Image.png')
            .writeAsBytes(response.bodyBytes);
        await Share.shareXFiles([XFile(file.path)], text: text);
      }
    }
    return data;
  }
}

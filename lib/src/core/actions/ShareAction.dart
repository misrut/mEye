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
  Future<Map<String, dynamic>> execute(
    MiCubit cubit,
    Map<String, dynamic>? widgetArgs,
    Map<String, dynamic> action,
    Map<String, dynamic> data,
  ) async {
    String text = resolve(action['text'], cubit, data, widgetArgs);
    dynamic image = resolve(action['image'], cubit, data, widgetArgs);
    if (image == null) {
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

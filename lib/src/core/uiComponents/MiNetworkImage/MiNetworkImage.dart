import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/core/utils/NetworkImageUtil.dart';

class MiNetworkImage extends MiStatelessWidgetDeprecated {
  final ParamDeprecated? imageUrl;
  final ParamDeprecated<String, String>? assetPath;
  final ParamDeprecated<double, num>? borderRadius;

  const MiNetworkImage({
    super.key,
    super.cubit,
    super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    this.imageUrl,
    this.assetPath,
    this.borderRadius,
  });

  MiNetworkImage.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    String? imageUrl,
    String? assetPath,
    num? borderRadius,
  })  : imageUrl = ParamDeprecated(imageUrl),
        assetPath = ParamDeprecated(assetPath),
        borderRadius = ParamDeprecated(borderRadius, DoubleHelper.get),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  Widget? buildWidget(BuildContext context) {
    var resolvedBorderRadius = resolveParam(borderRadius) ?? 0;
    var resolvedImageUrl = resolveParam(imageUrl);
    String? finalUrl;
    if (resolvedImageUrl is List && resolvedImageUrl.isNotEmpty) {
      finalUrl = resolvedImageUrl[0];
    } else if (resolvedImageUrl is String) {
      finalUrl = resolvedImageUrl;
    }
    if (finalUrl != null) {
      finalUrl = ImageUrlUtil.resolve(
        url: finalUrl,
        baseUrl: context.read<APIRepository>().baseUrl,
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(resolvedBorderRadius),
        child: (kIsWeb)
            ? Image.network(
                finalUrl,
                loadingBuilder: loadingBuilder,
                errorBuilder: errorBuilder,
                fit: BoxFit.cover,
              )
            : FastCachedImage(
                url: finalUrl,
                loadingBuilder: (context, progress) => FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 0.5,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: CircularProgressIndicator(
                        value: progress.progressPercentage.value,
                        color: resolveColor('accent'),
                      ),
                    ),
                  ),
                ),
                errorBuilder: (context, url, error) =>
                    Image.asset("assets/error.png"),
                fit: BoxFit.cover,
              ),
      );
    }
    var resolvedAssetPath = resolveParam(assetPath);
    if (resolvedAssetPath != null) {
      return Image.asset(
        resolvedAssetPath,
        errorBuilder: errorBuilder,
        fit: BoxFit.cover,
      );
    }
    // TODO: apply similar logic in other widgets
    return null;
  }

  Widget loadingBuilder(
      BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
    if (loadingProgress == null) {
      return child;
    } else {
      return FractionallySizedBox(
        widthFactor: 0.6,
        heightFactor: 0.6,
        child: CircularProgressIndicator(
          color: resolveColor('accent'),
        ),
      );
    }
  }

  Widget errorBuilder(
      BuildContext context, Object? error, StackTrace? stackTrace) {
    return Image.asset("assets/error.png");
  }
}

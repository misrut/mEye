import 'dart:convert';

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
import 'package:shimmer/shimmer.dart';

class MiNetworkImage extends MiStatelessWidgetDeprecated {
  final ParamDeprecated? imageUrl;
  final ParamDeprecated? base64Image;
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
    this.base64Image,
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
    String? base64Image,
  })  : imageUrl = ParamDeprecated(imageUrl),
        assetPath = ParamDeprecated(assetPath),
        borderRadius = ParamDeprecated(borderRadius, DoubleHelper.get),
        base64Image = ParamDeprecated(base64Image),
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

    var resolvedBase64Image = resolveParam(base64Image);
    if (resolvedBase64Image is String && resolvedBase64Image.isNotEmpty) {
      Uint8List imageBytes = base64Decode(resolvedBase64Image);
      return ClipRRect(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        borderRadius: BorderRadius.circular(resolvedBorderRadius),
        child: Image.memory(
          imageBytes,
          fit: BoxFit.cover,
          errorBuilder: errorBuilder,
        ),
      );
    }
    if (resolvedImageUrl is List && resolvedImageUrl.isNotEmpty) {
      finalUrl = resolvedImageUrl[0];
    } else if (resolvedImageUrl is String) {
      finalUrl = resolvedImageUrl;
    }
    if (finalUrl != null) {
      finalUrl = ImageUrlUtil.resolve(
        url: finalUrl,
        apiRepository: context.read<APIRepository>(),
      );
      return ClipRRect(
        clipBehavior: Clip.antiAliasWithSaveLayer,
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
                loadingBuilder: (context, progress) => Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    color: Colors.white,
                  ),
                ),
                errorBuilder: (context, url, error) => Image.asset(
                  "assets/error.png",
                  fit: BoxFit.cover,
                ),
                fit: BoxFit.cover,
              ),
      );
    }
    var resolvedAssetPath = resolveParam(assetPath);
    if (resolvedAssetPath != null) {
      return ClipRRect(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        borderRadius: BorderRadius.circular(resolvedBorderRadius),
        child: Image.asset(
          resolvedAssetPath,
          errorBuilder: errorBuilder,
          fit: BoxFit.cover,
        ),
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
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          color: Colors.white,
        ),
      );
    }
  }

  Widget errorBuilder(
      BuildContext context, Object? error, StackTrace? stackTrace) {
    return ClipRRect(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      borderRadius: BorderRadius.circular(resolveParam(borderRadius) ?? 0),
      child: Image.asset(
        "assets/error.png",
        fit: BoxFit.cover,
      ),
    );
  }
}

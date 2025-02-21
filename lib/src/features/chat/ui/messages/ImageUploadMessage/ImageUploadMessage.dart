import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

import 'ImageUploadMessageCard.dart';

class ImageUploadMessage extends ChatMessageCard {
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
  final Param<double, num>? maxUploadSize;
  final Param<List, List>? allowedExtensions;

  @override
  const ImageUploadMessage({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required super.data,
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
    required super.action, 
    required super.active,
  });

  @override
  EdgeInsets? get cardPadding {
    return null;
  }

  @override
  Widget? buildCardBody(BuildContext context) {
    return ImageUploadMessageCard.builder(ComponentConfig(
      cubit: cubit,
      widgetArgs: widgetArgs,
      config: {
        "padding": padding,
        "margin": margin,
        "alignment": alignment,
        "color": color,
        "width": width,
        "height": height,
        "data": data,
        "active": active,
        "imagePath": imagePath?.value,
        "folderPath": folderPath?.value,
        "public": public?.value,
        "allowMultiple": allowMultiple?.value,
        "maxImages": maxImages?.value,
        "signedUrlApi": signedUrlApi?.value,
        "label": label?.value,
        "description": description?.value,
        "imageTaggingKey": imageTaggingKey?.value,
        "imageTaggingLabel": imageTaggingLabel?.value,
        "imageTaggingTextFieldLabel": imageTaggingTextFieldLabel?.value,
        "localPreview": localPreview?.value,
        "maxUploadSize": maxUploadSize?.value,
        "allowedExtensions": allowedExtensions?.value,
      },
    ));
  }
}

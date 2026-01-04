import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCard.dart';

import 'ImageUploadMessageCard.dart';

class ImageUploadMessage extends ChatMessageCard {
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
  final ParamDeprecated<double, num>? maxUploadSize;
  final ParamDeprecated<List, List>? allowedExtensions;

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

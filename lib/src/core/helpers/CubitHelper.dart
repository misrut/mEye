import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';
import 'package:meye/src/features/chat/cubit/ChatCubit.dart';

class CubitHelper {
  CubitHelper();

  static MiCubit get({
    required Map uiConfig,
    required BuildContext context,
  }) {
    Map<String, MiCubit> componentCubitMap = {
      "defaultPageLayout": GLCubit(context: context),
      "mapPageLayout": MapCubit(context: context),
      "chatPageLayout": ChatCubit(context: context),
    };
    Map<String, MiCubit> pageCubitMap = {
      "default": GLCubit(context: context),
      "map": MapCubit(context: context),
      "chat": ChatCubit(context: context),
    };
    if (uiConfig['feature'] != null) {
      String feature = uiConfig['feature'] ?? "default";
      return pageCubitMap[feature] ??
          _fromRegistry(feature, context) ??
          GLCubit(context: context);
    }
    if (uiConfig['pageLayout'] != null) {
      String pageLayout = uiConfig['component'] ?? "default";
      return pageCubitMap[pageLayout] ??
          _fromRegistry(pageLayout, context) ??
          GLCubit(context: context);
    }
    String component = uiConfig['component'] ?? "defaultPageLayout";
    return componentCubitMap[component] ??
        _fromRegistry(component, context) ??
        GLCubit(context: context);
  }

  /// Lazily builds the extension cubit registered under [key], if any.
  /// Only the selected key's factory is invoked.
  static MiCubit? _fromRegistry(String key, BuildContext context) {
    return MiExtensionRegistry.current.cubits[key]?.call(context);
  }

  // MiCubit getCubit(String pageLayout) =>
  //     pageLayoutCubitMap[pageLayout] as MiCubit;
}

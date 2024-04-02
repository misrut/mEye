import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/core/uiComponents/MapPageLayout/cubit/MapCubit.dart';

class MapPage extends StatefulWidget {
  final String? uiConfig;
  final Map<String, dynamic>? pageArgs;

  const MapPage({
    super.key,
    this.uiConfig,
    this.pageArgs,
  });

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late MapCubit chatCubit;

  @override
  void initState() {
    super.initState();
    chatCubit = MapCubit(context: context);
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] ??= widget.uiConfig;
    return MiPage<MapCubit, MiState>(
      cubit: chatCubit,
      pageArgs: updatedPageArgs,
    );
  }
}

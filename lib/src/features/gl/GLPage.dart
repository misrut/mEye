import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:misrut_core/src/features/gl/cubit/GLCubit.dart';

class GLPage extends StatefulWidget {
  final String? uiConfig;
  final Map<String, dynamic>? pageArgs;

  const GLPage({
    super.key,
    this.uiConfig,
    this.pageArgs,
  });

  @override
  State<GLPage> createState() => _GLPageState();
}

class _GLPageState extends State<GLPage> {
  late GLCubit glCubit;

  @override
  void initState() {
    super.initState();
    glCubit = GLCubit(context: context);
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] ??= widget.uiConfig;
    return MiPage<GLCubit, MiState>(
      cubit: glCubit,
      pageArgs: updatedPageArgs,
    );
  }
}

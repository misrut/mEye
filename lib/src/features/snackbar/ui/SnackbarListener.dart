import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatelessWidgetDeprecated.dart';
import 'package:misrut_core/src/features/snackbar/repositories/SnackbarRepository.dart';
import 'package:misrut_core/src/features/snackbar/ui/MiSnackBar.dart';

class MiSnackbarListener extends MiStatelessWidgetDeprecated {
  final Widget child;

  const MiSnackbarListener({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    super.padding,
    super.margin,
    super.alignment,
    super.color,
    super.width,
    super.height,
    required this.child,
  });

  @override
  Widget buildWidget(BuildContext context) {
    return StreamBuilder(
      stream: context.read<SnackbarRepository?>()?.snackbarStream,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            MiSnackBar.showErrorSnackBar(
                cubit: cubit!, message: snapshot.data!['message']);
          });
        }
        return child;
      },
    );
  }
}

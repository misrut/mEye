import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/PageState.dart';

part 'GLState.dart';

class GLCubit extends MiCubit<GLState> {
  GLCubit({
    required super.context,
  }) : super(GLState.init());

  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    return data;
  }
}

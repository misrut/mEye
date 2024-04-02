import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/models/PageState.dart';

part 'GLState.dart';

class GLCubit extends MiCubit<GLState> {
  GLCubit({
    required super.context,
  }) : super(GLState.init());

  @override
  Future<Map<String, dynamic>> invokeCustomAction({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    return data;
  }
}

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/exception/DoNothingException.dart';
import 'package:misrut_core/src/core/exception/SnackbarException.dart';
import 'package:misrut_core/src/core/exception/ValidationException.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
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

  @override
  void handleError({required Object exception, StackTrace? stackTrace}) {
    if (exception is MiException) {
      if (exception is ValidationException || exception is DoNothingException) {
      } else if (exception is SnackbarException) {
        emit(state.copyWith(
            pageState: PageState.silentError,
            stateMessage: exception.message));
      } else if (exception.message.isNotEmpty) {
        emit(state.copyWith(
            pageState: PageState.silentError,
            stateMessage: exception.message));
      }
      // else {
      //   emit(state.copyWith(
      //       pageState: PageState.silentError,
      //       stateMessage: "Something went wrong!") as T);
      // }
      Future.delayed(const Duration(seconds: 2)).then((value) {
        emit(state.copyWith(
            pageState: PageState.silentSuccess, stateMessage: ""));
      });
    }
  }
}

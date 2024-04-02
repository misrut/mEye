import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

part 'ThemeState.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final ThemeRepository _themeRepository;

  late StreamSubscription _streamSubscription;

  ThemeCubit({
    required ThemeRepository themeRepository,
  })  : _themeRepository = themeRepository,
        super(const ThemeState()) {
    _streamSubscription = _themeRepository.stream.listen(updateTheme);
  }

  void updateTheme(Map<String, dynamic>? themeData) {
    emit(state.copyWith(themeData: themeData));
  }

  @override
  Future<void> close() {
    _streamSubscription.cancel();
    return super.close();
  }
}

import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/repositories/AppRepository.dart';
import 'package:misrut_core/src/features/auth/model/AuthStatus.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/features/drawer/DrawerRepository.dart';
import 'package:misrut_core/src/features/gl/repositories/APIRepository.dart';
import 'package:misrut_core/src/features/gl/repositories/UserRepository.dart';
import 'package:misrut_core/src/features/notification/notifications_repository.dart';

export 'package:misrut_core/src/features/auth/model/AuthStatus.dart';

part 'AppEvent.dart';
part 'AppState.dart';
part 'AppStatus.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final AppRepository _appRepository;
  final APIRepository _apiRepository;
  final UserRepository _userRepository;
  final IAuthRepository? _authRepository;
  final NotificationRepository? _notificationRepository;
  final DrawerRepository? _drawerRepository;

  late StreamSubscription<AppStatus?> _appStatusSubscription;
  late StreamSubscription<AuthStatus?> _authStatusSubscription;

  AppBloc({
    required AppRepository appRepository,
    required APIRepository apiRepository,
    required UserRepository userRepository,
    IAuthRepository? authRepository,
    NotificationRepository? notificationRepository,
    DrawerRepository? drawerRepository,
  })  : _appRepository = appRepository,
        _authRepository = authRepository,
        _apiRepository = apiRepository,
        _userRepository = userRepository,
        _drawerRepository = drawerRepository,
        _notificationRepository = notificationRepository,
        super(const AppState.uninitialized()) {
    on<AppStarted>(_onAppStarted);
    on<SignOut>(_onSignOut);
    on<_AppStatusChanged>(_onAppStatusChanged);
    on<_AuthStatusChanged>(_onAuthStatusChanged);
    _appStatusSubscription = _appRepository.status.listen(
      (status) => add(_AppStatusChanged(appStatus: status)),
    );
    if (_authRepository != null) {
      _authStatusSubscription = _authRepository!.status.listen(
        (status) => add(_AuthStatusChanged(authStatus: status)),
      );
    }
  }

  @override
  Future<void> close() {
    _appStatusSubscription.cancel();
    _authStatusSubscription.cancel();
    return super.close();
  }

  FutureOr<void> _onAppStatusChanged(
      _AppStatusChanged event, Emitter<AppState> emit) async {
    try {
      switch (event.appStatus) {
        case AppStatus.uninitialized:
          emit(state.copyWith(appStatus: AppStatus.uninitialized));
          break;
        case AppStatus.working:
          emit(state.copyWith(appStatus: AppStatus.working));
          break;
        case AppStatus.error:
          emit(state.copyWith(appStatus: AppStatus.error));
          break;
        default:
          break;
      }
    } catch (e) {
      emit(const AppState.error());
    }
  }

  FutureOr<void> _onAuthStatusChanged(
      _AuthStatusChanged event, Emitter<AppState> emit) async {
    try {
      switch (event.authStatus) {
        case AuthStatus.uninitialized:
          emit(state.copyWith(authStatus: AuthStatus.uninitialized));
          break;
        case AuthStatus.unauthenticated:
          _apiRepository.clear();
          _userRepository.clear();
          _notificationRepository?.clear();
          // _drawerRepository?.clear();
          emit(state.copyWith(
            appStatus: AppStatus.working,
            authStatus: AuthStatus.unauthenticated,
          ));
          break;
        case AuthStatus.authenticated:
          await _apiRepository.setTokenFromStorage();
          await _appRepository.getAppConfig();
          await _userRepository.getUserFromAPI();
          _drawerRepository?.getDrawer();
          await _notificationRepository?.sendNotificationToken();
          Map globalData = Map.from(state.globalData);
          globalData['user'] = _userRepository.user;
          emit(state.copyWith(
            appStatus: AppStatus.working,
            authStatus: AuthStatus.authenticated,
            globalData: globalData,
          ));
          break;
        case AuthStatus.error:
          emit(state.copyWith(
            appStatus: AppStatus.error,
            authStatus: AuthStatus.error,
          ));
          break;
        default:
          break;
      }
    } catch (e) {
      emit(state.copyWith(
        appStatus: AppStatus.error,
        authStatus: AuthStatus.error,
      ));
    }
  }

  FutureOr<void> _onAppStarted(AppStarted event, Emitter<AppState> emit) async {
    if (_authRepository == null) {
      emit(state.copyWith(
        authStatus: AuthStatus.unauthenticated,
        appStatus: AppStatus.working,
      ));
    } else {
      _authRepository?.init();
    }
  }

  FutureOr<void> _onSignOut(SignOut event, Emitter<AppState> emit) async {
    _authRepository?.signOut();
  }
}

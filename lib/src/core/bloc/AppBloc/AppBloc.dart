import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/repositories/APIRepository.dart';
import 'package:misrut_core/src/core/repositories/AppRepository.dart';
import 'package:misrut_core/src/core/repositories/IMiReportingRepository.dart';
import 'package:misrut_core/src/core/repositories/IUserRepository.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';
import 'package:misrut_core/src/features/auth/model/AuthStatus.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/features/drawer/DrawerRepository.dart';
import 'package:misrut_core/src/features/location/repositories/IDeliveryRepository.dart';
import 'package:misrut_core/src/features/location/repositories/ILocationRepository.dart';
import 'package:misrut_core/src/features/notification/repositories/NotificationRepository.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';
import 'package:path_provider/path_provider.dart';

export 'package:misrut_core/src/features/auth/model/AuthStatus.dart';

part 'AppEvent.dart';
part 'AppState.dart';
part 'AppStatus.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final AppRepository _appRepository;
  final APIRepository _apiRepository;
  final IUserRepository _userRepository;
  final StorageRepository _storageRepository;
  final IAuthRepository? _authRepository;
  final NotificationRepository? _notificationRepository;
  final DrawerRepository? _drawerRepository;
  final ILocationRepository? _locationRepository;
  final IDeliveryRepository? _deliveryRepository;
  final IMiReportingRepository? _reportingRepository;
  final ThemeRepository? _themeRepository;

  late StreamSubscription<AppStatus?> _appStatusSubscription;
  late StreamSubscription<AuthStatus?> _authStatusSubscription;
  late StreamSubscription<LocationStatus?> _locationStatusSubscription;

  AppBloc({
    required AppRepository appRepository,
    required APIRepository apiRepository,
    required IUserRepository userRepository,
    required StorageRepository storageRepository,
    IAuthRepository? authRepository,
    NotificationRepository? notificationRepository,
    DrawerRepository? drawerRepository,
    ILocationRepository? locationRepository,
    IDeliveryRepository? deliveryRepository,
    IMiReportingRepository? reportingRepository,
    ThemeRepository? themeRepository,
  })  : _appRepository = appRepository,
        _apiRepository = apiRepository,
        _userRepository = userRepository,
        _storageRepository = storageRepository,
        _authRepository = authRepository,
        _notificationRepository = notificationRepository,
        _drawerRepository = drawerRepository,
        _locationRepository = locationRepository,
        _deliveryRepository = deliveryRepository,
        _reportingRepository = reportingRepository,
        _themeRepository = themeRepository,
        super(const AppState.uninitialized()) {
    on<AppStarted>(_onAppStarted);
    on<SignOut>(_onSignOut);
    on<_AppStatusChanged>(_onAppStatusChanged);
    on<_AuthStatusChanged>(_onAuthStatusChanged);
    on<_LocationStatusChanged>(_onLocationStatusChanged);
    _appStatusSubscription = _appRepository.statusStream.listen(
      (status) => add(_AppStatusChanged(appStatus: status)),
    );
    if (_locationRepository != null) {
      _locationStatusSubscription = _locationRepository!.statusStream.listen(
        (status) => add(_LocationStatusChanged(locationStatus: status)),
      );
    }
    if (_authRepository != null) {
      _authStatusSubscription = _authRepository!.status.listen(
        (status) => add(_AuthStatusChanged(authStatus: status)),
      );
    }
  }

  AppRepository get appRepository => _appRepository;

  @override
  Future<void> close() {
    _appStatusSubscription.cancel();
    _authStatusSubscription.cancel();
    _locationStatusSubscription.cancel();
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
          _storageRepository.init();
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
          _appRepository.clear();
          _userRepository.clear();
          _storageRepository.clear();
          _notificationRepository?.clear();
          _drawerRepository?.clear();
          _deliveryRepository?.clear();
          emit(state.copyWith(
            authStatus: AuthStatus.unauthenticated,
          ));
          _appRepository.working();
          break;
        case AuthStatus.authenticated:
          await _apiRepository.setTokenFromStorage();
          await _appRepository.getAppConfig();
          await _userRepository.getUserFromAPI();
          _drawerRepository?.init(
              drawerConfig: _appRepository.appConfig?['drawer']);
          _themeRepository?.setTheme(_appRepository.appConfig?['theme']);
          if (!kIsWeb) {
            await _notificationRepository?.init();
          }
          Map globalData = Map.from(state.globalData);
          globalData['user'] = _userRepository.user;
          // TODO: get from env
          if (globalData['user'] != null) {
            globalData['user']['baseUrl'] = _apiRepository.apiBaseUrl;
          }
          emit(state.copyWith(
            authStatus: AuthStatus.authenticated,
            globalData: globalData,
            appConfig: _appRepository.appConfig,
          ));
          await _locationRepository?.init();
          await _deliveryRepository?.init();
          _appRepository.working();
          break;
        case AuthStatus.error:
          emit(state.copyWith(
            appStatus: AppStatus.error,
            authStatus: AuthStatus.error,
          ));
          _appRepository.error();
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

  FutureOr<void> _onLocationStatusChanged(
      _LocationStatusChanged event, Emitter<AppState> emit) async {
    try {
      if (event.locationStatus == LocationStatus.error) {
        emit(state.copyWith(
          appStatus: AppStatus.error,
          locationStatus: LocationStatus.error,
        ));
      } else {
        emit(state.copyWith(locationStatus: event.locationStatus));
      }
    } catch (e) {
      emit(state.copyWith(
          appStatus: AppStatus.error, locationStatus: LocationStatus.error));
    }
  }

  FutureOr<void> _onAppStarted(AppStarted event, Emitter<AppState> emit) async {
    if (!kIsWeb) {
      String storageLocation = (await getApplicationDocumentsDirectory()).path;
      await FastCachedImageConfig.init(
          subDir: storageLocation, clearCacheAfter: const Duration(days: 7));
    }
    Map globalData = Map.from(state.globalData);
    globalData['publicBaseUrl'] = _apiRepository.publicBaseUrl;
    globalData['assetBaseUrl'] = _apiRepository.assetBaseUrl;
    globalData['apiBaseUrl'] = _apiRepository.apiBaseUrl;
    if (_authRepository == null) {
      await _appRepository.getAppConfig();
      _drawerRepository?.init(
          drawerConfig: _appRepository.appConfig?['drawer']);
      _themeRepository?.setTheme(_appRepository.appConfig?['theme']);
      emit(state.copyWith(
        authStatus: AuthStatus.unauthenticated,
        appConfig: _appRepository.appConfig,
        globalData: globalData,
      ));
      _locationRepository?.init();
      _appRepository.working();
    } else {
      await _appRepository.getAppConfig();
      emit(state.copyWith(
        appConfig: _appRepository.appConfig,
        appStatus: AppStatus.working,
        globalData: globalData,
      ));
      _authRepository?.init();
    }
  }

  FutureOr<void> _onSignOut(SignOut event, Emitter<AppState> emit) async {
    _authRepository?.signOut();
  }
}

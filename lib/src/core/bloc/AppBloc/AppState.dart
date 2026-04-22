part of 'AppBloc.dart';

class AppState extends Equatable {
  final Map globalData;
  final Map? appConfig;
  final AppStatus appStatus;
  final AuthStatus? authStatus;
  final LocationStatus? locationStatus;

  const AppState._({
    this.globalData = const {},
    this.appConfig,
    this.appStatus = AppStatus.uninitialized,
    this.authStatus = AuthStatus.uninitialized,
    this.locationStatus,
  }) : super();

  Map? get user => globalData['user'];

  const AppState.uninitialized() : this._(appStatus: AppStatus.uninitialized);

  const AppState.working({Map globalData = const {}, Map? appConfig})
      : this._(
            appStatus: AppStatus.working,
            globalData: globalData,
            appConfig: appConfig);

  const AppState.error() : this._(appStatus: AppStatus.error);

  AppState copyWith({
    Map? globalData,
    Map? appConfig,
    AppStatus? appStatus,
    AuthStatus? authStatus,
    LocationStatus? locationStatus,
  }) {
    return AppState._(
      globalData: globalData ?? this.globalData,
      appConfig: appConfig ?? this.appConfig,
      appStatus: appStatus ?? this.appStatus,
      authStatus: authStatus ?? this.authStatus,
      locationStatus: locationStatus ?? this.locationStatus,
    );
  }

  @override
  List<Object?> get props => [globalData, appConfig, appStatus, authStatus, locationStatus];
}

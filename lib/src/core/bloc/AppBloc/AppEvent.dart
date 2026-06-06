part of 'AppBloc.dart';

abstract class AppEvent extends Equatable {
  const AppEvent([List props = const []]) : super();
}

class _AppStatusChanged extends AppEvent {
  final AppStatus? appStatus;

  const _AppStatusChanged({
    required this.appStatus,
  });

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [appStatus];
}

class _AuthStatusChanged extends AppEvent {
  final AuthStatus? authStatus;

  const _AuthStatusChanged({
    required this.authStatus,
  });

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [authStatus];
}

class _LocationStatusChanged extends AppEvent {
  final LocationStatus? locationStatus;

  const _LocationStatusChanged({
    required this.locationStatus,
  });

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [locationStatus];
}

class AppStarted extends AppEvent {
  const AppStarted();

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [];
}

class SignOut extends AppEvent {
  const SignOut();

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => [];
}


import 'dart:async';
import 'package:misrut_core/src/features/auth/model/AuthStatus.dart';
import 'package:misrut_core/src/core/repositories/StorageRepository.dart';

abstract class IAuthRepository {
  final StorageRepository storageRepository;
  final controller = StreamController<AuthStatus?>.broadcast();

  IAuthRepository({
    required this.storageRepository,
  });

  Stream<AuthStatus?> get status => controller.stream;

  void updateStatus(AuthStatus newStatus) {
    controller.sink.add(newStatus);
  }

  void init() async {
    // controller.sink.add(AuthStatus.authenticated);p
    if (await isSignedIn()) {
      controller.sink.add(AuthStatus.authenticated);
    } else {
      controller.sink.add(AuthStatus.unauthenticated);
    }
  }

  FutureOr<bool> isSignedIn();

  FutureOr<Map> signIn();

  Future<void> completeSignIn({String? userId, String? token}) async {
    if (userId != null) {
      await storageRepository.write(key: 'USER_ID', value: userId);
    }
    if (token != null) {
      await storageRepository.write(key: 'TOKEN', value: token);
    }
    controller.sink.add(AuthStatus.authenticated);
  }

  FutureOr<void> signOut();

  void completeSignOut() async {
    controller.sink.add(AuthStatus.unauthenticated);
  }
}

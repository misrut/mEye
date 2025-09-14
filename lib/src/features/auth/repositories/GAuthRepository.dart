import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';

class GAuthRepository extends IAuthRepository {
  // 1. Use the singleton instance provided by the package
  final GoogleSignIn googleSignIn = GoogleSignIn.instance;
  final List<String> _scopes;
  final String? serverClientId;
  // 2. Add a flag to track initialization status
  bool _isInitialized = false;

  // 3. The constructor is now simpler for mobile platforms
  GAuthRepository({
    required super.storageRepository,
    List<String> scopes = const [],
    this.serverClientId,
  }) : _scopes = scopes;

  /// 4. New helper method to handle asynchronous initialization
  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await googleSignIn.initialize(
        serverClientId: serverClientId,
      );
      _isInitialized = true;
    }
  }

  @override
  Future<bool> isSignedIn() async {
    await _ensureInitialized();

    bool userIdInStorage =
        await super.storageRepository.get(key: 'USER_ID') != null;
    if (!userIdInStorage) {
      return false;
    }
    // 5. Replace `isSignedIn()` with `attemptLightweightAuthentication()`
    final result = googleSignIn.attemptLightweightAuthentication(
      reportAllExceptions: true,
    );
    GoogleSignInAccount? account;
    if (result is Future<GoogleSignInAccount?>) {
      account = await result;
    } else {
      account = result;
    }

    return account != null && userIdInStorage;
  }

  @override
  Future<Map<String, dynamic>> signIn() async {
    await _ensureInitialized();

    // 6. Replace `signIn()` with `authenticate()` for interactive sign-in
    final GoogleSignInAccount? account = await googleSignIn.authenticate(
      scopeHint: _scopes,
    );

    if (account == null) {
      throw MiException(errorCode: 'MIS-UI-AUTH-CANCELLED');
    }

    final GoogleSignInAuthentication googleAuth = await account.authentication;
    final String? idToken = googleAuth.idToken;

    if (idToken != null) {
      // Your logic for parsing user info remains the same
      List<String>? nameParts = account.displayName?.split(" ");
      return {
        'FIRST_NAME': nameParts?.first ?? '',
        'LAST_NAME': (nameParts != null && nameParts.length > 1)
            ? nameParts.sublist(1).join(' ')
            : '',
        'EMAIL': account.email,
        'ID_TOKEN': idToken,
      };
    }

    throw MiException(errorCode: 'MIS-UI-AUTH-FAIL');
  }

  @override
  Future<void> signOut() async {
    await _ensureInitialized();
    await googleSignIn.signOut();
    completeSignOut();
  }

  Future<String> getIdToken() async {
    await _ensureInitialized();

    // Also update this method to use the new non-interactive check
    final result = googleSignIn.attemptLightweightAuthentication();
    GoogleSignInAccount? account;
    if (result is Future<GoogleSignInAccount?>) {
      account = await result;
    } else {
      account = result;
    }

    if (account != null) {
      final GoogleSignInAuthentication googleAuth =
          await account.authentication;
      final String? idToken = googleAuth.idToken;
      if (idToken != null) {
        return idToken;
      }
    }
    throw MiException(errorCode: 'MIS-UI-AUTH-NO-TOKEN');
  }
}

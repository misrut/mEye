import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';

class GAuthRepository extends IAuthRepository {
  GoogleSignIn googleSignIn;

  GAuthRepository({
    required super.storageRepository,
    String? clientId,
    List<String> scopes = const [],
  }) : googleSignIn = GoogleSignIn(
          scopes: scopes,
          clientId: clientId,
        );

  @override
  Future<bool> isSignedIn() async {
    bool googleSignedIn = await googleSignIn.isSignedIn();
    bool userIdInStorage =
        await super.storageRepository.get(key: 'USER_ID') != null;
    return googleSignedIn && userIdInStorage;
  }

  @override
  Future<Map> signIn() async {
    GoogleSignInAccount? account;
    account = (kIsWeb)
        ? await googleSignIn.signInSilently()
        : await googleSignIn.signIn();
    if (kIsWeb && account == null) {
      account = await googleSignIn.signIn();
    }
    if (account != null) {
      GoogleSignInAuthentication googleAuth = await account.authentication;
      String? idToken = googleAuth.idToken;
      if (idToken != null) {
        Map<String, dynamic> accountInfo = {};
        List<String>? name = account.displayName?.split(" ");
        accountInfo["FIRST_NAME"] = name?[0];
        accountInfo["MIDDLE_NAME"] = "";
        accountInfo["LAST_NAME"] = name?.sublist(1).join(' ');
        accountInfo["EMAIL"] = account.email;
        accountInfo["ID_TOKEN"] = idToken;
        return accountInfo;
      }
    }
    throw MiException(errorCode: 'MIS-UI-AUTH-FAIL');
  }

  Future<String> getIdToken() async {
    GoogleSignInAccount? account = googleSignIn.currentUser;
    if (account != null) {
      GoogleSignInAuthentication googleAuth = await account.authentication;
      String? idToken = googleAuth.idToken;
      if (idToken != null) {
        return idToken;
      }
    }
    throw MiException(errorCode: 'MIS-UI-AUTH-FAIL');
  }

  @override
  void signOut() async {
    await googleSignIn.signOut();
    completeSignOut();
  }
}

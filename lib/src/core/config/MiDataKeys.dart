import 'package:flutter/foundation.dart';

/// Injectable, immutable key schema for the identity / session data mEye
/// reads and writes. The defaults equal the literals mEye used before this
/// class existed.
///
/// IMPORTANT: [userStorageKey] and [tokenStorageKey] are secure-storage keys.
/// Changing them logs every installed user out.
@immutable
class MiDataKeys {
  /// Response / request key holding the user id.
  final String userId;

  /// Response key holding the merchant id.
  final String merchId;

  /// Response key holding the user's role inside the merchant.
  final String merchRole;

  /// Response key holding the user type.
  final String userType;

  /// Response key holding the merchant type.
  final String merchantType;

  /// Secure-storage key under which the user id is persisted.
  final String userStorageKey;

  /// Secure-storage key under which the auth token is persisted.
  final String tokenStorageKey;

  /// API envelope key holding the payload.
  final String responseDataKey;

  /// API path the current-user request is posted to.
  final String userApiPath;

  /// `/gl` workflow used to fetch the current user.
  final String userWorkflow;

  /// `/gl` action used to fetch the current user.
  final String getUserDetailsAction;

  const MiDataKeys({
    this.userId = 'USER_ID',
    this.merchId = 'MERCH_ID',
    this.merchRole = 'MERCH_ROLE',
    this.userType = 'USER_TYPE',
    this.merchantType = 'MERCHANT_TYPE',
    this.userStorageKey = 'USER_ID',
    this.tokenStorageKey = 'TOKEN',
    this.responseDataKey = 'DATA',
    this.userApiPath = '/gl',
    this.userWorkflow = 'user',
    this.getUserDetailsAction = 'getUserDetails',
  });

  /// The default schema (identical to the pre-existing literals).
  static const MiDataKeys defaults = MiDataKeys();
}

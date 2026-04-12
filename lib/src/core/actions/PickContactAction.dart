import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/cubit/MiCubit.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class PickContactAction extends MiAction {
  static const String actionType = 'pickContact';

  const PickContactAction();

  @override
  Future<Map> execute(
    MiCubit cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    ph.PermissionStatus status = await ph.Permission.contacts.status;

    if (!status.isGranted) {
      await ph.Permission.contacts.request();
    }

    status = await ph.Permission.contacts.status;

    if (status.isGranted) {
      String? contactId;
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        contactId = await FlutterContacts.native.showPicker();
      }
      final Contact? contact = contactId == null
          ? null
          : await FlutterContacts.get(
              contactId,
              properties: {ContactProperty.phone},
            );

      if (contact != null) {
        String name = contact.displayName ?? '';
        String phone = "";

        if (contact.phones.isNotEmpty) {
          String rawPhone = contact.phones.first.number;

          String digits = rawPhone.replaceAll(RegExp(r'[^\d]'), '');

          if (digits.length >= 10) {
            phone = digits.substring(digits.length - 10);
          } else {
            phone = digits;
          }
        }

        if (action['nameKey'] != null) {
          updateValue(
            key: action['nameKey'],
            value: name,
            data: data,
            widgetArgs: widgetArgs,
          );
        }

        if (action['phoneKey'] != null) {
          updateValue(
            key: action['phoneKey'],
            value: phone,
            data: data,
            widgetArgs: widgetArgs,
          );
        }
      }
    }

    return data;
  }
}

import 'dart:async';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:permission_handler/permission_handler.dart';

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
    PermissionStatus status = await Permission.contacts.status;

    if (!status.isGranted) {
      await Permission.contacts.request();
    }

    status = await Permission.contacts.status;

    if (status.isGranted) {
      final Contact? contact = await FlutterContacts.openExternalPick();

      if (contact != null) {
        String name = contact.displayName;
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

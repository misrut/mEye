import 'dart:async';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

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
    if (await FlutterContacts.requestPermission()) {
      
      final Contact? contact = await FlutterContacts.openExternalPick();

      if (contact != null) {
        String name = contact.displayName;
        String phone = "";
        if (contact.phones.isNotEmpty) {
          phone = contact.phones.first.number;
        }
        if (action['nameKey'] != null) {
          updateValue(
            key: action['nameKey'],
            value: name,
            data: data,
            widgetArgs: widgetArgs,
          );
        }

        // 4. Update Phone in Data (if key provided in action)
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

    // 5. Return the modified data map so the Cubit can emit the new state
    return data;
  }
}
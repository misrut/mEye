import 'dart:async';
import 'package:client_information/client_information.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:universal_html/js.dart' as js;

class CaptureBrowserData extends MiAction {
  static const String actionType = 'captureBrowserData';

  const CaptureBrowserData();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Cast the Object? values from js.context to String?
    String? userAgent = js.context['userAgent'] as String?;
    String? fingerprint = js.context['fingerprint'] as String?;
    ClientInformation clientInformation = await ClientInformation.fetch();
    print("client info : ${clientInformation.osName}");

    // print("platform is IOS : ${Platform.isIOS}");
    // print("platform is Android : ${Platform.isAndroid}");

    print('Fingerprint: $fingerprint');
    print('User-Agent: $userAgent');

      String platformKey = action['platformKey'] ?? 'platform';
      updateValue(
        key: platformKey,
        value: clientInformation.osName,
        data: data,
        widgetArgs: widgetArgs,
      );
    
      if (userAgent != null) {
      String userAgentKey = action['userAgentKey'] ?? 'userAgent';
      updateValue(
        key: userAgentKey,
        value: userAgent,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    if (fingerprint != null) {
      String fingerprintKey = action['fingerprintKey'] ?? 'fingerprint';
      updateValue(
        key: fingerprintKey,
        value: fingerprint,
        data: data,
        widgetArgs: widgetArgs,
      );
    }

    return data;
  }
}

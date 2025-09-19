import 'dart:async';
// import 'package:fk_user_agent/fk_user_agent.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class CaptureUserAgentMobile extends MiAction {
  static const String actionType = 'captureUserAgentMobile';

  const CaptureUserAgentMobile();

  @override
  FutureOr<Map> execute(
    MiCubit<MiState> cubit,
    Map? widgetArgs,
    Map action,
    Map data,
  ) async {
    // Initialize FkUserAgent and fetch the user agent
    // await FkUserAgent.init();
    // String? mobileUserAgent =
    //     FkUserAgent.webViewUserAgent ?? FkUserAgent.userAgent;
    // print('Mobile User-Agent: $mobileUserAgent');

    // String platform = "unknown"; // Default platform value
    // String osVersion = "unknown"; // Default OS version

    // // Determine platform and extract OS version
    // if (mobileUserAgent != null) {
    //   if (mobileUserAgent.contains('Android')) {
    //     platform = "android";
    //     final versionMatch =
    //         RegExp(r'Android\s([0-9\.]+)').firstMatch(mobileUserAgent);
    //     if (versionMatch != null) {
    //       osVersion = versionMatch.group(1)!;
    //     }
    //   } else if (mobileUserAgent.contains('iPhone') ||
    //       mobileUserAgent.contains('iOS')) {
    //     platform = "ios";
    //     final versionMatch =
    //         RegExp(r'OS\s([0-9_]+)').firstMatch(mobileUserAgent);
    //     if (versionMatch != null) {
    //       osVersion = versionMatch.group(1)!.replaceAll('_', '.');
    //     }
    //   }

    //   String mobileUserAgentKey =
    //       action['mobileUserAgentKey'] ?? 'mobileUserAgent';
    //   String osVersionKey = action['osVersionKey'] ?? 'osVersion';

    //   // Store platform and OS version in data
    //   updateValue(
    //     key: mobileUserAgentKey,
    //     value: platform,
    //     data: data,
    //     widgetArgs: widgetArgs,
    //   );

    //   updateValue(
    //     key: osVersionKey,
    //     value: osVersion,
    //     data: data,
    //     widgetArgs: widgetArgs,
    //   );
    // }

    return data;
  }
}

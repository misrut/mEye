import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';

class MiSnackBar {
  static EdgeInsets _getMargin(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double margin = 16;
    if (width > 500) {
      margin = (width - 500) / 2;
    }
    return EdgeInsets.symmetric(
      horizontal: margin,
      vertical: 16,
    );
    // return const EdgeInsets.all(16);
  }

  static void showLoadingSnackBar({
    required MiCubit cubit,
    String message = 'Loading...',
  }) {
    Color? Function(String) resolveColor = cubit.themeRepository.helper.get;
    ScaffoldMessenger.of(cubit.context).clearSnackBars();
    ScaffoldMessenger.of(cubit.context).showSnackBar(
      SnackBar(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: _getMargin(cubit.context),
        behavior: SnackBarBehavior.floating,
        backgroundColor: resolveColor('surface'),
        duration: const Duration(seconds: 30),
        content: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  color: resolveColor('onPrimaryContainer'),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                color: resolveColor('primary'),
                strokeWidth: 3,
              ),
            )
          ],
        ),
        action: null,
      ),
    );
  }

  static void showErrorSnackBar({
    required MiCubit cubit,
    required String message,
  }) {
    Color? Function(String) resolveColor = cubit.themeRepository.helper.get;
    ScaffoldMessenger.of(cubit.context).clearSnackBars();
    ScaffoldMessenger.of(cubit.context).showSnackBar(
      SnackBar(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: _getMargin(cubit.context),
        behavior: SnackBarBehavior.floating,
        backgroundColor: resolveColor('errorContainer'),
        // duration: const Duration(seconds: 5),
        content: Row(
          children: [
            Icon(
              Icons.error,
              size: 24,
              color: resolveColor('error'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  color: resolveColor('error'),
                  fontWeight: FontWeight.w400,
                ),
              ),
            )
          ],
        ),
        action: SnackBarAction(
          label: 'OK',
          textColor: resolveColor('error'),
          onPressed: () {},
        ),
      ),
    );
  }
}

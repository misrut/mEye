import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:misrut_core/src/core/uiShared/MiErrorPage.dart';
import 'package:misrut_core/src/core/uiShared/MiLoadingPage.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

abstract class MiWrapper extends StatelessWidget {
  final Widget child;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const MiWrapper({
    super.key,
    required this.child,
    this.loadingWidget,
    this.errorWidget,
  });

  Widget defaultLoadingWidget() => const MiLoadingPage();
  
  Widget defaultErrorWidget(BuildContext context) {
    ThemeRepository theme = context.read<ThemeRepository>();
    return MiErrorPage(
      refresh: () {
        context.read<AppBloc>().add(const AppStarted());
      },
      refreshLabel: 'Try Again',
      bottomWidget: () {
        if (context.read<IAuthRepository?>() == null) {
          return const SizedBox.shrink();
        }
        return GestureDetector(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.exit_to_app,
                size: 20,
                color: theme.get('primary'),
              ),
              const SizedBox(width: 8),
              Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 18,
                  color: theme.get('primary'),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          onTap: () {
            context.read<AppBloc>().add(const SignOut());
          },
        );
      },
    );
  }
}

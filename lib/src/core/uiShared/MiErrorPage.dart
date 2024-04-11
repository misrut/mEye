import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

class MiErrorPage extends StatelessWidget {
  final void Function()? refresh;
  final String? refreshLabel;
  final Widget Function()? bottomWidget;

  static const String name = 'error';
  static const String path = '/$name';

  const MiErrorPage({
    Key? key,
    this.refresh,
    this.refreshLabel,
    this.bottomWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeRepository theme = context.read<ThemeRepository>();
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const Spacer(),
            Text(
              'Uh-Oh',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: theme.get('primary'),
              ),
            ),
            SizedBox(
              width: 230,
              child: Text(
                'Looks like something went wrong....',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: theme.get('primary'),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: refresh,
              child: Text(
                refreshLabel ?? 'Try again',
                style: TextStyle(
                  fontSize: 16,
                  color: theme.get('onPrimary'),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
            (bottomWidget != null)
                ? bottomWidget!()
                : const SizedBox.shrink(),
            const SizedBox(height: 24)
          ],
        ),
      ),
    );
  }
}

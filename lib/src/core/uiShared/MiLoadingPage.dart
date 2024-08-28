import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

class MiLoadingPage extends StatelessWidget {
  final double? size;

  static String name = 'loading';
  static String path = '/$name';

  const MiLoadingPage({Key? key, this.size}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeRepository theme = context.read<ThemeRepository>();
    return SafeArea(
      child: Scaffold(
        backgroundColor: theme.get('bgColor'),
        body: SizedBox(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Center(
            child: SpinKitCircle(
              size: size ?? 120,
              color: theme.get('primary'),
            ),
          ),
        ),
      ),
    );
  }
}

class MiLoadingSmall extends StatelessWidget {
  final double size;

  const MiLoadingSmall({double? size, Key? key})
      : size = size ?? 100,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeRepository theme = context.read<ThemeRepository>();
    return Container(
      padding: const EdgeInsets.all(5),
      child: SpinKitCircle(
        size: size,
        color: theme.get('primary'),
      ),
    );
  }
}

class MiLoadingSmallNew extends StatelessWidget {
  final double size;

  const MiLoadingSmallNew({
    double? size,
    Key? key,
  })  : size = size ?? 75,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeRepository theme = context.read<ThemeRepository>();
    return Container(
      padding: const EdgeInsets.all(5),
      child: LoadingAnimationWidget.fourRotatingDots(
        size: size,
        color: theme.get('primary') ?? Colors.white,
      ),
    );
  }
}

// class CustomPopUp extends StatelessWidget {
//   final BoxConstraints constraints;
//   final String message;
//   final bool loading;

//   const CustomPopUp({
//     super.key,
//     required this.constraints,
//     required this.message,
//     this.loading = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     ThemeRepository theme = context.read<ThemeRepository>();
//     return Container(
//       height: constraints.maxHeight,
//       width: constraints.maxWidth,
//       color: Colors.black.withOpacity(0.35),
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//       alignment: Alignment.bottomCenter,
//       child: Container(
//         decoration: BoxDecoration(
//           color: theme.get('bgColor'),
//           borderRadius: BorderRadius.circular(14),
//         ),
//         // width: 500,
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           // mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               message,
//               style: TextStyle(
//                 fontSize: 16,
//                 color: theme.get('onSurface'),
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//             const Spacer(),
//             loading
//                 ? SizedBox(
//                     height: 24,
//                     width: 24,
//                     child: CircularProgressIndicator(
//                       color: theme.get('primary'),
//                       strokeWidth: 3,
//                     ),
//                   )
//                 : const SizedBox.shrink(),
//           ],
//         ),
//       ),
//     );
//   }
// }

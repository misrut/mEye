import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/features/gl/GLPage.dart';
import 'package:go_router/go_router.dart';

class MyRouter {
  const MyRouter();

  static GoRouter get router {
    if (kIsWeb) {
      return webRouter;
    }
    return appRouter;
  }

  static GoRouter get webRouter => GoRouter(
        initialLocation: '/',
        routes: [
          ShellRoute(
            builder: (context, state, child) {
              // FlutterNativeSplash.remove();
              // return WebWrapper(child: child);
              return child;
            },
            routes: [
              GoRoute(
                path: '/:URL',
                builder: (context, state) =>
                    GLPage(pageArgs: state.pathParameters),
              ),
            ],
          ),
        ],
        errorBuilder: (context, state) {
          // FlutterNativeSplash.remove();
          return const Placeholder();
        },
      );

  static GoRouter get appRouter => GoRouter(
        initialLocation: '/',
        routes: [
          // ShellRoute(
          //   builder: (context, state, child) {
          //     ScreenUtil.init(context, designSize: const Size(414, 896));
          //     FlutterNativeSplash.remove();
          //     return MediaQuery(
          //       data: MediaQuery.of(context).copyWith(
          //           textScaleFactor: MediaQuery.of(context).size.width / 414),
          //       child: child,
          //     );
          //   },
          //   routes: [
          //     GoRoute(
          //       path: '/',
          //       redirect: (context, state) {
          //         return HomePage.path;
          //       },
          //     ),
          //     ShellRoute(
          //       builder: (context, state, child) {
          //         return Wrapper(child: child);
          //       },
          //       routes: [
          //         GoRoute(
          //           name: MerchantPage.name,
          //           path: MerchantPage.path,
          //           builder: (context, state) =>
          //               MerchantPage(data: state.queryParameters),
          //         ),
          //         GoRoute(
          //           name: HomePage.name,
          //           path: HomePage.path,
          //           builder: (context, state) => const HomePage(),
          //         ),
          //         GoRoute(
          //           name: OrderDetailsPage.name,
          //           path: OrderDetailsPage.path,
          //           builder: (context, state) =>
          //               OrderDetailsPage(data: state.pathParameters),
          //         ),
          //       ],
          //     ),
          //     GoRoute(
          //       path: '/:UNIQUE_CRED',
          //       redirect: (context, state) {
          //         return Uri(
          //                 path: MerchantPage.path,
          //                 queryParameters: state.pathParameters)
          //             .toString();
          //       },
          //     ),
          //   ],
          // ),
        ],
      );
}

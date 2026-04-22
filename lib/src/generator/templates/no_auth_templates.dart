class NoAuthTemplates {
  static const String mainTemplate = r"""
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';
import 'package:{{projectPackageName}}/app.dart';
import 'package:{{projectPackageName}}/theme/theme.dart';
import 'package:{{projectPackageName}}/repositories/MyAPIRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyUserRepository.dart';

import 'app_config/generated/app_config.g.dart';

enum BuildEnv { prod, alpha, local }

/// Default to local so a generated app runs against localhost out of the box.
BuildEnv buildEnv = BuildEnv.local;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  StorageRepository storageRepository = StorageRepository();
  PopupRepository popupRepository = PopupRepository();

  MyAPIRepository myApiRepository = MyAPIRepository(
    storageRepository: storageRepository,
    apiBaseUrls: {
      BuildEnv.prod.name: 'https://api.example.com/',
      BuildEnv.alpha.name: 'https://api-staging.example.com/',
      BuildEnv.local.name: 'http://localhost:8000',
    },
    apiBaseUrlPath: '/api/v1/',
    apiBaseUrlName: buildEnv.name,
    assetBaseUrls: {
      BuildEnv.prod.name: 'https://api.example.com',
      BuildEnv.alpha.name: 'https://api-staging.example.com',
      BuildEnv.local.name: 'http://localhost:8000',
    },
    assetBaseUrlPath: '/assets',
    assetBaseUrlName: buildEnv.name,
    publicBaseUrls: {
      BuildEnv.prod.name: 'https://api.example.com',
      BuildEnv.alpha.name: 'https://api-staging.example.com',
      BuildEnv.local.name: 'http://localhost:8000',
    },
    publicBaseUrlPath: '',
    publicBaseUrlName: buildEnv.name,
    timeout: 45,
    tokenKey: 'Authorization',
  );

  AppRepository appRepository = AppRepository(
    apiRepository: myApiRepository,
    getAppConfig: (APIRepository apiRepository) async {
      if (buildEnv == BuildEnv.alpha) {
        final dynamic res = await apiRepository.post(
          path: '/get-app-config',
          data: {
            'service': '{{appServiceKey}}',
            'feature': 'baseApp',
            'platform': 'android',
          },
        );
        if (res is Map &&
            res['data'] is Map &&
            (res['data'] as Map)['data'] != null) {
          return (res['data'] as Map)['data'] as Map;
        }
      }
      return jsonDecode(app_configPageJson)['data'] as Map;
    },
  );

  MyUserRepository myUserRepository = MyUserRepository(
    apiRepository: myApiRepository,
    storageRepository: storageRepository,
  );
  ThemeRepository themeRepository = ThemeRepository(theme: MyTheme());
  DrawerRepository drawerRepository = DrawerRepository();

  runApp(MyApp(
    appRepository: appRepository,
    myApiRepository: myApiRepository,
    myUserRepository: myUserRepository,
    storageRepository: storageRepository,
    themeRepository: themeRepository,
    drawerRepository: drawerRepository,
    popupRepository: popupRepository,
  ));
}
""";

  static const String appTemplate = r"""
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';
import 'package:{{projectPackageName}}/repositories/MyAPIRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyUserRepository.dart';
import 'package:{{projectPackageName}}/router/router.dart';

class MyApp extends StatefulWidget {
  final AppRepository appRepository;
  final MyAPIRepository myApiRepository;
  final MyUserRepository myUserRepository;
  final StorageRepository storageRepository;
  final ThemeRepository themeRepository;
  final DrawerRepository drawerRepository;
  final PopupRepository popupRepository;

  const MyApp({
    super.key,
    required this.appRepository,
    required this.myApiRepository,
    required this.myUserRepository,
    required this.storageRepository,
    required this.themeRepository,
    required this.drawerRepository,
    required this.popupRepository,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppRepository _appRepository;
  late final MyAPIRepository _myApiRepository;
  late final MyUserRepository _myUserRepository;
  late final StorageRepository _storageRepository;
  late final ThemeRepository _themeRepository;
  late final DrawerRepository _drawerRepository;
  late final PopupRepository _popupRepository;
  late final GoRouter router;

  @override
  void initState() {
    super.initState();
    _appRepository = widget.appRepository;
    _myApiRepository = widget.myApiRepository;
    _myUserRepository = widget.myUserRepository;
    _storageRepository = widget.storageRepository;
    _themeRepository = widget.themeRepository;
    _drawerRepository = widget.drawerRepository;
    _popupRepository = widget.popupRepository;
    router = MyRouter().router;
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppRepository>.value(value: _appRepository),
        RepositoryProvider<APIRepository>.value(value: _myApiRepository),
        RepositoryProvider<MyAPIRepository>.value(value: _myApiRepository),
        RepositoryProvider<IUserRepository>.value(value: _myUserRepository),
        RepositoryProvider<MyUserRepository>.value(value: _myUserRepository),
        RepositoryProvider<StorageRepository>.value(value: _storageRepository),
        RepositoryProvider<ThemeRepository>.value(value: _themeRepository),
        RepositoryProvider<DrawerRepository>.value(value: _drawerRepository),
        RepositoryProvider<PopupRepository>.value(value: _popupRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AppBloc>(
            create: (context) => AppBloc(
              apiRepository: _myApiRepository,
              userRepository: _myUserRepository,
              appRepository: _appRepository,
              storageRepository: _storageRepository,
              drawerRepository: _drawerRepository,
              themeRepository: _themeRepository,
            )..add(const AppStarted()),
          ),
        ],
        child: AppView(router: router),
      ),
    );
  }
}

class AppView extends StatelessWidget {
  final GoRouter router;
  const AppView({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    final scheme = context.read<ThemeRepository>().getColorScheme();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
      ),
    );
  }
}
""";

  static const String routerTemplate = r"""
import 'package:go_router/go_router.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

class MyRouter extends MiRouter {
  @override
  String get initialRoute => '/home';

  /// No login route here; [MiRouter.authRedirect] only applies when an [IAuthRepository] is provided to [AppBloc].
  @override
  List<GoRoute> get extraRoutes => [];
}
""";
}

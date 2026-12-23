import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:meye/meye.dart';
import 'package:meye_example/repositories/MyAPIRepository.dart';
import 'package:meye_example/repositories/MyUserRepository.dart';
import 'package:meye_example/router/router.dart';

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

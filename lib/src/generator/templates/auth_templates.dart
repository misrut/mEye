class AuthTemplates {
  static const String homePageJsonTemplate = r"""
{
  "page": {
    "component": "defaultPageLayout",
    "actions": { "init": [] },
    "header": {
      "component": "header",
      "leading": { "component": "drawerMenuButton" },
      "actions": [
        {
          "component": "button",
          "type": "text",
          "label": "Sign out",
          "actionName": "signout"
        }
      ]
    },
    "layoutConfig": "1",
    "body": [
      {
        "component": "text",
        "text": "Welcome to {{projectPackageName}}",
        "style": "headlineMedium",
        "color": "primary"
      }
    ]
  }
}
""";

  static const String mainTemplate = r"""
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';
import 'package:{{projectPackageName}}/app.dart';
import 'package:{{projectPackageName}}/theme/theme.dart';
import 'package:{{projectPackageName}}/repositories/MyAPIRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyAuthRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyUserRepository.dart';

import 'app_config/generated/app_config.g.dart';

enum BuildEnv { prod, alpha, local }

/// Default to local so a generated app runs against localhost out of the box.
BuildEnv buildEnv = BuildEnv.local;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  StorageRepository storageRepository = StorageRepository();
  MyAuthRepository myAuthRepository = MyAuthRepository(storageRepository: storageRepository);
  PopupRepository popupRepository = PopupRepository();

  MyAPIRepository myApiRepository = MyAPIRepository(
    storageRepository: storageRepository,
    authRepository: myAuthRepository,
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

  myAuthRepository.setLogoutApiCall((String refreshToken) async {
    try {
      await myApiRepository.post(
        path: 'public/auth/logout',
        data: {'refresh_token': refreshToken},
      );
    } catch (_) {}
  });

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

  runApp(
    MyApp(
      appRepository: appRepository,
      myApiRepository: myApiRepository,
      myUserRepository: myUserRepository,
      storageRepository: storageRepository,
      themeRepository: themeRepository,
      myAuthRepository: myAuthRepository,
      drawerRepository: drawerRepository,
      popupRepository: popupRepository,
    ),
  );
}
""";

  static const String appTemplate = r"""
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';
import 'package:{{projectPackageName}}/repositories/MyAPIRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyAuthRepository.dart';
import 'package:{{projectPackageName}}/repositories/MyUserRepository.dart';
import 'package:{{projectPackageName}}/router/router.dart';

class MyApp extends StatefulWidget {
  final AppRepository appRepository;
  final MyAPIRepository myApiRepository;
  final MyUserRepository myUserRepository;
  final StorageRepository storageRepository;
  final ThemeRepository themeRepository;
  final MyAuthRepository myAuthRepository;
  final DrawerRepository drawerRepository;
  final PopupRepository popupRepository;

  const MyApp({
    super.key,
    required this.appRepository,
    required this.myApiRepository,
    required this.myUserRepository,
    required this.storageRepository,
    required this.themeRepository,
    required this.myAuthRepository,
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
  late final MyAuthRepository _myAuthRepository;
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
    _myAuthRepository = widget.myAuthRepository;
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
        RepositoryProvider<IAuthRepository>.value(value: _myAuthRepository),
        RepositoryProvider<MyAuthRepository>.value(value: _myAuthRepository),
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
              authRepository: _myAuthRepository,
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
import 'package:{{projectPackageName}}/screens/auth/LoginPage/LoginPage.dart';

class MyRouter extends MiRouter {
  @override
  String get initialRoute => '/home';

  /// Shell routes and auth. [MiRouter.authRedirect] sends unauthenticated users to [LoginPage.path].
  @override
  List<GoRoute> get extraRoutes => [
        GoRoute(
          path: LoginPage.path,
          name: LoginPage.name,
          builder: (context, state) => const LoginPage(),
        ),
      ];
}
""";

  static const String loginCubitTemplate = r"""
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{projectPackageName}}/repositories/MyAuthRepository.dart';

enum LoginPhase { idle, loading, success, error }

class LoginState {
  final LoginPhase phase;
  final String? errorMessage;

  const LoginState({
    this.phase = LoginPhase.idle,
    this.errorMessage,
  });

  LoginState copyWith({
    LoginPhase? phase,
    String? errorMessage,
  }) {
    return LoginState(
      phase: phase ?? this.phase,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Minimal scaffold: replace [signIn] with your API + token flow (see [IEEventsApp]).
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required MyAuthRepository myAuthRepository})
      : _auth = myAuthRepository,
        super(const LoginState());

  final MyAuthRepository _auth;

  /// Persists a demo token and marks the session authenticated via [IAuthRepository.completeSignIn].
  Future<void> signIn() async {
    emit(state.copyWith(phase: LoginPhase.loading, errorMessage: null));
    try {
      await _auth.completeSignIn(
        userId: 'demo_user',
        token: 'Bearer scaffold_token',
      );
      emit(state.copyWith(phase: LoginPhase.success));
    } catch (e) {
      emit(state.copyWith(
        phase: LoginPhase.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
""";

  static const String loginPageTemplate = r"""
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:{{projectPackageName}}/repositories/MyAuthRepository.dart';
import 'LoginCubit.dart';

class LoginPage extends StatelessWidget {
  static const String name = 'login';
  static const String path = '/login';

  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginCubit>(
      create: (context) => LoginCubit(
        myAuthRepository: context.read<MyAuthRepository>(),
      ),
      child: const _LoginBody(),
    );
  }
}

class _LoginBody extends StatelessWidget {
  const _LoginBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state.phase == LoginPhase.success) {
          context.go('/home');
        }
        if (state.phase == LoginPhase.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final loading = state.phase == LoginPhase.loading;
        final cs = Theme.of(context).colorScheme;
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primary.withOpacity(0.10),
                  cs.secondary.withOpacity(0.06),
                  cs.surface,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: cs.primary.withOpacity(0.22),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              color: cs.onPrimary,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Welcome back',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sign in to continue to {{projectPackageName}}.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: cs.onSurface.withOpacity(0.75),
                              ),
                        ),
                        const SizedBox(height: 22),
                        Card(
                          elevation: 0,
                          color: cs.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: cs.outlineVariant.withOpacity(0.7),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Demo login',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'This scaffold marks the user as authenticated. Replace it with your real login flow later.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: cs.onSurface.withOpacity(0.72),
                                      ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: loading
                                      ? null
                                      : () => context.read<LoginCubit>().signIn(),
                                  icon: loading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Icon(Icons.login_rounded),
                                  label: Text(loading ? 'Signing in…' : 'Sign in'),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Tip: You can sign out from the Home header.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurface.withOpacity(0.60),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
""";

  static const String authRepoTemplate = r"""
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

class MyAuthRepository extends IAuthRepository {
  Future<void> Function(String refreshToken)? _logoutApiCall;

  MyAuthRepository({
    required super.storageRepository,
    Future<void> Function(String refreshToken)? logoutApiCall,
  }) : _logoutApiCall = logoutApiCall;

  /// Wire after [MyAPIRepository] exists (e.g. in [main]) to revoke refresh token on sign-out.
  void setLogoutApiCall(Future<void> Function(String refreshToken)? call) {
    _logoutApiCall = call;
  }

  @override
  Future<bool> isSignedIn() async {
    final token = await storageRepository.get(key: MiDataKeys.defaults.tokenStorageKey);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<Map> signIn() async {
    // TODO: implement sign-in.
    return {};
  }

  @override
  Future<void> signOut() async {
    if (_logoutApiCall != null) {
      final refreshToken = await storageRepository.get(key: 'REFRESH_TOKEN');
      if (refreshToken != null && refreshToken.trim().isNotEmpty) {
        await _logoutApiCall!(refreshToken.trim()).catchError((_) {});
      }
    }
    await storageRepository.delete(key: MiDataKeys.defaults.tokenStorageKey);
    await storageRepository.delete(key: MiDataKeys.defaults.userStorageKey);
    await storageRepository.delete(key: 'REFRESH_TOKEN');
    completeSignOut();
  }
}
""";

  static const String userRepoTemplate = r"""
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

class MyUserRepository extends IUserRepository {
  Map? _user;

  MyUserRepository({
    required super.apiRepository,
    required super.storageRepository,
  }) : _user = null;

  @override
  Future<Map?> getUserFromAPI() async {
    // TODO: implement API call to fetch current user.
    return _user;
  }

  @override
  Map? get user => _user;

  @override
  Future<void> setUser(Map user) async {
    _user = user;
    await storageRepository.write(
        key: MiDataKeys.defaults.userStorageKey, value: user[MiDataKeys.defaults.userId].toString());
  }

  @override
  void clear() {
    storageRepository.delete(key: MiDataKeys.defaults.userStorageKey);
    _user = null;
  }
}
""";

  static const String apiRepoTemplate = r"""
import 'package:dio/dio.dart';
import 'package:{{corePackageName}}/{{corePackageName}}.dart';

class MyAPIRepository extends APIRepository {
  MyAPIRepository({
    required super.storageRepository,
    super.authRepository,
    required super.apiBaseUrls,
    required super.apiBaseUrlPath,
    required super.apiBaseUrlName,
    required super.assetBaseUrls,
    required super.assetBaseUrlPath,
    required super.assetBaseUrlName,
    required super.publicBaseUrls,
    required super.publicBaseUrlPath,
    required super.publicBaseUrlName,
    super.timeout,
    super.tokenKey,
  });

  @override
  Future<Map> post({
    String? baseUrl,
    required String path,
    String? apiBaseUrlName,
    Map? data,
    Map? customHeaders,
    bool includeHeadersInResponse = false,
  }) async {
    try {
      return await super.post(
        baseUrl: baseUrl,
        path: path,
        apiBaseUrlName: apiBaseUrlName,
        data: data,
        customHeaders: customHeaders,
        includeHeadersInResponse: includeHeadersInResponse,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await authRepository?.signOut();
      }
      rethrow;
    }
  }
}
""";
}


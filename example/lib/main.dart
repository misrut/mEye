import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:meye/meye.dart';
import 'package:meye_example/app.dart';
import 'package:meye_example/theme/theme.dart';
import 'package:meye_example/repositories/MyAPIRepository.dart';
import 'package:meye_example/repositories/MyUserRepository.dart';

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
            'service': 'meyeexample',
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

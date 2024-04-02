import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/MiFactory.dart';
import 'package:misrut_core/src/core/actions/ApiCallAction.dart';
import 'package:misrut_core/src/core/actions/CopyAction.dart';
import 'package:misrut_core/src/core/actions/NavigationAction.dart';
import 'package:misrut_core/src/core/actions/OpenDrawerAction.dart';
import 'package:misrut_core/src/core/actions/OpenUrlInWebAction.dart';
import 'package:misrut_core/src/core/actions/ReorderListAction.dart';
import 'package:misrut_core/src/core/actions/ShareAction.dart';
import 'package:misrut_core/src/core/actions/StringManipulator.dart';
import 'package:misrut_core/src/core/actions/TimerActions.dart';
import 'package:misrut_core/src/core/actions/UpdateDataAction.dart';
import 'package:misrut_core/src/core/actions/ValidateFormAction.dart';
import 'package:misrut_core/src/core/exception/DoNothingException.dart';
import 'package:misrut_core/src/core/exception/SnackbarException.dart';
import 'package:misrut_core/src/core/exception/ValidationException.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/repositories/AppRepository.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/utils/ConditionalsUtil.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/auth/actions/SignoutAction.dart';
import 'package:misrut_core/src/features/auth/repositories/IAuthRepository.dart';
import 'package:misrut_core/src/features/drawer/DrawerRepository.dart';
import 'package:misrut_core/src/features/gl/repositories/APIRepository.dart';
import 'package:misrut_core/src/features/location/actions/CaptureLocationAction.dart';
import 'package:misrut_core/src/features/location/repositories/LocationRepository.dart';
import 'package:misrut_core/src/features/notification/notifications_repository.dart';
import 'package:misrut_core/src/features/popup/actions/HidePopup.dart';
import 'package:misrut_core/src/features/popup/actions/ShowPopup.dart';
import 'package:misrut_core/src/features/popup/repositories/PopupRepository.dart';
import 'package:misrut_core/src/features/gl/repositories/UserRepository.dart';
import 'package:misrut_core/src/features/snackbar/repositories/SnackbarRepository.dart';
import 'package:misrut_core/src/features/theme/ThemeRepository.dart';

part 'MiState.dart';

abstract class MiCubit<T extends MiState> extends Cubit<T> {
  BuildContext context;
  APIRepository apiRepository;
  IAuthRepository? authRepository;
  UserRepository userRepository;
  ThemeRepository themeRepository;
  DrawerRepository? drawerRepository;
  PopupRepository? popupRepository;
  SnackbarRepository? snackbarRepository;
  NotificationRepository? notificationRepository;
  LocationRepository? locationRepository;
  AppRepository? appRepository;

  DataUtil dataUtil = const DataUtil();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  MiCubit(
    T initialState, {
    required this.context,
  })  : apiRepository = context.read<APIRepository>(),
        authRepository = context.read<IAuthRepository>(),
        userRepository = context.read<UserRepository>(),
        themeRepository = context.read<ThemeRepository>(),
        drawerRepository = context.read<DrawerRepository?>(),
        popupRepository = context.read<PopupRepository?>(),
        notificationRepository = context.read<NotificationRepository?>(),
        locationRepository = context.read<LocationRepository?>(),
        appRepository = context.read<AppRepository?>(),
        super(initialState);

  late MiFactory miFactory;
  Map<String, MiAction> actionProcessors = {};

  Map<String, MiAction>? getAdditionalActionProcessors() {
    return null;
  }

  void initActionProcessors({
    ApiCallAction apiCallAction = const ApiCallAction(),
    NavigationAction navigationAction = const NavigationAction(),
    OpenUrlInWebAction openUrlInWebAction = const OpenUrlInWebAction(),
    OpenDrawerAction openDrawerAction = const OpenDrawerAction(),
    ValidateFormAction validateFormAction = const ValidateFormAction(),
    UpdateDataAction updateDataAction = const UpdateDataAction(),
    SignoutAction signoutAction = const SignoutAction(),
    StringManipulatorAction stringManipulatorAction =
        const StringManipulatorAction(),
    CaptureLocationAction captureLocationAction = const CaptureLocationAction(),
    ReorderListAction reorderListAction = const ReorderListAction(),
    ShowPopup showPopup = const ShowPopup(),
    HidePopup hidePopup = const HidePopup(),
    ShareAction shareAction = const ShareAction(),
    CopyAction copyAction = const CopyAction(),
    TimerAction timerAction = const TimerAction(),
  }) {
    actionProcessors[ApiCallAction.actionType] = apiCallAction;
    actionProcessors[NavigationAction.actionType] = navigationAction;
    actionProcessors[OpenUrlInWebAction.actionType] = openUrlInWebAction;
    actionProcessors[OpenDrawerAction.actionType] = openDrawerAction;
    actionProcessors[ValidateFormAction.actionType] = validateFormAction;
    actionProcessors[UpdateDataAction.actionType] = updateDataAction;
    actionProcessors[SignoutAction.actionType] = signoutAction;
    actionProcessors[StringManipulatorAction.actionType] =
        stringManipulatorAction;
    actionProcessors[CaptureLocationAction.actionType] = captureLocationAction;
    actionProcessors[ReorderListAction.actionType] = reorderListAction;
    actionProcessors[ShowPopup.actionType] = showPopup;
    actionProcessors[HidePopup.actionType] = hidePopup;
    actionProcessors[ShareAction.actionType] = shareAction;
    actionProcessors[CopyAction.actionType] = copyAction;
    actionProcessors[TimerAction.actionType] = timerAction;
    Map<String, MiAction>? additionalActionProcessors =
        getAdditionalActionProcessors();
    if (additionalActionProcessors != null) {
      actionProcessors.addAll(additionalActionProcessors);
    }
  }

  void updateContext({required BuildContext context}) async {
    this.context = context;
  }

  Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
    return null;
  }

  void getPageDataFromAPI({Map<String, dynamic>? pageArgs}) async {
    if (pageArgs != null) {
      Map<String, dynamic>? uiConfig;
      // try {
      //   Map? appConfig = jsonDecode(app_configPageJsonEg);
      //   String? route = pageArgs['route'];
      //   if (route != null) {
      //     uiConfig = appConfig?["data"]?["routes"]?[route];
      //   }
      // } catch (_) {}
      // if (pageArgs['json'] != null) {
      //   uiConfig = jsonDecode(pageArgs['json']);
      // }
      if (pageArgs['uiConfig'] != null) {
        uiConfig = pageArgs['uiConfig'];
      }
      // // API CALL
      // try {
      //   Map? appConfig = await apiRepository.post(path: '/get-config');
      //   String? route = pageArgs['route'];
      //   if (route != null) {
      //     uiConfig = appConfig["data"]?["routes"]?[route];
      //   }
      // } catch (_) {}
      miFactory = MiFactory();
      Map<String, IMiWidgetBuilder>? additionalBuilders =
          getAdditionalBuilders();
      miFactory.init(additionalBuilders: additionalBuilders);
      initActionProcessors();
      Widget? widget = miFactory.build(uiConfig ?? {}, this);
      if (widget != null) {
        emit(state.copyWith(
          uiConfig: uiConfig,
          ui: widget,
          data: {},
          pageArgs: pageArgs,
          pageState: PageState.loading,
        ) as T);
        init();
      } else {
        throw MiException(
            errorCode: 'INTERNAL-MIS-01', message: 'Bad UI Config');
      }
    }
  }

  void init() async {
    emit(state.copyWith(
        pageState: PageState.loading, data: Map.from(state.pageArgs)) as T);
    await invokeAction(action: 'init', widgetArgs: null);
    emit(state.copyWith(pageState: PageState.success) as T);
  }

  FutureOr<void> invokeAction({
    required dynamic action,
    required Map<String, dynamic>? widgetArgs,
    Map<String, dynamic>? stateData,
  }) async {
    try {
      if (action != null) {
        Map<String, dynamic> data = Map.from(stateData ?? state.data);
        data = await resolveAction(
            action: action, data: data, widgetArgs: widgetArgs);
        if (!isClosed) {
          emit(state.copyWith(
              data: data,
              updates: state.updates + 1,
              pageState: PageState.success) as T);
        }
      }
    } catch (e) {
      handleError(exception: e);
    }
  }

  void handleError({required Object exception}) {
    if (exception is MiException) {
      if (exception is ValidationException || exception is DoNothingException) {
      } else if (exception is SnackbarException) {
        emit(state.copyWith(
            pageState: PageState.silentError,
            stateMessage: exception.message) as T);
      }
      // else {
      //   emit(state.copyWith(
      //       pageState: PageState.silentError,
      //       stateMessage: "Something went wrong!") as T);
      // }
      Future.delayed(const Duration(seconds: 2)).then((value) {
        emit(state.copyWith(
            pageState: PageState.silentSuccess, stateMessage: "") as T);
      });
    }
  }

  Future<Map<String, dynamic>> resolveAction({
    required dynamic action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    if (action is Map) {
      if (action['condition'] != null) {
        action = ConditionalsUtil.resolveCondition(
          conditionMap: action,
          getValue: (dataKey) {
            return DataUtil.getValue(
              key: dataKey,
              data: data,
              extraArgs: widgetArgs,
              context: context,
            );
          },
        );
        return await resolveAction(
          action: action,
          data: data,
          widgetArgs: widgetArgs,
        );
      }
      if (action['actionType'] != null) {
        if (action['passData'] == false && widgetArgs != null) {
          return await resolveAction(
            action: action,
            data: data,
            widgetArgs: null,
          );
        }
        if (state.uiConfig['actions']?[action['actionType']] != null) {
          return await resolveAction(
            action: state.uiConfig['actions']?[action['actionType']],
            data: data,
            widgetArgs: widgetArgs,
          );
        }
        return await executeAction(
          action: action.cast<String, dynamic>(),
          data: data,
          widgetArgs: widgetArgs,
        );
      }
    } else if (action is String) {
      return await resolveAction(
        action: {
          "actionType": action,
        },
        data: data,
        widgetArgs: widgetArgs,
      );
    } else if (action is List) {
      for (dynamic subAction in action) {
        data = await resolveAction(
          action: subAction,
          data: data,
          widgetArgs: widgetArgs,
        );
      }
      return data;
    }
    return data;
  }

  Future<Map<String, dynamic>> executeAction({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    await onExecuteStart(
      action: action,
      data: data,
      widgetArgs: widgetArgs,
    );
    if (actionProcessors[action['actionType']] != null) {
      data = await actionProcessors[action['actionType']]!.execute(
        this,
        widgetArgs,
        action,
        data,
      );
    } else if (action['actionType'] == 'refresh') {
      init();
    } else {
      await invokeCustomAction(
        action: action,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    await onExecuteEnd(
      action: action,
      data: data,
      widgetArgs: widgetArgs,
    );
    return data;
  }

  Future<void> onExecuteStart({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    if (action['actionType'] == 'apiCall') {
      if (state.pageState != PageState.loading) {
        if (action['showLoader'] != false) {
          emit(state.copyWith(
            pageState: PageState.silentLoading,
          ) as T);
        }
      }
    }
  }

  Future<void> onExecuteEnd({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  }) async {
    if (action['actionType'] == 'apiCall') {
      emit(state.copyWith(
        pageState: PageState.silentSuccess,
      ) as T);
    }
  }

  FutureOr<Map<String, dynamic>> invokeCustomAction({
    required Map<String, dynamic> action,
    required Map<String, dynamic> data,
    required Map<String, dynamic>? widgetArgs,
  });

  dynamic getData({
    required String key,
    required Map<String, dynamic>? widgetArgs,
  }) {
    return DataUtil.getValue(
      key: key,
      data: state.data,
      extraArgs: widgetArgs,
      context: context,
    );
  }

  void updateData({
    required String key,
    required dynamic value,
    required Map<String, dynamic>? widgetArgs,
  }) {
    Map<String, dynamic> data = Map.from(state.data);
    DataUtil.updateValue(
        key: key, value: value, data: data, extraArgs: widgetArgs);
    emit(state.copyWith(
        data: data,
        updates: state.updates + 1,
        pageState: PageState.success) as T);
  }

  // dynamic _getValue(String dataKey, [Map<String, dynamic>? widgetArgs]) {
  //   return DataUtil.getValue(
  //     key: dataKey,
  //     data: cubit?.state.data,
  //     extraArgs: widgetArgs ?? this.widgetArgs,
  //     context: cubit!.context,
  //   );
  // }

  // dynamic resolve(
  //   dynamic value, {
  //   bool root = false,
  //   Map<String, dynamic>? widgetArgs,
  // }) {
  //   dynamic getValue(String dataKey, ) {
  //     if (root) {
  //       return getData(key: dataKey, widgetArgs: {});
  //     }
  //     return getData(key: dataKey, widgetArgs: widgetArgs);
  //   }

  //   if (value != null) {
  //     if (value is Map<String, dynamic> && value['condition'] != null) {
  //       value = ConditionalsUtil.resolveCondition(
  //         conditionMap: value,
  //         getValue: getValue,
  //       );
  //     }
  //     if (value is String) {
  //       if (value.isNotEmpty && value[0] == '\$') {
  //         value = getValue(value);
  //       } else {
  //         value = getValue(value) ?? value;
  //       }
  //     }
  //   }
  //   return null;
  // }

  void searchInList({
    required String? searchTerm,
    required String? listKey,
    required List? props,
    required String? nestedListKey,
    required List? nestedProps,
    required Map<String, dynamic>? widgetArgs,
  }) {
    if (listKey == null || props == null) {
      return;
    }
    bool checkMatch(dynamic item, List props) {
      for (var prop in props) {
        if (item[prop]
                ?.toString()
                .toLowerCase()
                .contains(searchTerm?.toLowerCase() ?? '') ??
            false) {
          return true;
        }
      }
      return false;
    }

    List list = getData(key: listKey, widgetArgs: widgetArgs) ?? [];
    for (int i = 0; i < list.length; i++) {
      Map<String, dynamic> newWidgetArgs =
          DataUtil.updateWidgetArgs(widgetArgs, [listKey, '\${[$i]}']);
      bool hasMatch = checkMatch(list[i], props);
      bool itemHasMatch = false;
      if (nestedListKey != null && nestedProps != null) {
        List nestedList =
            getData(key: nestedListKey, widgetArgs: newWidgetArgs) ?? [];
        for (int j = 0; j < nestedList.length; j++) {
          Map<String, dynamic> newNestedWidgetArgs = DataUtil.updateWidgetArgs(
              newWidgetArgs, [nestedListKey, '\${[$j]}']);
          bool nestedHasMatch = checkMatch(nestedList[j], nestedProps);
          if (nestedHasMatch) {
            itemHasMatch = true;
          }
          if (hasMatch) {
            nestedHasMatch = true;
          }
          DataUtil.updateValue(
              key: '\${match}',
              value: nestedHasMatch,
              data: state.data,
              extraArgs: newNestedWidgetArgs);
        }
      }
      if (itemHasMatch) {
        hasMatch = true;
      }
      DataUtil.updateValue(
          key: '\${match}',
          value: hasMatch,
          data: state.data,
          extraArgs: newWidgetArgs);
    }
    emit(state.copyWith(updates: state.updates + 1) as T);
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    super.onError(error, stackTrace);
    debugPrint('--------error-------');
    if (state.pageState == PageState.loading) {
      emit(state.copyWith(pageState: PageState.error) as T);
    } else {
      if (error is MiException && error.errorCode == "MIS-UI-002") {
        emit(state.copyWith(pageState: PageState.success) as T);
      } else {
        emit(state.copyWith(pageState: PageState.silentError) as T);
      }
    }
  }
}

String app_configPageJsonEg = r'''
{"data": {"routes": {"/not-approved": {"actions": {"init": []}, "bgColor": "circles", "body": [{"component": "spacing", "height": 60}, {"assetPath": "assets/thankYou.png", "component": "image", "height": 150, "width": 150}, {"component": "spacing", "height": 40}, {"color": "primary", "component": "text", "size": 26, "text": "Application Submitted", "weight": 800}, {"component": "spacing", "height": 8}, {"color": "secondary", "component": "text", "size": 16, "text": "Application submitted,Our team will reach out to you within 24 hrs", "weight": 500}, {"component": "spacing", "height": 24}, {"action": {}, "color": "coreTertiary", "component": "button", "label": "Continue", "large": true, "type": "filled"}, {"component": "spacing", "height": 100}], "bodySpacing": 16, "component": "page", "crossAxisAlignment": "center", "mainAxisAlignment": "center", "pageLayout": "cardWithBg"}, "/onboarding": {"actions": {"init": []}, "bgColor": "circles", "body": [{"component": "progressForm", "mainHeading": {"assetPath": "assets/cfc_logo_full.png", "component": "image"}, "mainSubTitle": "Let's get started", "mainTitle": "LOOM SOLAR PRIVATE LIMITED", "sections": [{"pageSubTitle": "Provide your personal details", "pageTitle": "Personal Details", "pages": [{"fields": [{"component": "textField", "label": "Unique ID", "value": "${UNIQUE_ID}"}, {"component": "textField", "isRequired": true, "label": "PAN Number", "validationRegex": "^[A-Z]{5}\\d{4}[A-Z]$", "value": "${PAN_NUMBER}"}, {"component": "textField", "isRequired": true, "label": "Mobile Number", "validationRegex": "^^[0-9]\\d{9}$", "value": "${MOBILE_NUMBER}"}, {"component": "textField", "isRequired": true, "label": "Date of birth", "value": "${DATE_OF_BIRTH}"}, {"action": {}, "component": "checkbox", "full": true, "label": "I agree to --content--", "value": "${CONSENT}"}], "nextButton": {"enabled": "${CONSENT}", "onNext": [{"actionType": "apiCall", "data": {"date_of_birth": "${DATE_OF_BIRTH}", "merchant_id": 23, "mobile": "${MOBILE_NUMBER}", "pan_number": "${PAN_NUMBER}"}, "innerKey": "${data}", "path": "/ckyc", "stateKey": "${ckycResponse}"}, {"actionType": "updateData", "key": "${FIRST_NAME}", "value": "${ckycResponse.first_name}"}, {"actionType": "updateData", "key": "${MIDDLE_NAME}", "value": "${ckycResponse.middle_name}"}, {"actionType": "updateData", "key": "${LAST_NAME}", "value": "${ckycResponse.last_name}"}, {"actionType": "updateData", "key": "${EMAIL}", "value": "${ckycResponse.email}"}, {"actionType": "updateData", "key": "${ADDRESS_LINE_1}", "value": "${ckycResponse.address_line_1}"}, {"actionType": "updateData", "key": "${ADDRESS_LINE_2}", "value": "${ckycResponse.address_line_2}"}, {"actionType": "updateData", "key": "${ADDRESS_LINE_3}", "value": "${ckycResponse.address_line_3}"}, {"actionType": "updateData", "key": "${PINCODE}", "value": "${ckycResponse.pincode}"}, {"condition": ["isNotNull", "${ckycResponse.mobile_number}"], "true": [{"actionType": "updateData", "key": "${MOBILE_NUMBER}", "value": "${ckycResponse.mobile_number}"}]}, {"actionType": "updateData", "key": "${APPLICATION_ID}", "value": "${ckycResponse.application_id}"}]}, "pageSubTitle": "Provide your personal details", "pageTitle": "Personal Details"}, {"fields": [{"component": "textField", "full": true, "isRequired": true, "label": "Mobile Number", "validationRegex": "^^[0-9]\\d{9}$", "value": "${MOBILE_NUMBER}"}], "nextButton": {"label": "Verify Phone", "onNext": [{"actionType": "apiCall", "data": {"mobile_number": "${MOBILE_NUMBER}"}, "path": "/otp", "stateKey": "${otpResponse}"}]}}, {"fields": [{"component": "textField", "enabled": false, "full": true, "isRequired": true, "label": "Mobile Number", "value": "${MOBILE_NUMBER}"}, {"component": "textField", "full": true, "isRequired": true, "keyboardType": "number", "label": "OTP", "value": "${OTP}", "valueType": "int"}, {"children": [{"color": "onSurface", "component": "text", "size": 15, "text": "Didn't recieve an OTP yet?", "weight": 400}, {"action": {}, "component": "button", "label": "Resend OTP", "type": "text"}], "component": "row", "full": true}], "nextButton": {"label": "Verify OTP", "onNext": [{"actionType": "apiCall", "data": {"mobile_number": "${MOBILE_NUMBER}", "otp": "${OTP}"}, "path": "/verify-otp", "stateKey": "${verifyOtpResponse}"}]}, "previousButton": {"label": "Change Phone", "onNext": []}}, {"fields": [{"component": "textField", "isRequired": true, "label": "First Name", "value": "${FIRST_NAME}"}, {"component": "textField", "label": "Middle Name", "value": "${MIDDLE_NAME}"}, {"component": "textField", "isRequired": true, "label": "Last Name", "value": "${LAST_NAME}"}, {"component": "textField", "label": "Email", "value": "${EMAIL}"}], "nextButton": {"onNext": []}}, {"fields": [{"component": "textField", "isRequired": true, "label": "Address Line 1", "value": "${ADDRESS_LINE_1}"}, {"component": "textField", "label": "Address Line 2", "value": "${ADDRESS_LINE_2}"}, {"component": "textField", "label": "Address Line 3", "value": "${ADDRESS_LINE_3}"}, {"component": "textField", "isRequired": true, "label": "Pincode", "value": "${PINCODE}"}, {"component": "textField", "isRequired": true, "label": "City", "value": "${CITY}"}, {"component": "textField", "isRequired": true, "label": "State", "value": "${STATE}"}], "nextButton": {"onNext": [{"actionType": "apiCall", "data": {"address_line_1": "${ADDRESS_LINE_1}", "address_line_2": "${ADDRESS_LINE_2}", "address_line_3": "${ADDRESS_LINE_3}", "application_id": "${APPLICATION_ID}", "center_id": 7, "city": "${CITY}", "email": "${EMAIL}", "first_name": "${FIRST_NAME}", "last_name": "${LAST_NAME}", "middle_name": "${MIDDLE_NAME}", "mobile_number": "${MOBILE_NUMBER}", "pincode": "${PINCODE}", "state": "${STATE}", "unique_id": "${UNIQUE_ID}"}, "path": "/create-loan"}]}}], "sectionIcon": "person", "sectionName": "Personal Details"}, {"pageSubTitle": "Please provide your employment details", "pageTitle": "Employment Details", "pages": [{"fields": [{"component": "dropdown", "full": true, "isRequired": true, "items": ["Salaried", "Self Employed- Professional", "Self Employed - Business", "Unemployed"], "label": "Employment Type", "value": "${EMPLOYMENT_TYPE}"}, {"condition": ["in", "${EMPLOYMENT_TYPE}", ["Salaried", "Self Employed- Professional", "Self Employed - Business"]], "true": {"component": "textField", "isRequired": true, "keyboardType": "number", "label": "Net Monthly Income", "value": "${MONTHLY_INCOME}", "valueType": "int"}}, {"condition": ["in", "${EMPLOYMENT_TYPE}", ["Salaried", "Self Employed- Professional", "Self Employed - Business"]], "true": {"component": "textField", "isRequired": true, "label": "Company Name", "value": "${COMPANY_NAME}"}}, {"condition": ["in", "${EMPLOYMENT_TYPE}", ["Self Employed- Professional", "Self Employed - Business"]], "true": {"component": "textField", "isRequired": false, "label": "Office Contact Number", "value": "${OFFICE_CONTACT_NUMBER}"}}, {"condition": ["in", "${EMPLOYMENT_TYPE}", ["Self Employed- Professional", "Self Employed - Business"]], "true": {"component": "textField", "isRequired": false, "label": "GST No.", "value": "${GST_NO}"}}], "nextButton": {"onNext": [{"actionType": "apiCall", "data": {"application_id": "${APPLICATION_ID}", "company_name": "${COMPANY_NAME}", "employement_type": "${EMPLOYMENT_TYPE}", "gst_number": "${GST_NO}", "mobile_number": "${MOBILE_NUMBER}", "net_monthyl_income": "${MONTHLY_INCOME}"}, "path": "/employement-details", "stateKey": "${empDetailsResponse}"}]}}], "sectionIcon": "work_rounded", "sectionName": "Employment Details"}, {"pageSubTitle": "Please provide your Electricity Bill", "pageTitle": "Electricity Bill", "pages": [{"fields": [{"apiForItems": {"actionType": "apiCall", "data": {}, "innerKey": "${data.service}", "path": "/get-serviceprovider-list"}, "apiItemDisplayKey": "${name}", "apiItemValueKey": "${id}", "component": "dropdown", "full": true, "isRequired": true, "label": "Service Provider", "value": "${SERVICE_PROVIDER}"}, {"condition": ["equalsTo", "${SERVICE_PROVIDER}", "Others"], "true": {"component": "textField", "isRequired": true, "label": "Service Provider Name", "value": "${SERVICE_PROVIDER_NAME}"}}, {"component": "textField", "isRequired": true, "label": "Customer ID", "value": "${CUSTOMER_ID}"}, {"component": "textField", "isRequired": true, "keyboardType": "number", "label": "Monthly Bill Amount", "value": "${MONTHLY_BILL_AMOUNT}", "valueType": "double"}], "nextButton": {"onNext": [{"condition": ["equalsTo", "${SERVICE_PROVIDER}", "Others"], "false": {"actionType": "apiCall", "data": {"application_id": "${APPLICATION_ID}", "customer_id": "${CUSTOMER_ID}", "monthly_bill_amount": "${MONTHLY_BILL_AMOUNT}", "provider": "${SERVICE_PROVIDER}"}, "errorHandling": {"FAIL": [{"actionType": "navigate", "path": "/auto-reject"}]}, "path": "/electricity-bill", "stateKey": "${empDetailsResponse}"}, "true": {"actionType": "apiCall", "data": {"application_id": "${APPLICATION_ID}", "customer_id": "${CUSTOMER_ID}", "monthly_bill_amount": "${MONTHLY_BILL_AMOUNT}", "provider": "${SERVICE_PROVIDER_NAME}"}, "errorHandling": {"FAIL": [{"actionType": "navigate", "path": "/auto-reject"}]}, "path": "/electricity-bill", "stateKey": "${empDetailsResponse}"}}]}}], "sectionIcon": "receipt_long_rounded", "sectionName": "Electricity Bill"}, {"pageSubTitle": "Provide Product Details", "pageTitle": "Product Details", "pages": [{"fields": [{"component": "dropdown", "isRequired": true, "items": ["On-grid", "Off-grid"], "label": "Solar Power system", "value": "${SOLAR_POWER_SYSTEM}"}, {"component": "dropdown", "isRequired": true, "items": ["Residential", "Commercial"], "label": "Solar Type", "value": "${SOLAR_TYPE}"}, {"condition": ["equalsTo", "${SOLAR_TYPE}", "Commercial"], "true": {"component": "dropdown", "isRequired": true, "items": ["Rural MSME", "Urban MSME"], "label": "Project", "value": "${PROJECT}"}}, {"component": "textField", "isRequired": true, "label": "Loan Amount (Project Cost info)", "value": "${LOAN_AMOUNT}"}, {"component": "textField", "isRequired": true, "label": "KW installation", "value": "${KW_INSTALLATION}"}, {"apiForItems": {"actionType": "apiCall", "data": {}, "innerKey": "${data.service}", "path": "/get-inverters-list"}, "apiItemDisplayKey": "${name}", "apiItemValueKey": "${id}", "component": "dropdown", "isRequired": true, "label": "Inverter to be Installed", "value": "${LIST_INVERTER}"}, {"apiForItems": {"actionType": "apiCall", "data": {}, "innerKey": "${data.service}", "path": "/get-inverters-list"}, "apiItemDisplayKey": "${name}", "apiItemValueKey": "${id}", "component": "dropdown", "isRequired": true, "label": "Panel to be Installed (Brand)", "value": "${LIST_PANEL}"}, {"component": "textField", "isRequired": true, "label": "Subsidy amount", "value": "${SUBSIDY_AMOUNT}"}], "nextButton": {"onNext": [{"actionType": "apiCall", "data": {"application_id": "5894", "inverter_to_be_installed": "${LIST_INVERTER}", "kw_installation": "${KW_INSTALLATION}", "loan_amount": "${LOAN_AMOUNT}", "panel_to_be_installed": "${LIST_PANEL}", "project": "${PROJECT_DETAILS}", "subsidy_amount": "${SUBSIDY_AMOUNT}"}, "errorHandling": {"CF301": [{"actionType": "navigate", "navigationType": "push", "path": "/not-approved"}], "CF302": [{"actionType": "navigate", "navigationType": "push", "path": "/rejected"}]}, "path": "/product-details", "stateKey": "${productDetailsResponse}"}]}}], "sectionIcon": "solar_power_rounded", "sectionName": "Product Details"}, {"pageSubTitle": "Select the plans available.", "pageTitle": "Plan Details", "pages": [{"childComponent": {"actionName": {"actionType": "updateData", "key": "${SELECTED_OFFER_ID}", "keyInRoot": true, "value": "${offer_id}"}, "borderWidth": {"condition": ["equalsTo", "${root.SELECTED_OFFER_ID}", "${offer_id}"], "true": 2}, "color": {"condition": ["equalsTo", "${root.SELECTED_OFFER_ID}", "${offer_id}"], "true": "surface"}, "component": "smallCard", "line1": {"color": "onSurface", "component": "text", "size": 16, "text": "${tenure} Months", "weight": 600}, "line2": {"color": "onSurface", "component": "text", "size": 15, "text": "EMI Amount: ₹${emi}", "weight": 400}, "line3": {"collapsible": false, "color": "onSurface", "component": "text", "size": 15, "text": "${interest_rate}% Interest", "weight": 400}, "line4": {"color": "onSurface", "component": "text", "size": 15, "text": "Total Amount: ₹${total}", "weight": 600}}, "fields": [], "listKey": "${products}", "nextButton": {"enabled": {"condition": ["isNotNull", "${SELECTED_OFFER_ID}"], "false": false, "true": true}, "onNext": []}}], "sectionIcon": "monetization_outlined", "sectionName": "Plan Details"}]}], "bodySpacing": 16, "component": "page", "pageLayout": "cardWithBg"}, "/onboarding/auto-reject": {"actions": {"init": []}, "bgColor": "circles", "body": [{"component": "spacing", "height": 60}, {"assetPath": "assets/auto-reject.png", "component": "image", "height": 150, "width": 150}, {"component": "spacing", "height": 40}, {"color": "primary", "component": "text", "size": 26, "text": "Sorry, we couldn't approve your application.", "weight": 800}, {"component": "spacing", "height": 8}, {"color": "secondary", "component": "text", "size": 16, "text": "Please reapply after 3 months.", "weight": 500}, {"component": "spacing", "height": 200}], "bodySpacing": 16, "component": "page", "crossAxisAlignment": "center", "mainAxisAlignment": "center", "pageLayout": "cardWithBg"}, "/rejected": {"actions": {"init": []}, "bgColor": "circles", "body": [{"component": "spacing", "height": 60}, {"assetPath": "assets/thankYou.png", "component": "image", "height": 150, "width": 150}, {"component": "spacing", "height": 40}, {"color": "primary", "component": "text", "size": 26, "text": "Application Rejected", "weight": 800}, {"component": "spacing", "height": 8}, {"color": "secondary", "component": "text", "size": 16, "text": "So sorry, but your application got rejected", "weight": 500}, {"component": "spacing", "height": 24}, {"action": {}, "color": "coreTertiary", "component": "button", "label": "Continue", "large": true, "type": "filled"}, {"component": "spacing", "height": 100}], "bodySpacing": 16, "component": "page", "crossAxisAlignment": "center", "mainAxisAlignment": "center", "pageLayout": "cardWithBg"}, "/success": {"actions": {"init": []}, "bgColor": "circles", "body": [{"component": "spacing", "height": 60}, {"assetPath": "assets/thankYou.png", "component": "image", "height": 150, "width": 150}, {"component": "spacing", "height": 40}, {"color": "primary", "component": "text", "size": 26, "text": "Thankyou", "weight": 800}, {"component": "spacing", "height": 8}, {"color": "secondary", "component": "text", "size": 16, "text": "Your payment was successful. Please click on Continue to proceed with Nach Mandate.", "weight": 500}, {"component": "spacing", "height": 24}, {"action": {}, "color": "coreTertiary", "component": "button", "label": "Continue", "large": true, "type": "filled"}, {"component": "spacing", "height": 100}], "bodySpacing": 16, "component": "page", "crossAxisAlignment": "center", "mainAxisAlignment": "center", "pageLayout": "cardWithBg"}}}, "message": "Success", "status": "success"}
''';

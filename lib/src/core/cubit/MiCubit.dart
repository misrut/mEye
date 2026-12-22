import 'dart:async';
import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meye/src/core/MiAction.dart';
import 'package:meye/src/core/actions/ApiCallAction.dart';
import 'package:meye/src/core/actions/AddItemToListAction.dart';
import 'package:meye/src/core/actions/CaptureBrowserDataAction.dart';
import 'package:meye/src/core/actions/CaptureUserAgentMobile.dart';
import 'package:meye/src/core/actions/CopyAction.dart';
import 'package:meye/src/core/actions/EnvReadAction.dart';
import 'package:meye/src/core/actions/ExecuteJsonAction.dart';
import 'package:meye/src/core/actions/InitiateIterator.dart';
import 'package:meye/src/core/actions/IterateListAction.dart';
import 'package:meye/src/core/actions/ListManipulatorAction.dart';
import 'package:meye/src/core/actions/ListOfMapManipulatorAction.dart';
import 'package:meye/src/core/actions/MathAction.dart';
import 'package:meye/src/core/actions/NavigationAction.dart';
import 'package:meye/src/core/actions/OpenDrawerAction.dart';
import 'package:meye/src/core/actions/OpenUrlInWebAction.dart';
import 'package:meye/src/core/actions/CallJsFunctionAction.dart';
import 'package:meye/src/core/actions/OpenWebViewAction.dart';
import 'package:meye/src/core/actions/OpenPdfAction.dart';
import 'package:meye/src/core/actions/ReadDeviceInfoAction.dart';
import 'package:meye/src/core/actions/ReorderListAction.dart';
import 'package:meye/src/core/actions/RestartAppAction.dart';
import 'package:meye/src/core/actions/ShareAction.dart';
import 'package:meye/src/core/actions/StringManipulator.dart';
import 'package:meye/src/core/actions/TimerActions.dart';
import 'package:meye/src/core/actions/UpdateDataAction.dart';
import 'package:meye/src/core/actions/UpdateGlobalDataAction.dart';
import 'package:meye/src/core/actions/UpdateDataInStorageAction.dart';
import 'package:meye/src/core/actions/UpdateTextFieldValueAction.dart';
import 'package:meye/src/core/actions/ValidateFormAction.dart';
import 'package:meye/src/core/bloc/AppBloc/AppBloc.dart';
import 'package:meye/src/core/exception/DoNothingException.dart';
import 'package:meye/src/core/exception/SnackbarException.dart';
import 'package:meye/src/core/exception/ValidationException.dart';
import 'package:meye/src/core/models/MiException.dart';
import 'package:meye/src/core/models/PageState.dart';
import 'package:meye/src/core/repositories/AppRepository.dart';
import 'package:meye/src/core/repositories/IMiReportingRepository.dart';
import 'package:meye/src/core/repositories/StorageRepository.dart';
import 'package:meye/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:meye/src/core/utils/ConditionalsUtil.dart';
import 'package:meye/src/core/utils/DataUtil.dart';
import 'package:meye/src/core/utils/TextFieldSync.dart';
import 'package:meye/src/features/auth/actions/SignInAction.dart';
import 'package:meye/src/features/auth/actions/SignoutAction.dart';
import 'package:meye/src/features/auth/repositories/IAuthRepository.dart';
import 'package:meye/src/features/drawer/DrawerRepository.dart';
import 'package:meye/src/core/repositories/APIRepository.dart';
import 'package:meye/src/features/location/actions/CaptureLocationAction.dart';
import 'package:meye/src/features/location/actions/CheckLocationStatusAction.dart';
import 'package:meye/src/features/location/repositories/ILocationRepository.dart';
import 'package:meye/src/features/notification/MiNotification.dart';
import 'package:meye/src/features/notification/repositories/NotificationRepository.dart';
import 'package:meye/src/features/popup/actions/HidePopup.dart';
import 'package:meye/src/features/popup/actions/ShowPopup.dart';
import 'package:meye/src/features/popup/repositories/PopupRepository.dart';
import 'package:meye/src/core/repositories/IUserRepository.dart';
import 'package:meye/src/features/snackbar/actions/ShowSnackbar.dart';
import 'package:meye/src/features/snackbar/repositories/SnackbarRepository.dart';
import 'package:meye/src/features/theme/ThemeRepository.dart';
import 'package:meye/src/core/actions/ScannerAction.dart';
import 'package:meye/src/features/bottomSheet/actions/ShowBottomSheet.dart';
import 'package:meye/src/features/snackbar/actions/ThrowSnackBarError.dart';
import 'package:meye/src/core/actions/PickContactAction.dart';
import 'package:meye/src/core/actions/PickDateAction.dart';
import 'package:meye/src/core/actions/ExecuteAfterDelayAction.dart';
import 'package:meye/src/core/actions/FocusTextFieldAction.dart';

part 'MiState.dart';

abstract class MiCubit<T extends MiState> extends Cubit<T> {
  BuildContext context;
  AppRepository appRepository;
  APIRepository apiRepository;
  IAuthRepository? authRepository;
  IUserRepository userRepository;
  ThemeRepository themeRepository;
  DrawerRepository? drawerRepository;
  PopupRepository? popupRepository;
  SnackbarRepository? snackbarRepository;
  NotificationRepository? notificationRepository;
  ILocationRepository? locationRepository;
  StorageRepository? storageRepository;
  IMiReportingRepository? reportingRepository;

  DataUtil dataUtil = const DataUtil();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  GlobalKey<FormState> formKeySecondary = GlobalKey<FormState>();
  // Form of a bottom sheet that sets "form": true (a sheet is not under the page form, so it needs its own key).
  GlobalKey<FormState> formKeySheet = GlobalKey<FormState>();
  StreamSubscription<MiNotification>? _notificationSubscription;
  Function(MiState state)? initCallback;

  Map<String, TextEditingController> textFieldControllers = {};
  Map<String, FocusNode> textFieldFocusNodes = {};

  MiCubit(
    T initialState, {
    required this.context,
  })  : appRepository = context.read<AppRepository?>() ??
            context.read<AppBloc>().appRepository,
        apiRepository = context.read<APIRepository>(),
        authRepository = context.read<IAuthRepository?>(),
        userRepository = context.read<IUserRepository>(),
        themeRepository = context.read<ThemeRepository>(),
        drawerRepository = context.read<DrawerRepository?>(),
        popupRepository = context.read<PopupRepository?>(),
        notificationRepository = context.read<NotificationRepository?>(),
        locationRepository = context.read<ILocationRepository?>(),
        storageRepository = context.read<StorageRepository?>(),
        reportingRepository = context.read<IMiReportingRepository?>(),
        super(initialState);

  late MiFactory miFactory;
  Map<String, MiAction> actionProcessors = {};

  void addActions({Map<String, MiAction>? actions}) {
    if (actions != null) {
      actionProcessors.addAll(actions);
    }
  }

  String getTextFieldKey({
    required String? key,
    required Map? widgetArgs,
  }) {
    return "${key ?? ""}${widgetArgs?["keys"]?.toString() ?? ""}";
  }

  void registerTextFieldController({
    required String? key,
    required Map? widgetArgs,
    TextEditingController? textFieldController,
  }) {
    if (key == null) {
      return;
    }
    String textFieldKey = getTextFieldKey(key: key, widgetArgs: widgetArgs);
    if (textFieldControllers.containsKey(textFieldKey)) {
      return;
    }
    textFieldControllers[textFieldKey] = textFieldController ??
        TextEditingController(
            text: getData(key: key, widgetArgs: widgetArgs)?.toString());
  }

  /// Data text each text field showed at its last build, so [syncTextFieldController] can tell an outside change
  /// (a sheet reopened for another record, a reset action) from the user typing.
  final Map<String, String> _textFieldSeen = {};

  /// Makes the controller of a `textField` follow its data when the data changed outside the field.
  /// Call after [registerTextFieldController]; see [TextFieldSync].
  void syncTextFieldController({
    required String? key,
    required Map? widgetArgs,
  }) {
    if (key == null) {
      return;
    }
    String textFieldKey = getTextFieldKey(key: key, widgetArgs: widgetArgs);
    final controller = textFieldControllers[textFieldKey];
    if (controller == null) {
      return;
    }
    final data = getData(key: key, widgetArgs: widgetArgs);
    final next = TextFieldSync.nextText(
      controllerText: controller.text,
      data: data,
      lastSeen: _textFieldSeen[textFieldKey],
    );
    _textFieldSeen[textFieldKey] = TextFieldSync.textFor(data);
    if (next != null) {
      controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  void registerTextFieldFocusNode({
    required String? key,
    required Map? widgetArgs,
    FocusNode? focusNode,
  }) {
    String textFieldKey = getTextFieldKey(key: key, widgetArgs: widgetArgs);
    if (key == null) {
      return;
    }
    if (textFieldFocusNodes.containsKey(textFieldKey)) {
      return;
    }
    textFieldFocusNodes[textFieldKey] = focusNode ?? FocusNode();
  }

  final Map<String, MiAction> defaultActionProcessors = const {
    ApiCallAction.actionType: ApiCallAction(),
    NavigationAction.actionType: NavigationAction(),
    OpenUrlInWebAction.actionType: OpenUrlInWebAction(),
    OpenDrawerAction.actionType: OpenDrawerAction(),
    ValidateFormAction.actionType: ValidateFormAction(),
    UpdateDataAction.actionType: UpdateDataAction(),
    SignoutAction.actionType: SignoutAction(),
    StringManipulatorAction.actionType: StringManipulatorAction(),
    CaptureLocationAction.actionType: CaptureLocationAction(),
    ReorderListAction.actionType: ReorderListAction(),
    ShowPopup.actionType: ShowPopup(),
    HidePopup.actionType: HidePopup(),
    ShareAction.actionType: ShareAction(),
    CopyAction.actionType: CopyAction(),
    TimerAction.actionType: TimerAction(),
    UpdateDataInStorageAction.actionType: UpdateDataInStorageAction(),
    OpenWebViewAction.actionType: OpenWebViewAction(),
    CallJsFunctionAction.actionType: CallJsFunctionAction(),
    OpenPdfAction.actionType: OpenPdfAction(),
    SignInAction.actionType: SignInAction(),
    ListManipulatorAction.actionType: ListManipulatorAction(),
    ScannerAction.actionType: ScannerAction(),
    CheckLocationStatusAction.actionType: CheckLocationStatusAction(),
    EnvReadAction.actionType: EnvReadAction(),
    ShowBottomSheet.actionType: ShowBottomSheet(),
    CaptureBrowserData.actionType: CaptureBrowserData(),
    CaptureUserAgentMobile.actionType: CaptureUserAgentMobile(),
    ListOfMapManipulatorAction.actionType: ListOfMapManipulatorAction(),
    InitiateIterator.actionType: InitiateIterator(),
    IterateListAction.actionType: IterateListAction(),
    AddItemToListAction.actionType: AddItemToListAction(),
    ReadDeviceInfo.actionType: ReadDeviceInfo(),
    MathAction.actionType: MathAction(),
    UpdateTextFieldValueAction.actionType: UpdateTextFieldValueAction(),
    ExecuteJsonAction.actionType: ExecuteJsonAction(),
    ThrowSnackBarError.actionType: ThrowSnackBarError(),
    PickContactAction.actionType: PickContactAction(),
    ShowSnackbarAction.actionType: ShowSnackbarAction(),
    ExecuteAfterDelayAction.actionType: ExecuteAfterDelayAction(),
    FocusTextFieldAction.actionType: FocusTextFieldAction(),
    RestartAppAction.actionType: RestartAppAction(),
    UpdateGlobalDataAction.actionType: UpdateGlobalDataAction(),
    PickDateAction.actionType: const PickDateAction(),
  };

  void initActionProcessors() {
    addActions(actions: defaultActionProcessors);
    addActions(actions: getAdditionalActionProcessors());
  }

  void registerInitCallback({required Function(MiState state) callback}) {
    initCallback = callback;
  }

  Map<String, MiAction>? getAdditionalActionProcessors() {
    return null;
  }

  void updateContext({required BuildContext context}) async {
    this.context = context;
  }

  Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
    return null;
  }

  void getPageDataFromAPI({Map? pageArgs}) async {
    if (pageArgs != null) {
      Map? uiConfig;
      if (pageArgs['json'] != null) {
        uiConfig = jsonDecode(pageArgs['json']);
      }
      if (pageArgs['uiConfig'] != null) {
        uiConfig = pageArgs['uiConfig'];
      }
      miFactory = appRepository.miFactory;
      Map<String, IMiWidgetBuilder>? additionalBuilders =
          getAdditionalBuilders();
      miFactory.addBuilders(additionalBuilders: additionalBuilders);
      initActionProcessors();
      addActions(actions: appRepository.customActions);
      Widget? widget =
          miFactory.build(jsonDecode(jsonEncode(uiConfig ?? {})), this);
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
    initCallback?.call(state);
    bool toRefreshOnNotification =
        state.data['uiConfig']['toRefreshOnNotification'] ?? false;
    if (toRefreshOnNotification && notificationRepository != null) {
      _notificationSubscription =
          notificationRepository!.stream.listen(handleNotification);
    }
  }

  void handleNotification(MiNotification event) async {
    try {
      await invokeAction(action: 'init', widgetArgs: null);
    } catch (_) {}
  }

  FutureOr<void> invokeAction({
    required dynamic action,
    required Map? widgetArgs,
    Map? stateData,
  }) async {
    try {
      if (action != null) {
        Map data = Map.from(stateData ?? state.data);
        await reportingRepository?.log(
            "Executing action: ${action.toString()}, data: ${data.toString()}");
        data = await resolveAction(
            action: action, data: data, widgetArgs: widgetArgs);
        if (!isClosed) {
          emit(state.copyWith(
              data: data,
              updates: state.updates + 1,
              pageState: PageState.success) as T);
        }
      }
    } catch (e, stackTrace) {
      await reportingRepository?.reportError(e, stackTrace: stackTrace);
      handleError(exception: e);
    }
  }

  void handleError({required Object exception, StackTrace? stackTrace}) {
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

  Future<Map> resolveAction({
    required dynamic action,
    required Map data,
    required Map? widgetArgs,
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
          action: action,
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

  Future<Map> executeAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
    bool executeStartAndEnd = true,
  }) async {
    if (executeStartAndEnd) {
      await onExecuteStart(
        action: action,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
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
    if (executeStartAndEnd) {
      await onExecuteEnd(
        action: action,
        data: data,
        widgetArgs: widgetArgs,
      );
    }
    return data;
  }

  Future<void> onExecuteStart({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (state.pageState != PageState.loading) {
      if (action['actionType'] == 'apiCall') {
        if (action['showLoader'] != false) {
          emit(state.copyWith(
            pageState: PageState.silentLoading,
          ) as T);
        }
      } else if (action['actionType'] == 'captureLocation') {
        if (action['showLoader'] != false) {
          emit(state.copyWith(
            pageState: PageState.silentLoading,
          ) as T);
        }
      }
    }
  }

  Future<void> onExecuteEnd({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (state.pageState != PageState.loading) {
      if (action['actionType'] == 'apiCall') {
        emit(state.copyWith(
          pageState: PageState.silentSuccess,
        ) as T);
      } else if (action['actionType'] == 'captureLocation') {
        emit(state.copyWith(
          pageState: PageState.silentSuccess,
        ) as T);
      }
    }
  }

  FutureOr<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  });

  dynamic getData({
    required String key,
    required Map? widgetArgs,
  }) {
    return DataUtil.getValue(
      key: key,
      data: state.data,
      extraArgs: widgetArgs,
      context: context,
    );
  }

  dynamic getDataFromCubitConfig(
      {required String key, required Map? widgetArgs}) {
    return DataUtil.getValue(
      key: key,
      data: state.uiConfig['cubitConfig'],
      extraArgs: widgetArgs,
      context: context,
    );
  }

  void updateData({
    required String key,
    required dynamic value,
    required Map? widgetArgs,
  }) {
    Map data = Map.from(state.data);
    DataUtil.updateValue(
      key: key,
      value: value,
      data: data,
      extraArgs: widgetArgs,
      context: context,
    );
    if (!isClosed) {
      emit(state.copyWith(
          data: data,
          updates: state.updates + 1,
          pageState: PageState.success) as T);
    }
  }

  // dynamic _getValue(String dataKey, [Map? widgetArgs]) {
  //   return DataUtil.getValue(
  //     key: dataKey,
  //     data: cubit?.state.data,
  //     extraArgs: widgetArgs ?? this.widgetArgs,
  //     context: cubit!.context,
  //   );
  // }

  dynamic resolve(
    dynamic value, {
    bool root = false,
    Map? widgetArgs,
  }) {
    dynamic getValue(String dataKey) {
      if (root) {
        return getData(key: dataKey, widgetArgs: {});
      }
      return getData(key: dataKey, widgetArgs: widgetArgs);
    }

    if (value != null) {
      if (value is Map && value['condition'] != null) {
        value = ConditionalsUtil.resolveCondition(
          conditionMap: value,
          getValue: getValue,
        );
      }
      if (value is String) {
        if (value.isNotEmpty && value[0] == '\$') {
          value = getValue(value);
        } else {
          value = getValue(value) ?? value;
        }
      }
      return value;
    }
    return null;
  }

  void searchInList({
    required String? searchTerm,
    required String? listKey,
    required List? props,
    required String? nestedListKey,
    required List? nestedProps,
    required Map? widgetArgs,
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
      Map newWidgetArgs =
          DataUtil.updateWidgetArgs(widgetArgs, [listKey, '\${[$i]}']);
      bool hasMatch = checkMatch(list[i], props);
      bool itemHasMatch = false;
      if (nestedListKey != null && nestedProps != null) {
        List nestedList =
            getData(key: nestedListKey, widgetArgs: newWidgetArgs) ?? [];
        for (int j = 0; j < nestedList.length; j++) {
          Map newNestedWidgetArgs = DataUtil.updateWidgetArgs(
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
    if (kDebugMode) {
      debugPrint('MiCubit error: $error');
    }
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

  @override
  Future<void> close() {
    _notificationSubscription?.cancel();
    return super.close();
  }
}

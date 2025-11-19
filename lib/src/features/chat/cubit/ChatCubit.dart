import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/MiAction.dart';
import 'package:misrut_core/src/core/actions/ApiCallAction.dart';
import 'package:misrut_core/src/core/cubit/MiCubit.dart';
import 'package:misrut_core/src/core/exception/DoNothingException.dart';
import 'package:misrut_core/src/core/exception/ValidationException.dart';
import 'package:misrut_core/src/core/models/MiException.dart';
import 'package:misrut_core/src/core/models/PageState.dart';
import 'package:misrut_core/src/core/uiComponents/IMiWidgetBuilder.dart';
import 'package:misrut_core/src/core/utils/DataUtil.dart';
import 'package:misrut_core/src/features/chat/actions/ClearSuggestions.dart';
import 'package:misrut_core/src/features/chat/actions/AddMessage.dart';
import 'package:misrut_core/src/features/chat/actions/ClearTextField.dart';
import 'package:misrut_core/src/features/chat/actions/ClearChatImages.dart';
import 'package:misrut_core/src/features/chat/actions/InFlow.dart';
import 'package:misrut_core/src/features/chat/actions/SelectSuggestion.dart';
import 'package:misrut_core/src/features/chat/actions/SetSuggestions.dart';
import 'package:misrut_core/src/features/chat/actions/SetTextField.dart';
import 'package:misrut_core/src/features/chat/actions/UpdateInactiveIndex.dart';
import 'package:misrut_core/src/features/chat/ui/ChatHeader/ChatHeaderBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ActionMessage/ActionMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/AddressMessage/AddressMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCard/ChatMessageCardBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ChatMessageCardList/ChatMessageCardListBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CustomCardMessage/CustomCardChatBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ImageUploadMessage/ImageUploadMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/LargeCardChat/LargeCardChatBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageCardBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/SmallCardMessage/SmallCardMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CategoryMessage/CategoryMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/CollapsibleGroupMessage/CollapsibleGroupMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ImageMessage/ImageMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/MerchantMessage/MerchantMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/Message.dart';
import 'package:misrut_core/src/features/chat/ui/messages/Message/MessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderMessage/OrderMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/OrderSummaryMessage/OrderSummaryMessageBuilder.dart';
import 'package:misrut_core/src/features/chat/ui/messages/ProductMessage/ProductMessageBuilder.dart';
import 'package:misrut_core/src/features/location/actions/CaptureLocationAction.dart';
import 'package:misrut_core/src/features/notification/MiNotification.dart';
import 'package:universal_html/html.dart' as html;

part 'ChatState.dart';

class ChatCubit<T extends ChatState> extends MiCubit<T> {
  final TextEditingController chatController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();

  static const String messagesKey = "_MESSAGES";
  static const String suggestionsKey = "_SUGGESTIONS";
  static const String textFieldPropsKey = "_TEXT_FIELD_PROPS";
  static const String inactiveIndexKey = "\${_INACTIVE_INDEX}";
  static const String seenOffsetKey = "\${_SEEN_OFFSET}";
  late StreamSubscription<MiNotification> _notificationSubscription;

  double seenOffset = 0;

  ChatCubit({
    required super.context,
    T? initialState,
  }) : super(initialState ?? (ChatState.init() as T));

  dynamic defaultErrorAction = [
    {
      "actionType": "addMessage",
      "message": {
        "component": "message",
        "text": "Whoops! Something went wrong!",
      }
    },
    {
      "actionType": "setSuggestions",
      "suggestions": [
        {
          "text": "Refresh",
          "action": {
            "actionType": "inFlow",
            "nextAction": "refresh",
            "inputMessage": "Refresh"
          }
        }
      ]
    }
  ];

  @override
  Map<String, MiAction>? getAdditionalActionProcessors() {
    Map<String, MiAction>? additionalActionProcessors = {
      AddMessageAction.actionType: const AddMessageAction(),
      SetTextFieldAction.actionType: const SetTextFieldAction(),
      SetSuggestionsAction.actionType: const SetSuggestionsAction(),
      SelectSuggestionAction.actionType: const SelectSuggestionAction(),
      ClearSuggestionsAction.actionType: const ClearSuggestionsAction(),
      ClearTextFieldAction.actionType: const ClearTextFieldAction(),
      ClearChatImagesAction.actionType: const ClearChatImagesAction(),
      InFlowAction.actionType: const InFlowAction(),
      UpdateInactiveIndexAction.actionType: const UpdateInactiveIndexAction(),
    };
    Map<String, MiAction>? additionalChatActionProcessors =
        getAdditionalChatActionProcessors();
    if (additionalChatActionProcessors != null) {
      additionalActionProcessors.addAll(additionalChatActionProcessors);
    }
    return additionalActionProcessors;
  }

  Map<String, MiAction>? getAdditionalChatActionProcessors() {
    return null;
  }

  @override
  Map<String, IMiWidgetBuilder>? getAdditionalBuilders() {
    Map<String, IMiWidgetBuilder>? additionalBuilders = {
      // ChatPageLayoutBuilder.componentName: const ChatPageLayoutBuilder(),
      ChatHeaderBuilder.componentName: const ChatHeaderBuilder(),
      MessageBuilder.componentName: const MessageBuilder(),
      ChatMessageCardListBuilder.componentName:
          const ChatMessageCardListBuilder(),
      ChatMessageCardBuilder.componentName: const ChatMessageCardBuilder(),
      CustomCardChatBuilder.componentName: const CustomCardChatBuilder(),
      SmallCardMessageBuilder.componentName: const SmallCardMessageBuilder(),
      ActionMessageBuilder.componentName: const ActionMessageBuilder(),
      ProductMessageBuilder.componentName: const ProductMessageBuilder(),
      ProductMessageCardBuilder.componentName:
          const ProductMessageCardBuilder(),
      CategoryMessageBuilder.componentName: const CategoryMessageBuilder(),
      OrderSummaryMessageBuilder.componentName:
          const OrderSummaryMessageBuilder(),
      OrderMessageBuilder.componentName: const OrderMessageBuilder(),
      MerchantMessageBuilder.componentName: const MerchantMessageBuilder(),
      ImageMessageBuilder.componentName: const ImageMessageBuilder(),
      AddressMessageBuilder.componentName: const AddressMessageBuilder(),
      CollapsibleGroupMessageBuilder.componentName:
          const CollapsibleGroupMessageBuilder(),
      LargeCardChatBuilder.componentName: const LargeCardChatBuilder(),
      ImageUploadMessageBuilder.componentName:
          const ImageUploadMessageBuilder(),
    };
    Map<String, IMiWidgetBuilder>? additionalChatBuilders =
        getAdditionalChatBuilders();
    if (additionalChatBuilders != null) {
      additionalBuilders.addAll(additionalChatBuilders);
    }
    return additionalBuilders;
  }

  Map<String, IMiWidgetBuilder>? getAdditionalChatBuilders() {
    return null;
  }

  @override
  void handleError({required Object exception, StackTrace? stackTrace}) async {
    if (exception is MiException) {
      if (exception is DoNothingException || exception is ValidationException) {
        return;
      }
    }
    //TODO: Figure out logic to check if loading msg is actually loading msg is always
    await removeLastLoadingMessage();
    await invokeAction(action: defaultErrorAction, widgetArgs: null);
  }

  @override
  void init() async {
    emit(state.copyWith(
        pageState: PageState.success,
        messages: [],
        data: Map.from(state.pageArgs)) as T);
    updateData(key: "\${_MESSAGES}", value: [], widgetArgs: {});
    updateData(key: inactiveIndexKey, value: -1, widgetArgs: {});
    seenOffset = 0;
    // updateData(key: seenOffsetKey, value: 0.toDouble(), widgetArgs: {});
    updateData(key: "\${$textFieldPropsKey}", value: {
      "label": "Message",
      "value": "\${message}",
      "nextAction": null,
    }, widgetArgs: {});
    updateData(key: "\${message}", value: null, widgetArgs: {});
    bool buildOnChatActions =
        state.data['uiConfig']['buildOnChatActions'] ?? false;
    if (buildOnChatActions && notificationRepository != null) {
      _notificationSubscription =
          notificationRepository!.stream.listen(handleNotification);
    }
    dynamic defaultErrorAction = state.uiConfig["defaultErrorAction"];
    if (defaultErrorAction != null) {
      this.defaultErrorAction = defaultErrorAction;
    }
    initChat();
    await invokeAction(action: 'init', widgetArgs: null);
    if (kIsWeb) {
      html.window.addEventListener('flutter-tab-hidden', (event) {});

      html.window.addEventListener('flutter-tab-visible', (event) {
        focusNode.unfocus();
      });

      html.window.addEventListener('flutter-window-blur', (event) {});

      html.window.addEventListener('flutter-window-focus', (event) {
        focusNode.unfocus();
      });
    }
  }

  @override
  void handleNotification(MiNotification event) async {
    // add message as stream updates
    try {
      Map? resolvedData = jsonDecode(event.data?["data"]);
      Map? resolvedMetaData = jsonDecode(event.data?["metaData"]);
      updateData(
        key: "\${${event.messageId}}",
        value: resolvedData,
        widgetArgs: {},
      );
      Map widgetArgs = {
        "keys": ["\${${event.messageId}}"]
      };
      // print(event.data);
      invokeAction(
        action: resolvedMetaData?["chatActions"],
        widgetArgs: widgetArgs,
      );
    } catch (_) {}
  }

  void initChat() async {}

  Future<void> addLoadingMessage({
    required Map data,
  }) async {
    List messagesState = (DataUtil.getValue(
              key: "\${_MESSAGES}",
              data: data,
              extraArgs: {},
              context: context,
            ) as List? ??
            [])
        .toList();
    messagesState.add({});
    DataUtil.updateValue(
      key: "\${_MESSAGES}",
      value: messagesState,
      data: data,
      extraArgs: {},
    );
    List<Widget> messages = state.messages.toList();
    messages.add(Message.empty(cubit: this));
    emit(state.copyWith(
        messages: messages, data: data, updates: state.updates + 1) as T);
  }

  Future<void> removeLastLoadingMessage() async {
    List messagesState =
        (getData(key: "\${_MESSAGES}", widgetArgs: null) as List? ?? [])
            .toList();
    messagesState.removeLast();
    updateData(
      key: "\${_MESSAGES}",
      value: messagesState,
      widgetArgs: {},
    );
    List<Widget> messages = state.messages.toList();
    messages.removeLast();
    emit(state.copyWith(messages: messages, updates: state.updates + 1) as T);
  }

  @override
  Future<void> onExecuteStart({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (action['actionType'] == AddMessageAction.actionType) {
      if (action['message']['sentByClient'] != true) {
        await addLoadingMessage(data: data);
        Future.delayed(const Duration(milliseconds: 100)).then((value) async {
          smartScrollToBottom();
        });
      }
    } else if (action['actionType'] == CaptureLocationAction.actionType) {
      await addLoadingMessage(data: data);
      Future.delayed(const Duration(milliseconds: 100)).then((value) async {
        smartScrollToBottom();
      });
    } else if (action['actionType'] == ApiCallAction.actionType &&
        action['showLoadingMessage'] == true) {
      await addLoadingMessage(data: data);
      Future.delayed(const Duration(milliseconds: 100)).then((value) async {
        smartScrollToBottom();
      });
    } else if (action['actionType'] == ClearSuggestionsAction.actionType) {
      DataUtil.updateValue(
        key: "\${$suggestionsKey}",
        value: [],
        data: data,
        extraArgs: null,
      );
      emit(state.copyWith(data: data, updates: state.updates + 1) as T);
    }
    if (action['actionType'] == ClearTextFieldAction.actionType) {
      DataUtil.updateValue(
        key: "\${$textFieldPropsKey}",
        value: {
          "label": "Message",
          "value": "\${message}",
          "validationRegex": null,
          "validationMessage": null,
          "nextAction": null,
        },
        data: data,
        extraArgs: null,
      );
      emit(state.copyWith(data: data, updates: state.updates + 1) as T);
    }
  }

  @override
  Future<void> onExecuteEnd({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    if (action['actionType'] == AddMessageAction.actionType) {
      smartScrollToBottom();
      if (action['messageUI'] != null) {
        Map message = action.remove('resolvedMessage');
        List<Widget> messages = state.messages.toList();
        if (message['sentByClient'] != true) {
          Duration delay = const Duration(milliseconds: 400);
          if (message['delay'] != null) {
            delay = Duration(milliseconds: message['delay']);
          }
          await Future.delayed(delay);
          DataUtil.updateValue(
            key: getMessageDataKey(index: message['index'], key: "loaded"),
            value: true,
            data: data,
            extraArgs: {},
          );
          messages.removeLast();
          messages.add(action.remove('messageUI'));
          emit(state.copyWith(
              messages: messages, data: data, updates: state.updates + 1) as T);
          Future.delayed(const Duration(milliseconds: 300)).then((value) async {
            smartScrollToBottom();
          });
        } else {
          // scrollToBottom();
          await slowScrollToBottom();
          messages.add(action.remove('messageUI'));
          emit(state.copyWith(
              messages: messages, data: data, updates: state.updates + 1) as T);
          updateSeenOffset();
          await resolveAction(
            action: {
              "actionType": "updateInactiveIndex",
              "index": message['index'] - 1,
            },
            data: data,
            widgetArgs: widgetArgs,
          );
          await Future.delayed(const Duration(milliseconds: 300));
        }
      } else {
        removeLastLoadingMessage();
        var errorAction = action['errorAction'];
        if (errorAction != null) {
          action.remove('errorAction');
          var errorData = action['errorData'] ?? {};
          Map dataWithErrorData = {...data, ...errorData};
          await resolveAction(
            action: errorAction,
            data: dataWithErrorData,
            widgetArgs: widgetArgs,
          );
        } else {
          await resolveAction(
            action: defaultErrorAction,
            data: data,
            widgetArgs: widgetArgs,
          );
        }
        throw DoNothingException();
      }
    } else if (action['actionType'] == CaptureLocationAction.actionType) {
      await removeLastLoadingMessage();
      Future.delayed(const Duration(milliseconds: 100)).then((value) async {
        smartScrollToBottom();
      });
    } else if (action['actionType'] == ApiCallAction.actionType &&
        action['showLoadingMessage'] == true) {
      await removeLastLoadingMessage();
      Future.delayed(const Duration(milliseconds: 100)).then((value) async {
        smartScrollToBottom();
      });
    } else {
      emit(state.copyWith(data: data, updates: state.updates + 1) as T);
    }
  }

  String getMessageDataKey({required int index, String? key}) {
    if (key == null) {
      return "\${_MESSAGES[$index]}";
    }
    return "\${_MESSAGES[$index].$key}";
  }

  dynamic getMessageData({
    required int index,
    required String? key,
    Map widgetArgs = const {},
  }) {
    return getData(
      key: getMessageDataKey(index: index, key: key),
      widgetArgs: widgetArgs,
    );
  }

  void updateMessageData({
    required int index,
    required String key,
    required dynamic value,
    Map widgetArgs = const {},
  }) {
    updateData(
      key: getMessageDataKey(index: index, key: key),
      value: value,
      widgetArgs: widgetArgs,
    );
  }

  void scrollToBottom() {
    if (scrollController.hasClients == true) {
      scrollController.animateTo(scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100), curve: Curves.easeIn);
    }
    // scrollController.jumpTo(scrollController.position.maxScrollExtent);
  }

  Future<void> slowScrollToBottom() async {
    if (scrollController.hasClients == true) {
      double offset = scrollController.offset;
      double maxOffset = scrollController.position.maxScrollExtent;
      if ((maxOffset - offset) > 300) {
        await scrollController
            .animateTo(maxOffset,
                duration: Duration(
                    milliseconds: (((maxOffset - offset) / 4)).round()),
                curve: Curves.easeIn)
            .then((_) {
          updateSeenOffset();
        });
      } else {
        await scrollController
            .animateTo(maxOffset,
                duration: const Duration(milliseconds: 100),
                curve: Curves.decelerate)
            .then((_) {
          updateSeenOffset();
        });
      }
    }
    // scrollController.jumpTo(scrollController.position.maxScrollExtent);
  }

  void scrollToOffset(double offset) {
    if (scrollController.hasClients == true) {
      scrollController.animateTo(offset,
          duration: const Duration(milliseconds: 100), curve: Curves.easeIn);
    }
    // scrollController.jumpTo(scrollController.position.maxScrollExtent);
  }

  void updateSeenOffset() {
    double? maxOffset;
    if (scrollController.hasClients == true) {
      maxOffset = scrollController.position.maxScrollExtent;
    }
    if (maxOffset != null) {
      seenOffset = maxOffset;
      // updateData(key: seenOffsetKey, value: maxOffset, widgetArgs: {});
    }
  }

  void smartScrollToBottom() {
    if (scrollController.hasClients == false) {
      return;
    }
    double offset = scrollController.offset;
    double maxOffset = scrollController.position.maxScrollExtent;
    double threshold = scrollController.position.viewportDimension;
    if (maxOffset != 0 && seenOffset != 0) {
      if ((maxOffset - seenOffset) < threshold) {
        scrollToBottom();
      } else if ((seenOffset + threshold) != offset) {
        scrollToOffset(seenOffset + threshold);
      }
    }
  }

  void scrollToPosition(String scrollPosition) async {
    if (scrollPosition != 'current') {
      Future.delayed(const Duration(milliseconds: 300)).then((value) async {
        double offset = scrollController.offset;
        double maxOffset = scrollController.position.maxScrollExtent;
        double newOffset = 0;
        switch (scrollPosition) {
          case "top":
            newOffset = offset + ((maxOffset - offset) * 0.3);
            break;
          case "middle":
            newOffset = offset + ((maxOffset - offset) * 0.65);
            break;
          case "bottom":
            newOffset = maxOffset;
            break;
        }
        if (newOffset != 0) {
          scrollController.animateTo(newOffset,
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeIn);
        }
      });
    }
  }

  @override
  Future<Map> invokeCustomAction({
    required Map action,
    required Map data,
    required Map? widgetArgs,
  }) async {
    return data;
  }

  FutureOr<void> selectSuggestion({
    required Map<dynamic, dynamic> suggestion,
    required Map? widgetArgs,
  }) async {
    suggestion['actionType'] = SelectSuggestionAction.actionType;
    await invokeAction(
      action: suggestion,
      widgetArgs: widgetArgs,
    );
  }

  FutureOr<void> handleTextInput({String? imageStorageKey, Map? widgetArgs}) async {
    String inputText = chatController.text;
    
    // Use provided key or fallback to default
    String storageKey = imageStorageKey ?? "\${CHAT_UPLOADED_IMAGES}";
    // Use provided widgetArgs or null (null means global scope)
    Map? storageWidgetArgs = widgetArgs;
    
    // Get current images BEFORE clearing - use same widgetArgs as storage
    List images = getData(key: storageKey, widgetArgs: storageWidgetArgs) ?? [];
    
    // ALWAYS clear images immediately when send is clicked, regardless of text or other conditions
    // This ensures images are removed from UI even if message sending fails or returns early
    updateData(key: storageKey, value: [], widgetArgs: storageWidgetArgs);
    
    String? textFieldNextAction =
        getData(key: "\${$textFieldPropsKey.nextAction}", widgetArgs: {});
    if (textFieldNextAction == null) {
      // chatController.clear();
      // focusNode.unfocus();
      return;
    }
    String? resolvedValidationRegex = getData(
      key: "\${$textFieldPropsKey.validationRegex}",
      widgetArgs: null,
    );
    if (resolvedValidationRegex != null) {
      RegExp regExp = RegExp(resolvedValidationRegex);
      if (!regExp.hasMatch(inputText)) {
        chatController.clear();
        String resolvedValidationMessage = getData(
              key: "\${$textFieldPropsKey.validationMessage}",
              widgetArgs: null,
            ) ??
            "Invalid input!";
        await invokeAction(
          action: [
            {
              "actionType": "addMessage",
              "message": {
                "component": "message",
                "text": inputText,
                "sentByClient": true,
                "images": images,
              }
            },
            {
              "actionType": "addMessage",
              "message": {
                "component": "message",
                "text": resolvedValidationMessage,
              }
            },
          ],
          widgetArgs: {},
        );
        return;
      }
    }
    String textFieldValueKey =
        getData(key: "\${$textFieldPropsKey.value}", widgetArgs: {});
    
    // Clear text field first
    chatController.clear();
    focusNode.unfocus();
    
    // Images are already cleared above (before any early returns)
    // Now proceed with the rest of the actions
    invokeAction(
      action: [
        {
          "actionType": "clearSuggestions",
        },
        {
          "actionType": "updateData",
          "key": textFieldValueKey,
          "value": inputText,
        },
        {
          "actionType": "clearTextField",
        },
        {
          "actionType": "addMessage",
          "message": {
            "component": "message",
            "text": inputText,
            "sentByClient": true,
            "images": images,
          }
        },
        textFieldNextAction,
      ],
      widgetArgs: storageWidgetArgs,
    );
  }

  int getInactiveIndex() {
    return (getData(key: inactiveIndexKey, widgetArgs: {}) ?? -1);
  }

  @override
  Future<void> close() {
    _notificationSubscription.cancel();
    return super.close();
  }
}

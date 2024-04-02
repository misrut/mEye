part of 'ChatCubit.dart';

class ChatState extends MiState {
  final List<Widget> messages;

  const ChatState({
    required super.data,
    required super.uiConfig,
    required super.pageArgs,
    required super.ui,
    required super.pageState,
    required super.stateMessage,
    required super.updates,
    required this.messages,
  });

  factory ChatState.init() {
    return const ChatState(
      data: {},
      uiConfig: {},
      pageArgs: {},
      ui: null,
      pageState: PageState.loading,
      stateMessage: "working",
      updates: 0,
      messages: [],
    );
  }

  @override
  ChatState copyWith({
    Map<String, dynamic>? data,
    Map<String, dynamic>? uiConfig,
    Map<String, dynamic>? pageArgs,
    Widget? ui,
    PageState? pageState,
    String? stateMessage,
    int? updates,
    List<Widget>? messages,
  }) {
    return ChatState(
      data: data ?? this.data,
      uiConfig: uiConfig ?? this.uiConfig,
      pageArgs: pageArgs ?? this.pageArgs,
      ui: ui ?? this.ui,
      pageState: pageState ?? this.pageState,
      stateMessage: stateMessage ?? this.stateMessage,
      updates: updates ?? this.updates,
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object?> get props => [
        data,
        uiConfig,
        pageArgs,
        ui,
        pageState,
        stateMessage,
        updates,
        messages
      ];
}

part of 'GLCubit.dart';

class GLState extends MiState {
  const GLState({
    required super.data,
    required super.uiConfig,
    required super.pageArgs,
    required super.ui,
    required super.pageState,
    required super.stateMessage,
    required super.updates,
  });

  factory GLState.init() {
    return const GLState(
      data: {},
      uiConfig: {},
      pageArgs: {},
      ui: null,
      pageState: PageState.loading,
      stateMessage: "working",
      updates: 0,
    );
  }

  @override
  GLState copyWith({
    Map<String, dynamic>? data,
    Map<String, dynamic>? uiConfig,
    Map<String, dynamic>? pageArgs,
    Widget? ui,
    PageState? pageState,
    String? stateMessage,
    int? updates,
  }) {
    return GLState(
      data: data ?? this.data,
      uiConfig: uiConfig ?? this.uiConfig,
      pageArgs: pageArgs ?? this.pageArgs,
      ui: ui ?? this.ui,
      pageState: pageState ?? this.pageState,
      stateMessage: stateMessage ?? this.stateMessage,
      updates: updates ?? this.updates,
    );
  }

  @override
  List<Object?> get props =>
      [data, uiConfig, pageArgs, ui, pageState, stateMessage, updates];
}

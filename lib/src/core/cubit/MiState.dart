part of 'MiCubit.dart';

class MiState extends Equatable {
  final Map<String, dynamic> data;
  final Map<String, dynamic> uiConfig;
  final Map<String, dynamic> pageArgs;
  final Widget? ui;
  final PageState pageState;
  final String stateMessage;
  final int updates;

  const MiState({
    required this.data,
    required this.uiConfig,
    required this.pageArgs,
    required this.ui,
    required this.pageState,
    required this.stateMessage,
    required this.updates,
  });

  factory MiState.init() {
    return const MiState(
      data: {},
      uiConfig: {},
      pageArgs: {},
      ui: null,
      pageState: PageState.loading,
      stateMessage: "working",
      updates: 0,
    );
  }

  MiState copyWith({
    Map<String, dynamic>? data,
    Map<String, dynamic>? uiConfig,
    Map<String, dynamic>? pageArgs,
    Widget? ui,
    PageState? pageState,
    String? stateMessage,
    int? updates,
  }) {
    return MiState(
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
  bool get stringify => true;

  @override
  List<Object?> get props =>
      [data, uiConfig, pageArgs, ui, pageState, stateMessage, updates];
}

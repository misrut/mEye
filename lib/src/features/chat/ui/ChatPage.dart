import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class ChatPage extends StatefulWidget {
  final String? uiConfig;
  final Map<String, dynamic>? pageArgs;

  const ChatPage({
    super.key,
    this.uiConfig,
    this.pageArgs,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late ChatCubit chatCubit;

  @override
  void initState() {
    super.initState();
    chatCubit = ChatCubit(context: context);
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] ??= widget.uiConfig;
    return MiPage<ChatCubit, ChatState>(
      cubit: chatCubit,
      pageArgs: updatedPageArgs,
    );
  }
}

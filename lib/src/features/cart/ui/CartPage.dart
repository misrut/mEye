import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/uiComponents/MiPage/MiPage.dart';
import 'package:misrut_core/src/features/cart/cubit/CartCubit.dart';
import 'package:misrut_core/src/features/chat/cubit/ChatCubit.dart';

class CartPage extends StatefulWidget {
  final String? uiConfig;
  final Map<String, dynamic>? pageArgs;

  const CartPage({
    super.key,
    this.uiConfig,
    this.pageArgs,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late CartCubit chatCubit;

  @override
  void initState() {
    super.initState();
    chatCubit = CartCubit(context: context);
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] ??= widget.uiConfig;
    return MiPage<CartCubit, ChatState>(
      cubit: chatCubit,
      pageArgs: updatedPageArgs,
    );
  }
}

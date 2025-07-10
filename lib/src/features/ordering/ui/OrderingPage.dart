import 'package:flutter/material.dart';
import 'package:misrut_core/misrut_core.dart';
import 'package:misrut_core/src/features/ordering/cubit/OrderingCubit.dart';

class OrderingPage extends StatefulWidget {
  final String? uiConfig;
  final Map? pageArgs;

  const OrderingPage({
    super.key,
    this.uiConfig,
    this.pageArgs,
  });

  @override
  State<OrderingPage> createState() => _OrderingPageState();
}

class _OrderingPageState extends State<OrderingPage> {
  late OrderingCubit orderingCubit;

  @override
  void initState() {
    super.initState();
    orderingCubit = OrderingCubit(context: context);
  }

  @override
  Widget build(BuildContext context) {
    Map updatedPageArgs = Map.from(widget.pageArgs ?? {});
    updatedPageArgs['json'] ??= widget.uiConfig;
    return MiPage<OrderingCubit, MiState>(
      cubit: orderingCubit,
      pageArgs: updatedPageArgs,
    );
  }
}

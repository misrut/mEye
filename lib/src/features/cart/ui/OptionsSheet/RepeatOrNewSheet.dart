import 'package:flutter/material.dart';

class RepeatOrNewSheet extends StatelessWidget {
  final String itemName;
  final List<Map> existingConfigs;
  final ValueChanged<Map> onRepeatConfig;
  final VoidCallback onAddNew;

  const RepeatOrNewSheet({
    super.key,
    required this.itemName,
    required this.existingConfigs,
    required this.onRepeatConfig,
    required this.onAddNew,
  });

  String _configSummary(Map config) {
    List selections =
        config['CUST_ORDER_DETAIL_SELECTED_OPTIONS']?['SELECTIONS'] ?? [];
    if (selections.isEmpty) return 'Last customization';
    return selections.map((s) => '${s['OPTION_NAME']}').join(', ');
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  String _formatPrice(dynamic value) {
    double number = _toDouble(value);
    if (number == number.roundToDouble()) {
      return number.toStringAsFixed(0);
    }
    return number.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add more $itemName?',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...existingConfigs.map((config) {
            int qty =
                int.tryParse('${config['CUST_ORDER_DETAIL_QTY'] ?? 0}') ?? 0;
            double unitPrice = _toDouble(
              config['CUST_ORDER_DETAIL_ITEM_PRICE'],
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _configSummary(config),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text('₹${_formatPrice(unitPrice)} x$qty'),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => onRepeatConfig(config),
                    child: const Text('Repeat'),
                  ),
                ],
              ),
            );
          }),
          const Divider(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onAddNew,
              child: const Text('Add new customization'),
            ),
          ),
        ],
      ),
    );
  }
}

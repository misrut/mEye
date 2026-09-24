import 'package:flutter/material.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:shimmer/shimmer.dart';

class BatchSelectionSheet extends MiStatefulWidget {
  final Map product;
  final Future<List<Map>?> Function() loadBatches;
  final Future<void> Function(Map selectedBatch, int quantity) onConfirmSelection;

  const BatchSelectionSheet({
    super.key,
    required super.componentConfig,
    required this.product,
    required this.loadBatches,
    required this.onConfirmSelection,
  });

  @override
  State<BatchSelectionSheet> createState() => _BatchSelectionSheetState();
}

class _BatchSelectionSheetState extends MiWidgetState<BatchSelectionSheet> {
  List<Map> _batches = [];
  bool _isLoading = true;
  String? _loadError;
  Map? _selectedBatch;
  int _quantity = 1;

  String _formatPrice(num value) {
    final number = value.toDouble();
    if (number == number.roundToDouble()) {
      return number.toStringAsFixed(0);
    }
    return number.toStringAsFixed(2);
  }

  @override
  void initState() {
    super.initState();
    _fetchBatches();
  }

  Future<void> _fetchBatches() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final results = await widget.loadBatches();
      if (!mounted) return;
      if (results == null) {
        setState(() {
          _isLoading = false;
          _loadError = 'Unable to load inventory batches.';
        });
        return;
      }
      setState(() {
        _batches = results;
        _isLoading = false;
        if (_batches.isNotEmpty) {
          _selectedBatch = _batches.first;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Failed to load inventory batches.';
      });
    }
  }

  Widget _buildHeader() {
    final imageUrl = (widget.product['ITEM_PHOTO_PATH'] as List?)?.firstOrNull as String?;
    final num basePrice = widget.product['ITEM_PRICE'] ?? 0;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 56,
            height: 56,
            color: resolveColor('white'),
            child: imageUrl == null
                ? Icon(
                    Icons.inventory_2_rounded,
                    size: 24,
                    color: resolveColor('primary') ?? Theme.of(context).primaryColor,
                  )
                : MiNetworkImage.internal(
                    cubit: widget.cubit!,
                    widgetArgs: widget.widgetArgs,
                    imageUrl: imageUrl,
                    width: 56,
                    height: 56,
                    borderRadius: 12,
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.product['ITEM_NAME'] ?? ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '₹${_formatPrice(basePrice)} | Select Stock Batch',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: resolveColor('onSurfaceVariant') ?? Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBatchTile(Map batch) {
    final dynamic currentBatchId = batch['batch_id'] ?? batch['BATCH_ID'];
    final dynamic selectedBatchId = _selectedBatch != null ? (_selectedBatch!['batch_id'] ?? _selectedBatch!['BATCH_ID']) : null;
    final bool isSelected = selectedBatchId != null && selectedBatchId == currentBatchId;
    final num qtyAvailable = batch['qty_available'] ?? batch['QTY_AVAILABLE'] ?? 0;
    final String batchCode = '${batch['batch_code'] ?? batch['BATCH_CODE'] ?? 'N/A'}';
    final String expiry = '${batch['expiry_date'] ?? batch['EXPIRY_DATE'] ?? 'No Expiry'}';
    final num unitCost = batch['unit_cost'] ?? batch['UNIT_COST'] ?? 0;
    final bool isOutOfStock = qtyAvailable <= 0;

    final Color primaryColor = resolveColor('primary') ?? Theme.of(context).primaryColor;
    final Color borderColor = isSelected
        ? primaryColor
        : (resolveColor('neutralVariant80') ?? const Color(0xFFD8DEE6));
    final Color bgColor = isSelected
        ? (resolveColor('primary98') ?? const Color(0xFFF1F7FF))
        : (resolveColor('white') ?? Colors.white);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isOutOfStock
            ? null
            : () {
                setState(() {
                  _selectedBatch = batch;
                });
              },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isOutOfStock ? Colors.grey.shade100 : bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1.0),
          ),
          child: Row(
            children: [
              Radio<bool>(
                value: true,
                groupValue: isSelected,
                activeColor: primaryColor,
                onChanged: isOutOfStock
                    ? null
                    : (_) {
                        setState(() {
                          _selectedBatch = batch;
                        });
                      },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Batch #$batchCode',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isOutOfStock ? Colors.grey : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Available: $qtyAvailable pcs | Expires: $expiry',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOutOfStock ? Colors.red : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              if (unitCost > 0)
                Text(
                  '₹${_formatPrice(unitCost)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQtyStepper() {
    final primary = resolveColor('primary') ?? Theme.of(context).primaryColor;
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: resolveColor('white') ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary, width: 1.2),
      ),
      child: Row(
        children: [
          IconButton(
            splashRadius: 20,
            onPressed: _quantity > 1
                ? () => setState(() {
                      _quantity -= 1;
                    })
                : null,
            icon: Icon(Icons.remove, color: primary),
          ),
          Text(
            '$_quantity',
            style: TextStyle(
              color: primary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            splashRadius: 20,
            onPressed: () => setState(() {
              _quantity += 1;
            }),
            icon: Icon(Icons.add, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final num basePrice = widget.product['ITEM_PRICE'] ?? 0;
    final num total = basePrice * _quantity;
    final bool canConfirm = _selectedBatch != null;

    return Row(
      children: [
        _buildQtyStepper(),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: canConfirm
                  ? () async {
                      await widget.onConfirmSelection(_selectedBatch!, _quantity);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: resolveColor('primary') ?? Theme.of(context).primaryColor,
                foregroundColor: resolveColor('onPrimary') ?? Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                canConfirm
                    ? 'Add Item | ₹${_formatPrice(total)}'
                    : 'Select Batch',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget? buildWidget(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              3,
              (_) => Container(
                height: 50,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_loadError != null || _batches.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 36, color: Colors.amber.shade800),
            const SizedBox(height: 8),
            Text(
              _loadError ?? 'No active inventory batches found for this item.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }

    return Container(
      color: resolveColor('white') ?? Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: resolveColor('neutralVariant90') ?? const Color(0xFFEAECEF),
                ),
              ),
            ),
            child: _buildHeader(),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _batches.map(_buildBatchTile).toList(),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: resolveColor('neutralVariant90') ?? const Color(0xFFEAECEF),
                ),
              ),
            ),
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';

class BatchEntrySheet extends MiStatefulWidget {
  final Map product;
  final String? initialBatchCode;
  final int? initialQuantity;
  final String? initialExpiryDate;
  final String? oldCartLineKey;
  /// False when the merchant does not track batches: no batch code or expiry is asked, the stock goes to the item's one running count.
  final bool showBatchFields;
  final Future<void> Function(String batchCode, int quantity, String? expiryDate)
      onConfirmSelection;

  const BatchEntrySheet({
    super.key,
    required super.componentConfig,
    required this.product,
    this.initialBatchCode,
    this.initialQuantity,
    this.initialExpiryDate,
    this.oldCartLineKey,
    this.showBatchFields = true,
    required this.onConfirmSelection,
  });

  @override
  State<BatchEntrySheet> createState() => _BatchEntrySheetState();
}

class _BatchEntrySheetState extends MiWidgetState<BatchEntrySheet> {
  late final TextEditingController _batchCodeController;
  late final TextEditingController _qtyController;
  DateTime? _selectedExpiry;
  int _quantity = 1;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final String defaultBatchCode = widget.initialBatchCode ??
        widget.product['CUST_ORDER_DETAIL_BATCH_CODE'] ??
        widget.product['BATCH_CODE'] ??
        '';
    final int defaultQty = widget.initialQuantity ??
        int.tryParse('${widget.product['CUST_ORDER_DETAIL_QTY'] ?? widget.product['qty'] ?? ''}') ??
        1;
    final String? defaultExpiry = widget.initialExpiryDate ??
        widget.product['CUST_ORDER_DETAIL_EXPIRY_DATE'] ??
        widget.product['EXPIRY_DATE'] ??
        widget.product['expiry'];

    _batchCodeController = TextEditingController(text: defaultBatchCode);
    _quantity = defaultQty > 0 ? defaultQty : 1;
    _qtyController = TextEditingController(text: '$_quantity');
    if (defaultExpiry != null && defaultExpiry.isNotEmpty) {
      _selectedExpiry = DateTime.tryParse(defaultExpiry);
    }

    _qtyController.addListener(_onQtyTextChanged);
  }

  @override
  void dispose() {
    _batchCodeController.dispose();
    _qtyController.removeListener(_onQtyTextChanged);
    _qtyController.dispose();
    super.dispose();
  }

  void _onQtyTextChanged() {
    final parsed = int.tryParse(_qtyController.text);
    if (parsed != null && parsed > 0 && parsed != _quantity) {
      setState(() {
        _quantity = parsed;
      });
    }
  }

  void _updateQuantity(int newQty) {
    if (newQty <= 0) return;
    setState(() {
      _quantity = newQty;
      _qtyController.text = '$_quantity';
    });
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiry ?? now.add(const Duration(days: 180)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _selectedExpiry = picked;
      });
    }
  }

  Widget _buildHeader() {
    final imageUrl =
        (widget.product['ITEM_PHOTO_PATH'] as List?)?.firstOrNull as String?;
    final String itemName =
        widget.product['ITEM_NAME'] ?? widget.product['CUST_ORDER_DETAIL_ITEM_NAME'] ?? 'Product';
    final num basePrice =
        widget.product['ITEM_PRICE'] ?? widget.product['CUST_ORDER_DETAIL_ITEM_PRICE'] ?? 0;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 56,
            height: 56,
            color: resolveColor('surfaceContainerHigh') ?? Colors.grey.shade200,
            child: imageUrl == null
                ? Icon(
                    Icons.inventory_2_rounded,
                    size: 28,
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
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Price: ₹$basePrice',
                style: TextStyle(
                  fontSize: 13,
                  color: resolveColor('onSurfaceVariant') ?? Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQtyField() {
    final primary = resolveColor('primary') ?? Theme.of(context).primaryColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quantity',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  IconButton(
                    splashRadius: 20,
                    icon: Icon(Icons.remove, color: _quantity > 1 ? primary : Colors.grey),
                    onPressed: _quantity > 1 ? () => _updateQuantity(_quantity - 1) : null,
                  ),
                  SizedBox(
                    width: 70,
                    child: TextField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    splashRadius: 20,
                    icon: Icon(Icons.add, color: primary),
                    onPressed: () => _updateQuantity(_quantity + 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBatchCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Batch Code / Lot No.',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _batchCodeController,
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'e.g. BATCH-001',
            prefixIcon: const Icon(Icons.qr_code_2, size: 20),
            isDense: true,
            filled: true,
            fillColor: resolveColor('surfaceContainerLow') ?? Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryField() {
    final dateText = _selectedExpiry != null
        ? _selectedExpiry!.toIso8601String().substring(0, 10)
        : 'Select Expiry Date';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expiry Date',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickExpiryDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: resolveColor('surfaceContainerLow') ?? Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 20,
                  color: _selectedExpiry != null
                      ? resolveColor('primary') ?? Theme.of(context).primaryColor
                      : Colors.grey.shade600,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dateText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: _selectedExpiry != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: _selectedExpiry != null
                          ? Colors.black87
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
                if (_selectedExpiry != null)
                  GestureDetector(
                    onTap: () => setState(() => _selectedExpiry = null),
                    child: const Icon(Icons.close, size: 18, color: Colors.grey),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final bool canSubmit =
        (!widget.showBatchFields || _batchCodeController.text.trim().isNotEmpty) &&
            _quantity > 0 &&
            !_isSubmitting;
    final primary = resolveColor('primary') ?? Theme.of(context).primaryColor;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: canSubmit
            ? () async {
                setState(() => _isSubmitting = true);
                try {
                  final String batchCode =
                      widget.showBatchFields ? _batchCodeController.text.trim() : 'DEFAULT';
                  final String? expiryStr = widget.showBatchFields
                      ? _selectedExpiry?.toIso8601String().substring(0, 10)
                      : null;
                  await widget.onConfirmSelection(batchCode, _quantity, expiryStr);
                  if (mounted) {
                    Navigator.of(context).pop();
                  }
                } finally {
                  if (mounted) {
                    setState(() => _isSubmitting = false);
                  }
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(
                widget.showBatchFields
                    ? (widget.oldCartLineKey != null ? 'Update Batch' : 'Add Batch to Bill')
                    : (widget.oldCartLineKey != null ? 'Update' : 'Add to Bill'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }

  @override
  Widget buildWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildHeader(),
            const Divider(height: 28),
            _buildQtyField(),
            const SizedBox(height: 16),
            if (widget.showBatchFields) ...[
              _buildBatchCodeField(),
              const SizedBox(height: 16),
              _buildExpiryField(),
            ],
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }
}

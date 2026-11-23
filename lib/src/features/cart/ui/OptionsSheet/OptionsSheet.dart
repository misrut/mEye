import 'package:flutter/material.dart';
import 'package:meye/src/core/uiComponents/MiNetworkImage/MiNetworkImage.dart';
import 'package:meye/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:meye/src/features/cart/utils/CartLineKeyUtil.dart';
import 'package:meye/src/features/cart/utils/OptionsSheetDataUtil.dart';
import 'package:shimmer/shimmer.dart';

class OptionsSheet extends MiStatefulWidget {
  final Map product;
  final Map<int, List<int>>? preFilledSelections;
  final String? preFilledCartLineKey;

  /// Menu field for item id (e.g. `ITEM_ID`) after cart key → menu key resolution.
  final String menuProductIdKey;

  /// Cart line qty field (e.g. `CUST_ORDER_DETAIL_QTY`).
  final String cartQuantityKey;

  final Future<Map?> Function() loadOptions;

  final Future<void> Function(Map<String, dynamic> selectionData)
  onIncrementSelection;
  final Future<void> Function(String cartLineKey) onDecrementLine;

  const OptionsSheet({
    super.key,
    required super.componentConfig,
    required this.product,
    required this.menuProductIdKey,
    required this.cartQuantityKey,
    required this.loadOptions,
    required this.onIncrementSelection,
    required this.onDecrementLine,
    this.preFilledSelections,
    this.preFilledCartLineKey,
  });

  @override
  State<OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends MiWidgetState<OptionsSheet> {
  late final Map<int, List<int>> selections;
  List<Map> _optionGroups = [];
  List<Map> _combinations = [];
  bool _isLoading = true;
  String? _loadError;
  int _selectedQty = 1;
  String? _lastQtySyncLineKey;

  String _formatPrice(num value) {
    final number = value.toDouble();
    if (number == number.roundToDouble()) {
      return number.toStringAsFixed(0);
    }
    return number.toStringAsFixed(2);
  }

  int? _groupId(Map group) => OptionsSheetDataUtil.readId(group['GROUP_ID']);

  int? _optionId(Map option) =>
      OptionsSheetDataUtil.readId(option['OPTION_ID']);

  List<int> _selectedForGroup(int groupId) => selections[groupId] ?? [];

  bool _isOptionSelected(Map group, Map option) {
    final int? groupId = _groupId(group);
    final int? optionId = _optionId(option);
    if (groupId == null || optionId == null) return false;
    return _selectedForGroup(groupId).contains(optionId);
  }

  @override
  void initState() {
    super.initState();
    selections = {...?widget.preFilledSelections};
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final optionData = await widget.loadOptions();
      if (!mounted) return;
      if (optionData == null) {
        setState(() {
          _isLoading = false;
          _loadError = 'Unable to load options right now.';
        });
        return;
      }
      setState(() {
        _optionGroups = OptionsSheetDataUtil.readOptionGroups(optionData);
        _combinations = OptionsSheetDataUtil.readCombinations(optionData);
        _isLoading = false;
        _applyDefaultSelectionsForRequiredGroups();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Unable to load options right now.';
      });
    }
  }

  void _applyDefaultSelectionsForRequiredGroups() {
    for (final group in _activeGroups()) {
      if (!OptionsSheetDataUtil.groupRequiresSelection(group)) continue;
      final int? groupId = _groupId(group);
      if (groupId == null) continue;
      if (_selectedForGroup(groupId).isNotEmpty) continue;
      final options = _activeOptions(group);
      if (options.isEmpty) continue;
      final int? optionId = _optionId(options.first);
      if (optionId == null) continue;
      selections[groupId] = [optionId];
    }
  }

  List<Map> _activeGroups() =>
      OptionsSheetDataUtil.activeGroups(_optionGroups);

  List<Map> _activeOptions(Map group) =>
      OptionsSheetDataUtil.activeOptions(group);

  bool _allRequiredSatisfied() {
    for (final group in _activeGroups()) {
      if (!OptionsSheetDataUtil.groupRequiresSelection(group)) continue;
      final int? groupId = _groupId(group);
      if (groupId == null) return false;
      if (!OptionsSheetDataUtil.isSelectionSatisfied(
        group,
        _selectedForGroup(groupId).length,
      )) {
        return false;
      }
    }
    return true;
  }

  List<int> _selectedVariantIds() {
    List<int> variantIds = [];
    for (final group in _activeGroups()) {
      if (!OptionsSheetDataUtil.contributesToVariantPricing(group)) continue;
      final int? groupId = _groupId(group);
      if (groupId == null) continue;
      variantIds.addAll(_selectedForGroup(groupId));
    }
    variantIds.sort();
    return variantIds;
  }

  double _addonTotal() {
    double total = 0;
    for (final group in _activeGroups()) {
      if (!OptionsSheetDataUtil.isAddonGroup(group)) continue;
      final int? groupId = _groupId(group);
      if (groupId == null) continue;
      Set<int> selected = _selectedForGroup(groupId).toSet();
      for (final option in _activeOptions(group)) {
        final int? optionId = _optionId(option);
        if (optionId != null && selected.contains(optionId)) {
          total += OptionsSheetDataUtil.readDouble(option['OPTION_PRICE']);
        }
      }
    }
    return total;
  }

  Map? _matchedCombination() {
    if (_combinations.isEmpty) return null;
    List<int> selectedIds = _selectedVariantIds();
    for (final combination in _combinations) {
      if (!OptionsSheetDataUtil.isActiveStatus(combination['STATUS'])) continue;
      List<int> combinationIds =
          OptionsSheetDataUtil.combinationOptionIds(combination['OPTION_IDS']);
      if (selectedIds.length == combinationIds.length &&
          selectedIds.toSet().containsAll(combinationIds)) {
        return combination;
      }
    }
    return null;
  }

  double? _variantPrice() {
    List<Map> variantGroups = _activeGroups()
        .where(OptionsSheetDataUtil.contributesToVariantPricing)
        .toList();
    if (variantGroups.isEmpty) return 0;

    if (_combinations.isNotEmpty) {
      Map? combination = _matchedCombination();
      if (combination == null) return null;
      return OptionsSheetDataUtil.readDouble(combination['PRICE']);
    }

    double total = 0;
    for (final group in variantGroups) {
      final int? groupId = _groupId(group);
      if (groupId == null) continue;
      Set<int> selected = _selectedForGroup(groupId).toSet();
      for (final option in _activeOptions(group)) {
        final int? optionId = _optionId(option);
        if (optionId != null && selected.contains(optionId)) {
          total += OptionsSheetDataUtil.readDouble(option['OPTION_PRICE']);
        }
      }
    }
    return total;
  }

  double? _computedPrice() {
    double? variantPrice = _variantPrice();
    if (variantPrice == null) return null;
    if (!_allRequiredSatisfied()) return null;
    return variantPrice + _addonTotal();
  }

  List<Map<String, dynamic>> _selectionRows() {
    List<Map<String, dynamic>> rows = [];
    for (final group in _activeGroups()) {
      final int? groupId = _groupId(group);
      if (groupId == null) continue;
      Set<int> selected = _selectedForGroup(groupId).toSet();
      for (final option in _activeOptions(group)) {
        final int? optionId = _optionId(option);
        if (optionId == null || !selected.contains(optionId)) continue;
        rows.add({
          "GROUP_ID": groupId,
          "GROUP_NAME": OptionsSheetDataUtil.readString(group['GROUP_NAME']),
          "GROUP_TYPE": OptionsSheetDataUtil.groupType(group),
          "OPTION_ID": optionId,
          "OPTION_NAME": OptionsSheetDataUtil.readString(option['OPTION_NAME']),
          if (OptionsSheetDataUtil.isAddonGroup(group))
            "OPTION_PRICE": OptionsSheetDataUtil.readDouble(
              option['OPTION_PRICE'],
            ),
        });
      }
    }
    return rows;
  }

  String? _resolvedCartLineKey() {
    if (!_allRequiredSatisfied() || _computedPrice() == null) return null;
    List rows = _selectionRows();
    List optionIds =
        rows.map((r) => r['OPTION_ID']).where((id) => id != null).toList();
    dynamic itemId =
        widget.product[widget.menuProductIdKey] ?? widget.product['ITEM_ID'];
    return CartLineKeyUtil.build(itemId: itemId, optionIds: optionIds);
  }

  int _qtyOnCartLine(String? cartLineKey) {
    if (cartLineKey == null) return 0;
    Map productCartMap =
        widget.cubit?.getData(
          key: "\${root.cart.productCartMap}",
          widgetArgs: widget.widgetArgs ?? {},
        ) ??
        {};
    Map? line = productCartMap[cartLineKey];
    line ??= _findLineEntry(productCartMap, cartLineKey);
    if (line is! Map) return 0;
    return int.tryParse('${line[widget.cartQuantityKey] ?? 0}') ?? 0;
  }

  Map? _findLineEntry(Map productCartMap, String cartLineKey) {
    for (final e in productCartMap.entries) {
      if ('${e.key}' == cartLineKey && e.value is Map) {
        return e.value as Map;
      }
    }
    for (final v in productCartMap.values) {
      if (v is! Map) continue;
      if ('${v[CartLineKeyUtil.cartLineKeyField] ?? ''}' == cartLineKey) {
        return v;
      }
    }
    return null;
  }

  void _maybeSyncQtyFromSelection({
    required bool canConfirm,
    required String? currentLineKey,
  }) {
    final effectiveKey = canConfirm ? currentLineKey : null;
    if (_lastQtySyncLineKey == effectiveKey) return;
    _lastQtySyncLineKey = effectiveKey;

    final existingQty = _qtyOnCartLine(effectiveKey);
    final nextQty = existingQty > 0 ? existingQty : 1;
    if (nextQty == _selectedQty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _selectedQty = nextQty;
      });
    });
  }

  void _onOptionTap(Map group, Map option) {
    final int? groupId = _groupId(group);
    final int? optionId = _optionId(option);
    if (groupId == null || optionId == null) return;

    setState(() {
      selections[groupId] = OptionsSheetDataUtil.applyOptionTap(
        group: group,
        optionId: optionId,
        selected: _selectedForGroup(groupId),
      );
    });
  }

  Map<String, dynamic> _payload({
    required double? computedPrice,
    required double variantPrice,
    required double addonsTotal,
    required Map? matchedCombination,
    required int quantity,
  }) {
    return {
      "computedPrice": computedPrice,
      "variantPrice": variantPrice,
      "addonsTotal": addonsTotal,
      "combinationId": matchedCombination?['COMBINATION_ID'],
      "selections": _selectionRows(),
      "quantity": quantity,
    };
  }

  Widget _groupWidget(Map group) {
    String groupName = OptionsSheetDataUtil.readString(group['GROUP_NAME']);
    String groupType = OptionsSheetDataUtil.groupType(group);
    int minSelect = OptionsSheetDataUtil.effectiveMinSelect(group);
    int maxSelect = OptionsSheetDataUtil.maxSelect(group);
    final int? groupId = _groupId(group);
    Set<int> selected =
        groupId == null ? {} : _selectedForGroup(groupId).toSet();

    String selectionHint = '';
    if (minSelect > 0 && maxSelect > 0) {
      if (minSelect == maxSelect) {
        selectionHint = 'Select $minSelect';
      } else {
        selectionHint = 'Select $minSelect to $maxSelect';
      }
    } else if (maxSelect > 0) {
      selectionHint = 'Select up to $maxSelect';
    } else if (minSelect > 0) {
      selectionHint = 'Select at least $minSelect';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: resolveColor('white') ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: resolveColor('neutralVariant90') ?? const Color(0xFFEAECEF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      groupName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (selectionHint.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        selectionHint,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: resolveColor('onSurfaceVariant') ??
                              Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (groupType == 'addon' && maxSelect > 0)
                Text(
                  '${selected.length}/$maxSelect',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: resolveColor('onSurfaceVariant') ??
                        Theme.of(context).hintColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _activeOptions(group).map((option) {
              bool isSelected = _isOptionSelected(group, option);
              final optionPrice =
                  OptionsSheetDataUtil.readDouble(option['OPTION_PRICE']);
              String subtitle = '';
              if (groupType == 'addon' && optionPrice > 0) {
                subtitle = ' (+₹${_formatPrice(optionPrice)})';
              } else if (groupType == 'variant' && _combinations.isEmpty) {
                subtitle = ' (₹${_formatPrice(optionPrice)})';
              }
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _onOptionTap(group, option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? resolveColor('primary98') ??
                              const Color(0xFFF1F7FF)
                          : resolveColor('white') ?? Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? resolveColor('primary') ??
                                Theme.of(context).primaryColor
                            : resolveColor('neutralVariant80') ??
                                const Color(0xFFD8DEE6),
                      ),
                    ),
                    child: Text(
                      '${OptionsSheetDataUtil.readString(option['OPTION_NAME'])}$subtitle',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? resolveColor('primary') ??
                                Theme.of(context).primaryColor
                            : resolveColor('onSurface') ??
                                const Color(0xFF253040),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({required String priceText, required bool canConfirm}) {
    final imageUrl =
        (widget.product['ITEM_PHOTO_PATH'] as List?)?.firstOrNull as String?;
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
                    Icons.fastfood_rounded,
                    size: 24,
                    color:
                        resolveColor('primary') ??
                        Theme.of(context).primaryColor,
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
              Text(
                canConfirm ? priceText : 'Select required options',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ],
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
            onPressed: _selectedQty > 1
                ? () => setState(() {
                    _selectedQty -= 1;
                  })
                : null,
            icon: Icon(Icons.remove, color: primary),
          ),
          Text(
            '$_selectedQty',
            style: TextStyle(
              color: primary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            splashRadius: 20,
            onPressed: () => setState(() {
              _selectedQty += 1;
            }),
            icon: Icon(Icons.add, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar({
    required BuildContext context,
    required double? computedPrice,
    required bool canConfirm,
    required Map? matchedCombination,
    required double variantPrice,
    required double addonsTotal,
  }) {
    final total = (computedPrice ?? 0) * _selectedQty;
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
                      final selection = _payload(
                        computedPrice: computedPrice,
                        variantPrice: variantPrice,
                        addonsTotal: addonsTotal,
                        matchedCombination: matchedCombination,
                        quantity: _selectedQty,
                      );
                      // Close this sheet BEFORE running the callback. For items that have both
                      // options and batches the callback opens the batch-selection sheet; popping
                      // afterwards would close that new sheet (before it builds, so getSaleBatches
                      // is never called) instead of this one.
                      Navigator.of(context).pop();
                      await widget.onIncrementSelection(selection);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    resolveColor('primary') ?? Theme.of(context).primaryColor,
                foregroundColor: resolveColor('onPrimary') ?? Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                canConfirm
                    ? 'Add Item | ₹${_formatPrice(total)}'
                    : 'Add Item | Select options',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _shimmerLine({
    required double height,
    double width = double.infinity,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(8)),
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: resolveColor('white') ?? Colors.white,
        borderRadius: borderRadius,
      ),
    );
  }

  Widget _buildLoadingBody() {
    return Shimmer.fromColors(
      baseColor: resolveColor('neutral90') ?? Colors.grey.shade300,
      highlightColor: resolveColor('neutral98') ?? Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerLine(height: 24, width: 180),
          const SizedBox(height: 16),
          _shimmerLine(height: 18, width: 140),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              5,
              (index) => _shimmerLine(
                height: 34,
                width: 80 + (index % 3) * 28,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _shimmerLine(height: 18, width: 120),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              4,
              (index) => _shimmerLine(
                height: 34,
                width: 90 + (index % 2) * 40,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _shimmerLine(height: 18, width: 90),
          const SizedBox(height: 12),
          _shimmerLine(height: 46, borderRadius: BorderRadius.circular(10)),
        ],
      ),
    );
  }

  Widget _buildErrorBody() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            color: resolveColor('error') ?? Colors.redAccent,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(_loadError ?? 'Unable to load options right now.'),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadOptions, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget? buildWidget(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: _buildLoadingBody(),
      );
    }
    if (_loadError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(height: 260, child: _buildErrorBody()),
      );
    }
    double? computedPrice = _computedPrice();
    bool canConfirm = computedPrice != null;
    final currentLineKey = _resolvedCartLineKey();
    _maybeSyncQtyFromSelection(
      canConfirm: canConfirm,
      currentLineKey: currentLineKey,
    );
    Map? matchedCombination = _matchedCombination();
    double variantPrice = _variantPrice() ?? 0;
    double addonsTotal = _addonTotal();
    return Container(
      color: resolveColor('white'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: resolveColor('white'),
              border: Border(
                bottom: BorderSide(
                  color: resolveColor('neutralVariant90') ??
                      const Color(0xFFEAECEF),
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: _buildHeader(
              priceText: canConfirm
                  ? '₹${_formatPrice(computedPrice)}'
                  : 'Select required options',
              canConfirm: canConfirm,
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: Container(
              color: resolveColor('surfaceContainerLowest'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._activeGroups().map(_groupWidget),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: resolveColor('white'),
              border: Border(
                top: BorderSide(
                  color: resolveColor('neutralVariant90') ??
                      const Color(0xFFEAECEF),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: _buildBottomBar(
              context: context,
              computedPrice: computedPrice,
              canConfirm: canConfirm,
              matchedCombination: matchedCombination,
              variantPrice: variantPrice,
              addonsTotal: addonsTotal,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/helpers/AlignmentHelper.dart';
import 'package:misrut_core/src/core/helpers/DoubleHelper.dart';
import 'package:misrut_core/src/core/helpers/EdgeInsetsHelper.dart';
import 'package:misrut_core/src/core/models/ParamDeprecated.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidgetOld.dart';
import 'package:misrut_core/src/core/uiComponents/ResponsiveBuilder/ResponsiveBuilder.dart';
import 'package:misrut_core/src/theme/theme.dart';

class MiTable extends MiStatefulWidgetOld {
  final ParamDeprecated<List, List>? data;
  final ParamDeprecated<List, List>? columns;
  final ParamDeprecated<bool, bool>? canSelectRow;
  final ParamDeprecated<bool, bool>? allowMultipleSelectRow;
  final ParamDeprecated? onSelectRow;
  final ParamDeprecated<dynamic, dynamic>? selectedRowKey;

  const MiTable({
    super.key,
    required super.cubit,
    required super.widgetArgs,
    required super.padding,
    required super.margin,
    required super.alignment,
    required super.color,
    required super.width,
    required super.height,
    required this.data,
    required this.columns,
    this.canSelectRow,
    this.allowMultipleSelectRow,
    this.onSelectRow,
    this.selectedRowKey,
  });

  MiTable.internal({
    super.key,
    super.cubit,
    super.widgetArgs,
    String? color,
    num? width,
    num? height,
    List? padding,
    List? margin,
    String? alignment,
    List? data,
    List? columns,
    bool? canSelectRow,
    bool? allowMultipleSelectRow,
    dynamic onSelectRow,
    String? selectedRowKey,
  })  : data = ParamDeprecated(data),
        columns = ParamDeprecated(columns),
        canSelectRow = ParamDeprecated(canSelectRow),
        allowMultipleSelectRow = ParamDeprecated(allowMultipleSelectRow),
        onSelectRow = ParamDeprecated(onSelectRow),
        selectedRowKey = ParamDeprecated(selectedRowKey),
        super(
          color: ParamDeprecated(color, cubit?.themeRepository.helper.get),
          width: ParamDeprecated(width, DoubleHelper.get),
          height: ParamDeprecated(height, DoubleHelper.get),
          padding: ParamDeprecated(padding, EdgeInsetsHelper.get),
          margin: ParamDeprecated(margin, EdgeInsetsHelper.get),
          alignment: ParamDeprecated(alignment, AlignmentHelper.get),
        );

  @override
  String get componentName => 'table';

  @override
  String get uniqueKey => "${resolveParam(columns)?.hashCode}";

  final StateVariable<List> selectedIndexList =
      const StateVariable('selectedIndexList', []);

  @override
  List<StateVariable> get getStateVariables => [selectedIndexList];

  @override
  Future<void> initState() async {
    return;
  }

  @override
  Widget buildStatefulWidget(BuildContext context) {
    List resolvedData = resolveParam(data) ?? [];
    List resolvedColumns = resolveParam(columns) ?? [];
    return ResponsiveBuilder(
      builder: (context, constraints, layout) {
        if (layout == LayoutType.compact) {
          return buildCompactView(
            data: resolvedData,
            columns: resolvedColumns,
          );
        }
        return Container(
          clipBehavior: Clip.antiAliasWithSaveLayer,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: CustomTheme.shadow100,
          ),
          child: Table(
            children: getTableChildren(
              data: resolvedData,
              columns: resolvedColumns,
            ),
            columnWidths: getColumnWidths(columns: resolvedColumns),
            border: TableBorder.all(
              borderRadius: BorderRadius.circular(10),
              color: Colors.transparent,
            ),
          ),
        );
      },
    );
  }

  Map<int, TableColumnWidth> getColumnWidths({
    required List columns,
  }) {
    Map<int, TableColumnWidth> widths = {};
    Map<int, TableColumnWidth> extraColumnWidths = getExtraColumnWidths();
    widths.addAll(extraColumnWidths);
    for (int i = 0; i < columns.length; i++) {
      switch (columns[i]['width']) {
        case 'flex' || null:
          widths[extraColumnWidths.length + i] =
              FlexColumnWidth(DoubleHelper.get(columns[i]['flex']) ?? 1);
          break;
        case 'intrinsic':
          widths[extraColumnWidths.length + i] = const IntrinsicColumnWidth();
          break;
        default:
          if (columns[i]['width'] is num) {
            widths[extraColumnWidths.length + i] =
                FixedColumnWidth(DoubleHelper.get(columns[i]['width'])!);
          }
      }
    }
    return widths;
  }

  List<TableRow> getTableChildren({
    required List data,
    required List columns,
  }) {
    List<TableRow> children = [];
    TableRow header = buildHeader(data: data, columns: columns);
    children.add(header);
    List<TableRow> rows = getTableRows(data: data, columns: columns);
    children.addAll(rows);
    return children;
  }

  TableRow buildHeader({
    required List data,
    required List columns,
  }) {
    List<Widget> headerChildren = [];
    List<Widget> extraColumns = getExtraColumns(
      data: data,
      columns: columns,
      rowIndex: -1,
    );
    headerChildren.addAll(extraColumns);
    for (int i = 0; i < columns.length; i++) {
      headerChildren.add(
        buildHeaderCell(columns: columns, columnIndex: i),
      );
    }
    return TableRow(
      children: headerChildren,
      decoration: BoxDecoration(
        color: resolveColor('secondaryContainer'),
      ),
    );
  }

  Widget buildHeaderCell({required List columns, required int columnIndex}) {
    return Padding(
      padding: getCellPadding(columnIndex: columnIndex, isHeader: true),
      child: Text(
        columns[columnIndex]['title'],
        style: TextStyle(
          color: resolveColor('t1'),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  EdgeInsets getCellPadding({
    required int columnIndex,
    bool isHeader = false,
  }) {
    double verticalPadding = isHeader ? 10 : 10;
    if (columnIndex == 0) {
      return EdgeInsets.fromLTRB(
        12,
        verticalPadding,
        4,
        verticalPadding,
      );
    }
    return EdgeInsets.symmetric(
      horizontal: 4,
      vertical: verticalPadding,
    );
  }

  List<TableRow> getTableRows({
    required List data,
    required List columns,
  }) {
    List<TableRow> rows = [];
    for (int i = 0; i < data.length; i++) {
      rows.add(buildRow(
        data: data,
        columns: columns,
        rowIndex: i,
      ));
    }
    return rows;
  }

  TableRow buildRow({
    required List data,
    required List columns,
    required int rowIndex,
  }) {
    List<Widget> rowChildren = [];
    List<Widget> extraColumns = getExtraColumns(
      data: data,
      columns: columns,
      rowIndex: rowIndex,
    );
    rowChildren.addAll(extraColumns);
    for (int i = 0; i < columns.length; i++) {
      rowChildren.add(buildRowCell(
        data: data,
        columns: columns,
        rowIndex: rowIndex,
        columnIndex: i,
      ));
    }
    return TableRow(
      children: rowChildren,
      decoration: BoxDecoration(
        color: getRowColor(rowIndex: rowIndex),
      ),
    );
  }

  Widget buildRowCell({
    required List data,
    required List columns,
    required int rowIndex,
    required int columnIndex,
  }) {
    String text =
        (data[rowIndex][columns[columnIndex]['key']])?.toString() ?? '';
    FutureOr? Function({
      required List data,
      required List columns,
      required int rowIndex,
      required int columnIndex,
    })? onTap = getOnTapCell(
      data: data,
      columns: columns,
      rowIndex: rowIndex,
      columnIndex: columnIndex,
    );
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () => onTap(
                  data: data,
                  columns: columns,
                  rowIndex: rowIndex,
                  columnIndex: columnIndex,
                ),
        child: Container(
          padding: getCellPadding(columnIndex: columnIndex),
          child: Text(
            text,
            style: TextStyle(
              color: resolveColor('t1'),
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> getExtraColumns({
    required List data,
    required List columns,
    required int rowIndex,
  }) {
    List<Widget> extraColumns = [];
    if (resolveParam(canSelectRow) == true) {
      if (rowIndex == -1) {
        extraColumns.add(const SizedBox.shrink());
      } else {
        Widget checkbox = TableCell(
          verticalAlignment: TableCellVerticalAlignment.middle,
          child: getCheckbox(
            data: data,
            columns: columns,
            rowIndex: rowIndex,
          ),
        );
        extraColumns.add(checkbox);
      }
    }
    return extraColumns;
  }

  Widget getCheckbox({
    required List data,
    required List columns,
    required int rowIndex,
  }) {
    return SizedBox(
      height: 28,
      width: 28,
      child: FittedBox(
        child: Checkbox(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          side: const BorderSide(
            width: 0.7,
          ),
          activeColor: resolveColor('accent'),
          value: isSelectedRow(rowIndex: rowIndex),
          onChanged: (newValue) {
            selectRow(
              data: data,
              columns: columns,
              rowIndex: rowIndex,
            );
          },
        ),
      ),
    );
  }

  Map<int, TableColumnWidth> getExtraColumnWidths() {
    Map<int, TableColumnWidth> extraColumnWidths = {};
    if (resolveParam(canSelectRow) == true) {
      extraColumnWidths.addAll({
        0: const FixedColumnWidth(40),
      });
    }
    return extraColumnWidths;
  }

  Color? getRowColor({required int rowIndex, bool alternate = true}) {
    if (isSelectedRow(rowIndex: rowIndex)) {
      return resolveColor('primaryContainer');
    }
    if (alternate) {
      if (rowIndex % 2 != 0) {
        return resolveColor('neutral98');
      }
    }
    return resolveColor('neutral100');
  }

  FutureOr? Function({
    required List data,
    required List columns,
    required int rowIndex,
    required int columnIndex,
  })? getOnTapCell({
    required List data,
    required List columns,
    required int rowIndex,
    required int columnIndex,
  }) {
    if (resolveParam(canSelectRow) == true) {
      return ({
        required List data,
        required List columns,
        required int rowIndex,
        required int columnIndex,
      }) {
        return selectRow(
          data: data,
          columns: columns,
          rowIndex: rowIndex,
        );
      };
    }
    return null;
  }

  bool isSelectedRow({required int rowIndex}) {
    List selectedIndexList = get(this.selectedIndexList);
    if (selectedIndexList.contains(rowIndex)) {
      return true;
    }
    return false;
  }

  void selectRow({
    required List data,
    required List columns,
    required int rowIndex,
  }) {
    List updatedSelectedIndexList = get(selectedIndexList);
    dynamic selectedRow = resolveParam(selectedRowKey);
    if (isSelectedRow(rowIndex: rowIndex)) {
      if (resolveParam(allowMultipleSelectRow) ?? true) {
        updatedSelectedIndexList.remove(rowIndex);
        if (selectedRow is List) {
          selectedRow.remove(data[rowIndex]);
        } else {
          selectedRow = null;
        }
      } else {
        updatedSelectedIndexList = [];
        selectedRow = null;
      }
    } else {
      if (resolveParam(allowMultipleSelectRow) ?? true) {
        updatedSelectedIndexList.add(rowIndex);
        if (selectedRow is List) {
          selectedRow.add(data[rowIndex]);
        } else {
          selectedRow = [data[rowIndex]];
        }
      } else {
        updatedSelectedIndexList = [rowIndex];
        selectedRow = data[rowIndex];
      }
    }
    update(selectedIndexList, updatedSelectedIndexList);
    cubit?.invokeAction(
      action: [
        if (selectedRowKey?.value != null)
          {
            "actionType": "updateData",
            "key": selectedRowKey?.value,
            "value": selectedRow
          },
        resolveParam(onSelectRow),
      ],
      widgetArgs: widgetArgs,
    );
  }

  Widget buildCompactView({
    required List data,
    required List columns,
  }) {
    return ListView.builder(
      itemCount: data.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, rowIndex) {
        return buildRowCompact(
          columns: columns,
          data: data,
          rowIndex: rowIndex,
        );
      },
    );
  }

  Widget buildRowCompact({
    required List columns,
    required List data,
    required int rowIndex,
  }) {
    bool resolvedCanSelectRow = resolveParam(canSelectRow) ?? false;
    return GestureDetector(
      onTap: () {
        if (resolvedCanSelectRow) {
          selectRow(
            data: data,
            columns: columns,
            rowIndex: rowIndex,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: getRowColor(rowIndex: rowIndex, alternate: false),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:
                  resolveColor('cardShadow') ?? Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int columnIndex = 0;
                    columnIndex < columns.length;
                    columnIndex++)
                  buildCellCompact(
                    data: data,
                    columns: columns,
                    rowIndex: rowIndex,
                    columnIndex: columnIndex,
                  ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (resolvedCanSelectRow)
                  getCheckbox(
                    data: data,
                    columns: columns,
                    rowIndex: rowIndex,
                  )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCellCompact({
    required List data,
    required List columns,
    required int rowIndex,
    required int columnIndex,
  }) {
    String dataText =
        (data[rowIndex][columns[columnIndex]['key']])?.toString() ?? '';
    String columnName = columns[columnIndex]['title'];
    return Row(
      children: [
        Text(
          "$columnName: ",
          style: TextStyle(
            color: resolveColor('t1'),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          dataText,
          style: TextStyle(
            color: resolveColor('t1'),
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

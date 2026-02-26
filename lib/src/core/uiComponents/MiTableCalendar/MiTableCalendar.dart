import 'package:flutter/material.dart';
import 'package:misrut_core/src/core/models/ComponentConfig.dart';
import 'package:misrut_core/src/core/models/Param.dart';
import 'package:misrut_core/src/core/uiComponents/MiStatefulWidget.dart';
import 'package:table_calendar/table_calendar.dart';

class MiTableCalendar extends MiStatefulWidget {
  /// Config key for first selectable day (ISO date string or \${key}).
  final Param<DateTime, dynamic> firstDay = const Param('firstDay');
  /// Config key for last selectable day (ISO date string or \${key}).
  final Param<DateTime, dynamic> lastDay = const Param('lastDay');
  /// Optional state key to read/write selected date (e.g. \${selectedDate}).
  final Param<String, String> selectedDayKey = const Param('selectedDayKey');
  /// Optional initial focused day (ISO string or \${key}). Defaults to today.
  final Param<DateTime, dynamic> initialFocusedDay =
      const Param('initialFocusedDay');
  /// Action(s) invoked when a day is selected.
  final Param<dynamic, dynamic> onDaySelectedAction =
      const Param('onDaySelectedAction');
  /// Whether header (month title + arrows) is visible.
  final Param<bool, bool> headerVisible = const Param('headerVisible');
  /// Calendar format: 'month' | 'twoWeeks' | 'week'.
  final Param<String, String> calendarFormatKey =
      const Param('calendarFormat');
  /// Optional cubit key for visible range start (e.g. \${calendarRangeStart}). Written as YYYY-MM-DD.
  final Param<String, String> rangeStartKey = const Param('rangeStartKey');
  /// Optional cubit key for visible range end (e.g. \${calendarRangeEnd}). Written as YYYY-MM-DD.
  final Param<String, String> rangeEndKey = const Param('rangeEndKey');
  /// Optional action(s) invoked when visible range changes (e.g. apiCall using \${calendarRangeStart}/\${calendarRangeEnd}).
  final Param<dynamic, dynamic> onRangeChangedAction =
      const Param('onRangeChangedAction');
  /// First day of week: 'sunday' | 'monday' (default sunday). Affects week/twoWeeks range and calendar layout.
  final Param<String, String> startingDayOfWeekKey =
      const Param('startingDayOfWeek');
  /// Optional cubit key for events (e.g. \${calendarEvents}). Value: list of { dateKey, countKey } or map of dateString->count. Dots shown per day from count.
  final Param<String, String> eventsKey = const Param('eventsKey');
  /// Field name for date in each item (default "date").
  final Param<String, String> dateKey = const Param('dateKey');
  /// Field name for count in each item (default "count").
  final Param<String, String> countKey = const Param('countKey');
  /// Color for event marker dots (theme color name or hex). Resolved via resolveColor.
  final Param<Color, String> dotColor = const Param('dotColor');

  const MiTableCalendar({
    super.key,
    required super.componentConfig,
  });

  const MiTableCalendar.builder(ComponentConfig componentConfig, {super.key})
      : super(componentConfig: componentConfig);

  static const String componentName = 'tableCalendar';
  @override
  String get getComponentName => componentName;

  @override
  MiWidgetState<MiTableCalendar> createState() => _MiTableCalendarState();
}

class _MiTableCalendarState extends MiWidgetState<MiTableCalendar> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  late CalendarFormat _calendarFormat;

  static DateTime _dateOnly(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return _dateOnly(v);
    if (v is String) {
      final d = DateTime.tryParse(v);
      return d != null ? _dateOnly(d) : null;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _focusedDay = _dateOnly(DateTime.now());
    final initialFocused =
        _parseDate(resolve(getRawValue(widget.initialFocusedDay)));
    if (initialFocused != null) _focusedDay = initialFocused;

    final key = getRawValue(widget.selectedDayKey);
    if (key != null) {
      final resolved = resolve(key);
      final d = _parseDate(resolved);
      if (d != null) _selectedDay = d;
    }
    _selectedDay ??= _focusedDay;

    final formatRaw = resolveParamToString(widget.calendarFormatKey);
    _calendarFormat = _formatFromString(formatRaw);
    final rangeActionFuture = _updateVisibleRange();
    if (rangeActionFuture != null) {
      rangeActionFuture.then((_) {
        if (mounted) _syncSelectedDayToStateAndInvokeAction(_selectedDay!, _focusedDay);
      });
    } else {
      _syncSelectedDayToStateAndInvokeAction(_selectedDay!, _focusedDay);
    }
  }

  /// Writes selected day to cubit state (selectedDayKey) and invokes onDaySelectedAction.
  void _syncSelectedDayToStateAndInvokeAction(
      DateTime selectedDay, DateTime focusedDay) {
    final selectedDayKeyRaw = getRawValue(widget.selectedDayKey);
    if (selectedDayKeyRaw != null &&
        selectedDayKeyRaw.toString().isNotEmpty) {
      final key = selectedDayKeyRaw.toString().startsWith('\$')
          ? selectedDayKeyRaw.toString()
          : '\${$selectedDayKeyRaw}';
      cubit?.updateData(
        key: key,
        value: selectedDay.toIso8601String(),
        widgetArgs: widget.componentConfig.widgetArgs,
      );
    }
    final action = getRawValue(widget.onDaySelectedAction);
    if (action != null) {
      cubit?.invokeAction(
        action: action,
        widgetArgs: widget.componentConfig.widgetArgs,
      );
    }
  }

  DateTime _resolveFirstDay() {
    final raw = getRawValue(widget.firstDay);
    final resolved = resolve(raw);
    final d = _parseDate(resolved);
    return d ?? DateTime.utc(1980, 1, 1);
  }

  DateTime _resolveLastDay() {
    final raw = getRawValue(widget.lastDay);
    final resolved = resolve(raw);
    final d = _parseDate(resolved);
    return d ?? DateTime.utc(2050, 12, 31);
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    _syncSelectedDayToStateAndInvokeAction(selectedDay, focusedDay);
  }

  CalendarFormat _formatFromString(String? s) {
    switch (s?.toLowerCase()) {
      case 'week':
        return CalendarFormat.week;
      case 'twoweeks':
        return CalendarFormat.twoWeeks;
      case 'month':
        return CalendarFormat.month;
      default:
        return CalendarFormat.month;
    }
  }

  /// Returns StartingDayOfWeek from config (default Sunday).
  StartingDayOfWeek _resolveStartingDayOfWeek() {
    final s = resolveParamToString(widget.startingDayOfWeekKey);
    if (s == null) return StartingDayOfWeek.sunday;
    switch (s.toLowerCase()) {
      case 'monday':
        return StartingDayOfWeek.monday;
      case 'tuesday':
        return StartingDayOfWeek.tuesday;
      case 'wednesday':
        return StartingDayOfWeek.wednesday;
      case 'thursday':
        return StartingDayOfWeek.thursday;
      case 'friday':
        return StartingDayOfWeek.friday;
      case 'saturday':
        return StartingDayOfWeek.saturday;
      case 'sunday':
      default:
        return StartingDayOfWeek.sunday;
    }
  }

  /// Date-only ISO string YYYY-MM-DD for API use.
  static String _toDateOnlyIso(DateTime d) {
    final y = d.year;
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// Computes visible range (start, end) from _focusedDay and _calendarFormat.
  (DateTime start, DateTime end) _getVisibleRange() {
    final d = _focusedDay;
    switch (_calendarFormat) {
      case CalendarFormat.month:
        final start = DateTime(d.year, d.month, 1);
        final end = DateTime(d.year, d.month + 1, 0); // last day of month
        return (start, end);
      case CalendarFormat.week:
      case CalendarFormat.twoWeeks:
        final startOfWeek = _getStartOfWeek(d);
        final days = _calendarFormat == CalendarFormat.week ? 6 : 13;
        final end = startOfWeek.add(Duration(days: days));
        return (startOfWeek, end);
    }
  }

  /// First day of the week containing [day], using config startingDayOfWeek.
  DateTime _getStartOfWeek(DateTime day) {
    final startOfWeek = _resolveStartingDayOfWeek();
    // DateTime.weekday: 1=Mon..7=Sun
    int daysFromStart;
    switch (startOfWeek) {
      case StartingDayOfWeek.monday:
        daysFromStart = day.weekday - 1; // Mon=0, Sun=6
        break;
      case StartingDayOfWeek.tuesday:
        daysFromStart = (day.weekday - 2 + 7) % 7;
        break;
      case StartingDayOfWeek.wednesday:
        daysFromStart = (day.weekday - 3 + 7) % 7;
        break;
      case StartingDayOfWeek.thursday:
        daysFromStart = (day.weekday - 4 + 7) % 7;
        break;
      case StartingDayOfWeek.friday:
        daysFromStart = (day.weekday - 5 + 7) % 7;
        break;
      case StartingDayOfWeek.saturday:
        daysFromStart = (day.weekday - 6 + 7) % 7;
        break;
      case StartingDayOfWeek.sunday:
        daysFromStart = day.weekday % 7; // Sun=0, Mon=1, .. Sat=6
        break;
    }
    return _dateOnly(day.subtract(Duration(days: daysFromStart)));
  }

  /// Builds `Map<DateTime, List>` for eventLoader from eventsKey. Supports:
  /// - List from resolved path (e.g. \${getEventsResponse.data.calendarEvents}) of { dateKey, countKey }.
  /// - Map with string keys YYYY-MM-DD and number values (count).
  Map<DateTime, List<dynamic>> _buildEventsMap() {
    final eventsKeyRaw = getRawValue(widget.eventsKey);
    if (eventsKeyRaw == null || eventsKeyRaw.toString().isEmpty) {
      return {};
    }
    final keyStr = eventsKeyRaw.toString();
    final resolved = resolve(keyStr.startsWith('\$') ? keyStr : '\${$keyStr}');
    if (resolved == null) return {};

    final dateKeyName = resolveParamToString(widget.dateKey) ?? 'date';
    final countKeyName = resolveParamToString(widget.countKey) ?? 'count';

    if (resolved is Map) {
      // Map of dateString -> count
      final map = <DateTime, List<dynamic>>{};
      for (final entry in resolved.entries) {
        final date = _parseDate(entry.key);
        if (date == null) continue;
        final count = entry.value is num ? (entry.value as num).toInt() : 0;
        if (count > 0) {
          map[date] = List.filled(count, null);
        }
      }
      return map;
    }

    if (resolved is! List) return {};

    final map = <DateTime, List<dynamic>>{};
    for (final item in resolved) {
      if (item is! Map) continue;
      final dateVal = item[dateKeyName];
      final date = _parseDate(dateVal);
      if (date == null) continue;
      final countVal = item[countKeyName];
      final count = countVal is num
          ? countVal.toInt()
          : int.tryParse(countVal?.toString() ?? '') ?? 0;
      if (count > 0) {
        map[date] = List.filled(count, null);
      }
    }
    return map;
  }

  /// Updates range keys in state and optionally invokes [onRangeChangedAction].
  /// Returns the Future of the range action if any, so callers can await it before running dependent actions (e.g. [onDaySelectedAction]).
  Future<void>? _updateVisibleRange() {
    final (start, end) = _getVisibleRange();
    final startStr = _toDateOnlyIso(start);
    final endStr = _toDateOnlyIso(end);
    final args = widget.componentConfig.widgetArgs;

    final rangeStartKey = getRawValue(widget.rangeStartKey);
    if (rangeStartKey != null && rangeStartKey.toString().isNotEmpty) {
      final key = rangeStartKey.toString().startsWith('\$')
          ? rangeStartKey.toString()
          : '\${$rangeStartKey}';
      cubit?.updateData(key: key, value: startStr, widgetArgs: args);
    }

    final rangeEndKey = getRawValue(widget.rangeEndKey);
    if (rangeEndKey != null && rangeEndKey.toString().isNotEmpty) {
      final key = rangeEndKey.toString().startsWith('\$')
          ? rangeEndKey.toString()
          : '\${$rangeEndKey}';
      cubit?.updateData(key: key, value: endStr, widgetArgs: args);
    }

    final action = getRawValue(widget.onRangeChangedAction);
    if (action != null && cubit != null) {
      final result = cubit!.invokeAction(
        action: action,
        widgetArgs: args,
      );
      return result is Future ? result as Future<void> : Future.value();
    }
    return null;
  }

  @override
  Widget buildWidget(BuildContext context) {
    final firstDay = _resolveFirstDay();
    final lastDay = _resolveLastDay();
    final headerVisible = resolveParam(widget.headerVisible) ?? true;
    final eventsKeyRaw = getRawValue(widget.eventsKey);
    final eventsMap = eventsKeyRaw != null && eventsKeyRaw.toString().isNotEmpty
        ? _buildEventsMap()
        : null;

    return TableCalendar(
      firstDay: firstDay,
      lastDay: lastDay,
      focusedDay: _focusedDay,
      currentDay: _dateOnly(DateTime.now()),
      headerVisible: headerVisible,
      calendarFormat: _calendarFormat,
      onFormatChanged: (format) {
        setState(() => _calendarFormat = format);
        _updateVisibleRange();
      },
      startingDayOfWeek: _resolveStartingDayOfWeek(),
      selectedDayPredicate: (day) =>
          _selectedDay != null && isSameDay(_selectedDay, day),
      onDaySelected: _onDaySelected,
      onPageChanged: (focusedDay) {
        setState(() => _focusedDay = focusedDay);
        _updateVisibleRange();
      },
      eventLoader: eventsMap != null
          ? (day) => eventsMap[_dateOnly(day)] ?? []
          : null,
      calendarStyle: eventsMap != null
          ? CalendarStyle(
              markersMaxCount: 3,
              markerSize: 6.0,
              markerDecoration: BoxDecoration(
                color: resolveParam(widget.dotColor) ??
                    const Color(0xFF263238),
                shape: BoxShape.circle,
              ),
            )
          : const CalendarStyle(),
    );
  }
}

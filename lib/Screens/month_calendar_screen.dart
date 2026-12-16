import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/school_event.dart';
import '../theme/app_theme.dart';
import 'exam_detail_screen.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

bool _same(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class MonthCalendarScreen extends StatefulWidget {
  final Child child; // only this child's events are shown
  final VoidCallback onBack; // back arrow -> Home tab
  const MonthCalendarScreen({
    super.key,
    required this.child,
    required this.onBack,
  });
  @override
  State<MonthCalendarScreen> createState() => _MonthCalendarScreenState();
}

class _MonthCalendarScreenState extends State<MonthCalendarScreen> {
  late DateTime month = DateTime(mockToday.year, mockToday.month);
  late DateTime selected = mockToday;

  List<SchoolEvent> _eventsOn(DateTime d) =>
      eventsFor(widget.child).where((e) => _same(e.date, d)).toList();

  // Go to another month and select a day in it:
  // "today" if it is in that month, otherwise the 1st.
  void _changeMonth(int delta) => setState(() {
    month = DateTime(month.year, month.month + delta);
    selected =
        _same(
          DateTime(month.year, month.month),
          DateTime(mockToday.year, mockToday.month),
        )
        ? mockToday
        : DateTime(month.year, month.month, 1);
  });

  @override
  Widget build(BuildContext context) {
    final events = _eventsOn(selected);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                children: [
                  _header(),
                  const SizedBox(height: 8),
                  _weekdayRow(),
                  _grid(),
                  _legend(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '${_weekdays[selected.weekday - 1]}, ${selected.day} ${_months[selected.month - 1]}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (events.isEmpty)
                    const Text(
                      'No events on this day',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  for (final e in events) _eventCard(e),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Row(
    children: [
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
      Text(
        '${_months[month.month - 1]} ${month.year}',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      const Spacer(),
      IconButton(
        icon: const Icon(Icons.chevron_left),
        onPressed: () => _changeMonth(-1),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right),
        onPressed: () => _changeMonth(1),
      ),
    ],
  );

  Widget _weekdayRow() => Row(
    children: [
      for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
        Expanded(
          child: Center(
            child: Text(
              d,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
        ),
    ],
  );

  Widget _grid() {
    final blanks = DateTime(month.year, month.month, 1).weekday - 1; // Mon = 0
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      // 7 columns, and every row is exactly 52 tall, whatever the screen width
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 52,
      ),
      children: [
        for (var i = 0; i < blanks; i++) const SizedBox(),
        for (var d = 1; d <= days; d++)
          _dayCell(DateTime(month.year, month.month, d)),
      ],
    );
  }

  Widget _dayCell(DateTime date) {
    final isSelected = _same(date, selected);
    final isToday = _same(date, mockToday);
    final events = _eventsOn(date);
    return GestureDetector(
      onTap: () => setState(() => selected = date),
      child: Center(
        child: Container(
          width: 44,
          height: 48,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.green : null,
            border: isToday && !isSelected
                ? Border.all(color: AppColors.green)
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontWeight: isSelected || isToday
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.text,
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 6,
                child: events.isEmpty
                    ? null
                    : Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white
                              : events.first.type.color,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final t in EventType.values) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: t.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            t.label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(width: 14),
        ],
      ],
    ),
  );

  Widget _eventCard(SchoolEvent e) => GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExamDetailScreen(event: e, child: widget.child),
      ),
    ),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: e.type.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${e.time} · ${e.place}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: e.type.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              e.type.label,
              style: TextStyle(
                fontSize: 11,
                color: e.type.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/child.dart';
import '../models/school_event.dart';
import '../theme/app_theme.dart';
import 'exam_detail_screen.dart';

// ---------------------------------------------------------------
// 1. Colors and names for each event type
//    (the event model itself is in models/school_event.dart)
// ---------------------------------------------------------------
// Colors and names for each type, in one place
Color typeColor(EventType t) {
  switch (t) {
    case EventType.exam:
      return const Color(0xFFE8590C);
    case EventType.event:
      return const Color(0xFF3B5BDB);
    case EventType.meeting:
      return const Color(0xFF7C3AED);
  }
}

Color typeDarkColor(EventType t) {
  switch (t) {
    case EventType.exam:
      return const Color(0xFF9A3412);
    case EventType.event:
      return const Color(0xFF1E3A8A);
    case EventType.meeting:
      return const Color(0xFF5B21B6);
  }
}

Color typeBgColor(EventType t) {
  switch (t) {
    case EventType.exam:
      return const Color(0xFFFDE8D8);
    case EventType.event:
      return const Color(0xFFE3EAFD);
    case EventType.meeting:
      return const Color(0xFFEDE4FD);
  }
}

String typeName(EventType t) {
  switch (t) {
    case EventType.exam:
      return 'Exam';
    case EventType.event:
      return 'Event';
    case EventType.meeting:
      return 'Meeting';
  }
}

// ---------------------------------------------------------------
// 2. THE SCREEN
// ---------------------------------------------------------------
class CalendarScreen extends StatefulWidget {
  // The children the parent added on the previous page
  final List<Child> children;
  final int childIndex; // which child is selected (kept by the app shell)
  final ValueChanged<int> onChildChanged; // tell the shell when it changes
  final VoidCallback onOpenMonth; // calendar icon -> Calendar tab

  const CalendarScreen({
    super.key,
    required this.children,
    required this.childIndex,
    required this.onChildChanged,
    required this.onOpenMonth,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // Today's real date, taken when the app opens
  final DateTime today = mockToday;

  late DateTime focusedMonth = DateTime(today.year, today.month, 1);
  late DateTime selectedDate = today;
  EventType? filter; // null = "All"

  Child get child => widget.children[widget.childIndex];

  // Opens a list at the bottom so the parent can switch child
  void chooseChild() {
    if (widget.children.length < 2) return; // nothing to choose from
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.green,
                  child: Text(
                    widget.children[i].name[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(widget.children[i].name),
                subtitle: Text(
                  'Grade ${widget.children[i].grade} · '
                  'Section ${widget.children[i].section}',
                ),
                trailing: i == widget.childIndex
                    ? const Icon(Icons.check, color: AppColors.green)
                    : null,
                onTap: () {
                  widget.onChildChanged(i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  // The Monday of the week that contains selectedDate
  DateTime get weekStart => DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day - (selectedDate.weekday - 1),
  );

  // The dots under the days are built from the events themselves
  Map<DateTime, Color> get dots {
    final map = <DateTime, Color>{};
    for (final e in eventsFor(child)) {
      map[e.date] = typeColor(e.type);
    }
    return map;
  }

  void changeMonth(int step) {
    setState(() {
      final m = DateTime(selectedDate.year, selectedDate.month + step, 1);
      focusedMonth = m;
      // today if we land in today's month, otherwise the 1st
      selectedDate = (m.year == today.year && m.month == today.month)
          ? today
          : m;
    });
  }

  // ---------- small building blocks ----------

  Widget buildDay(DateTime day) {
    final isSelected = day == selectedDate;
    final dotColor = dots[day];

    return GestureDetector(
      onTap: () => setState(() => selectedDate = day),
      child: Container(
        width: 46,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.green : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat('EEEEE').format(day),
              style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
            ),
            const SizedBox(height: 6),
            Text(
              '${day.day}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            dotColor == null
                ? const SizedBox(height: 6)
                : Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  // One filter chip: All / Exams / Events / Meetings
  Widget buildFilter(String label, EventType? type) {
    final selected = filter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => setState(() => filter = type),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? const Color(0xFF111827) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              if (type != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: typeColor(type),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The big green card at the top of the list
  Widget buildNextUp(SchoolEvent e) {
    final isToday = e.date == today;
    final when = isToday
        ? 'TODAY'
        : DateFormat('EEE d MMM').format(e.date).toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NEXT UP · $when',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            e.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${e.time} · ${e.place}',
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget buildEventCard(SchoolEvent e) {
    return GestureDetector(
      // tap a card -> the detail page
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ExamDetailScreen(event: e, child: child),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // The coloured date box on the left
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: typeBgColor(e.type),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('EEE').format(e.date).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: typeDarkColor(e.type),
                    ),
                  ),
                  Text(
                    '${e.date.day}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: typeDarkColor(e.type),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    typeName(e.type),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: typeDarkColor(e.type),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    e.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${e.time} · ${e.place}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }

  // ---------- the page ----------

  @override
  Widget build(BuildContext context) {
    // Which events to show: apply the filter, sort by date
    final shown =
        eventsFor(child)
            .where((e) => filter == null || e.type == filter)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    // The first event from today onwards goes in the green card
    final nextUp = shown.where((e) => !e.date.isBefore(today)).firstOrNull;

    // Split the rest into "this week" and "next week"
    // "This week" / "Next week" are counted from TODAY, not from the selected day
    final thisStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final nextStart = DateTime(
      thisStart.year,
      thisStart.month,
      thisStart.day + 7,
    );
    final endStart = DateTime(
      thisStart.year,
      thisStart.month,
      thisStart.day + 14,
    );

    final thisWeek = shown
        .where(
          (e) =>
              e != nextUp &&
              !e.date.isBefore(thisStart) &&
              e.date.isBefore(nextStart),
        )
        .toList();
    final nextWeek = shown
        .where(
          (e) =>
              e != nextUp &&
              !e.date.isBefore(nextStart) &&
              e.date.isBefore(endStart),
        )
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ===== The fixed top part =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),

                  // Top bar
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: chooseChild,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.green,
                                  child: Text(
                                    child.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    child.name.split(' ').first,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Grade ${child.grade}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                if (widget.children.length > 1) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.calendar_month_outlined),
                        // the month view of this child's calendar
                        onPressed: widget.onOpenMonth,
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_none),
                            onPressed: () {},
                          ),
                          Positioned(
                            right: 11,
                            top: 11,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Month row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(selectedDate),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            onPressed: () => changeMonth(-1),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            onPressed: () => changeMonth(1),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Week strip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 7; i++)
                        buildDay(
                          DateTime(
                            weekStart.year,
                            weekStart.month,
                            weekStart.day + i,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Filter chips (scroll sideways if the screen is narrow)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        buildFilter('All', null),
                        buildFilter('Exams', EventType.exam),
                        buildFilter('Events', EventType.event),
                        buildFilter('Meetings', EventType.meeting),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.border),

            // ===== The scrolling list =====
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  if (nextUp == null && thisWeek.isEmpty && nextWeek.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'Nothing scheduled for this week.',
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    ),
                  if (nextUp != null) buildNextUp(nextUp),
                  if (thisWeek.isNotEmpty) ...[
                    buildSectionLabel('THIS WEEK'),
                    for (final e in thisWeek) buildEventCard(e),
                  ],
                  if (nextWeek.isNotEmpty) ...[
                    buildSectionLabel('NEXT WEEK'),
                    for (final e in nextWeek) buildEventCard(e),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

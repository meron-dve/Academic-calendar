import 'package:flutter/material.dart';

import '../models/child.dart';
import '../models/school_event.dart';
import '../theme/app_theme.dart';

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

class ExamDetailScreen extends StatefulWidget {
  final SchoolEvent event;
  final Child child; // whose calendar we came from
  const ExamDetailScreen({super.key, required this.event, required this.child});
  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  bool remind = true;
  String when = '1 day before';

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final d = e.date;
    final daysAway = d.difference(mockToday).inDays;
    final firstName = widget.child.name.split(' ').first;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(e),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _infoCard([
                            _row(
                              Icons.calendar_today_outlined,
                              '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}',
                              daysAway > 0
                                  ? 'In $daysAway days'
                                  : (daysAway == 0 ? 'Today' : 'Past'),
                            ),
                            _row(
                              Icons.access_time,
                              e.time.replaceAll('–', ' – '),
                              e.duration,
                            ),
                            _row(
                              Icons.location_on_outlined,
                              e.place,
                              e.placeDetail,
                            ),
                          ]),
                          if (e.notes.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _notes(e.notes),
                          ],
                          const SizedBox(height: 12),
                          _remindCard(),
                          const SizedBox(height: 12),
                          Text(
                            'Posted by the school. Questions? Message $firstName\'s class teacher.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ), //
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to phone calendar')),
                    );
                  },
                  icon: const Icon(Icons.event_available),
                  label: const Text(
                    'Add to phone calendar',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(SchoolEvent e) => Container(
    width: double.infinity,
    color: e.type.bgColor,
    padding: const EdgeInsets.fromLTRB(8, 4, 16, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            const Spacer(),
            IconButton(icon: const Icon(Icons.ios_share), onPressed: () {}),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: e.type.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      e.type.label,
                      style: TextStyle(fontSize: 12, color: e.type.darkColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                e.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'For ${widget.child.name.split(' ').first} · Grade ${widget.child.grade}',
                style: TextStyle(
                  color: e.type.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _infoCard(List<Widget> rows) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          rows[i],
        ],
      ],
    ),
  );

  Widget _row(IconData icon, String title, String sub) => Padding(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.muted),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(
              sub,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _notes(String notes) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NOTES FROM SCHOOL',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 0.8,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(notes),
      ],
    ),
  );

  Widget _remindCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remind me',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Push notification on this phone',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: remind,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.green,
              onChanged: (v) => setState(() => remind = v),
            ),
          ],
        ),
        if (remind) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in ['1 day before', 'Morning of', '1 hour before'])
                _chip(o),
            ],
          ),
        ],
      ],
    ),
  );

  Widget _chip(String label) {
    final on = when == label;
    return GestureDetector(
      onTap: () => setState(() => when = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? AppColors.text : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? AppColors.text : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: on ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }
}

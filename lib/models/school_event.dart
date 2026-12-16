import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'child.dart';

enum EventType { exam, event, meeting }

extension EventTypeX on EventType {
  Color get color => switch (this) {
    EventType.exam => AppColors.exam,
    EventType.event => AppColors.event,
    EventType.meeting => AppColors.meeting,
  };
  Color get bgColor => switch (this) {
    EventType.exam => const Color(0xFFFDE8D8),
    EventType.event => const Color(0xFFE3EAFD),
    EventType.meeting => const Color(0xFFEDE4FD),
  };
  Color get darkColor => switch (this) {
    EventType.exam => const Color(0xFF9A3412),
    EventType.event => const Color(0xFF1E3A8A),
    EventType.meeting => const Color(0xFF5B21B6),
  };
  String get label => switch (this) {
    EventType.exam => 'Exam',
    EventType.event => 'Event',
    EventType.meeting => 'Meeting',
  };
}

class SchoolEvent {
  final String title;
  final EventType type;
  final DateTime date;
  final String time;
  final String place;
  final int? grade; // null = the whole school, or 1-12
  final String placeDetail;
  final String duration;
  final String notes;

  const SchoolEvent({
    required this.title,
    required this.type,
    required this.date,
    required this.time,
    required this.place,
    this.grade,
    this.placeDetail = 'Main building',
    this.duration = '2 hours',
    this.notes = '',
  });
}

// The design pretends "today" is 4 Nov 2026. Replace with DateTime.now() later.
// Today's date (no time), taken when the app opens
final mockToday = DateTime(
  DateTime.now().year,
  DateTime.now().month,
  DateTime.now().day,
);

// Only the events that apply to this child: school-wide ones, plus their grade's.
List<SchoolEvent> eventsFor(Child child) {
  final grade = int.tryParse(child.grade);
  return sampleEvents
      .where((e) => e.grade == null || e.grade == grade)
      .toList();
}

// Fake data for now. Later the backend will provide this.
final sampleEvents = <SchoolEvent>[
  SchoolEvent(
    title: 'Parent-teacher conferences',
    type: EventType.meeting,
    date: DateTime(2026, 11, 4),
    time: '14:00–17:00',
    place: 'Main hall',
  ),
  SchoolEvent(
    title: 'Science fair',
    type: EventType.event,
    date: DateTime(2026, 11, 6),
    time: '09:00–13:00',
    place: 'Gymnasium',
  ),
  SchoolEvent(
    title: 'Mathematics midterm',
    type: EventType.exam,
    date: DateTime(2026, 11, 10),
    time: '08:30–10:30',
    place: 'Rooms 8A–8C',
    grade: 8,
    notes: 'Chapters 1-5. Bring a calculator.',
  ),
  SchoolEvent(
    title: 'English midterm',
    type: EventType.exam,
    date: DateTime(2026, 11, 11),
    time: '08:30–10:30',
    place: 'Rooms 8A–8C',
    grade: 8,
    notes: 'Reading comprehension and essay.',
  ),
  SchoolEvent(
    title: 'Science midterm',
    type: EventType.exam,
    date: DateTime(2026, 11, 12),
    time: '08:30–10:30',
    place: 'Rooms 8A–8C',
    grade: 8,
    notes: 'Chapters 3-6.',
  ),
  SchoolEvent(
    title: 'Sports day',
    type: EventType.event,
    date: DateTime(2026, 11, 13),
    time: '09:00–15:00',
    place: 'Field',
  ),
  SchoolEvent(
    title: 'PTA meeting',
    type: EventType.meeting,
    date: DateTime(2026, 11, 20),
    time: '17:30–19:00',
    place: 'Main hall',
  ),
  SchoolEvent(
    title: 'Art exhibition',
    type: EventType.event,
    date: DateTime(2026, 11, 23),
    time: '10:00–12:00',
    place: 'Library',
  ),
  SchoolEvent(
    title: 'End-of-term exam',
    type: EventType.exam,
    date: DateTime(2026, 11, 30),
    time: '08:30–11:00',
    place: 'Main building',
    notes: 'Bring a pen.',
  ),
];

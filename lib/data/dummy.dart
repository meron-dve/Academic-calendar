import '../models/event.dart';

final List<Event> dummyEvents = [
  Event(
    id: 1,
    title: 'Mid-term Math Exam',
    description: 'Chapters 1-5. Bring a calculator and a ruler.',
    category: EventCategory.exam,
    start: DateTime(2026, 11, 10, 9, 0),
    end: DateTime(2026, 11, 10, 11, 0),
  ),
  Event(
    id: 2,
    title: 'Parent-Teacher Meeting',
    description: 'Discuss term progress with class teachers.',
    category: EventCategory.meeting,
    start: DateTime(2026, 11, 14, 14, 0),
    end: DateTime(2026, 11, 14, 17, 0),
  ),
  Event(
    id: 3,
    title: 'Winter Break',
    description: 'School closed. Classes resume in January.',
    category: EventCategory.holiday,
    start: DateTime(2026, 12, 20),
    end: DateTime(2027, 1, 3),
  ),
];

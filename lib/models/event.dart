enum EventCategory { holiday, exam, meeting, other }

class Event {
  final int id;
  final String title;
  final String description;
  final EventCategory category;
  final DateTime start;
  final DateTime end;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.start,
    required this.end,
  });
}

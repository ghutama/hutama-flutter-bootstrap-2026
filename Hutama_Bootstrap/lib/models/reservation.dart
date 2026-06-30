class Reservation {
  Reservation({
    required this.id,
    required this.name,
    required this.date,
    required this.time,
    required this.guests,
    required this.createdAt,
  });

  final String id;
  final String name;
  final DateTime date;
  final String time;
  final int guests;
  final DateTime createdAt;
}

const List<String> reservationTimes = [
  '11:30 AM',
  '12:00 PM',
  '12:30 PM',
  '1:00 PM',
  '6:00 PM',
  '6:30 PM',
  '7:00 PM',
  '7:30 PM',
  '8:00 PM',
];

enum OrderStatus { preparing, ready, completed }

class PlacedOrder {
  PlacedOrder({
    required this.id,
    required this.items,
    required this.total,
    required this.placedAt,
    this.status = OrderStatus.preparing,
  });

  final String id;
  final Map<String, int> items;
  final double total;
  final DateTime placedAt;
  OrderStatus status;

  String get statusLabel => switch (status) {
        OrderStatus.preparing => 'Preparing',
        OrderStatus.ready => 'Ready',
        OrderStatus.completed => 'Completed',
      };
}

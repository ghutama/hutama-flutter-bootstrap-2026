import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../models/order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.orders,
    required this.onAdvanceStatus,
    required this.onReorder,
  });

  final List<PlacedOrder> orders;
  final void Function(PlacedOrder order) onAdvanceStatus;
  final void Function(PlacedOrder order) onReorder;

  static const _charcoal = Color(0xFF1A1A1A);
  static const _gold = Color(0xFFD4AF37);
  static const _goldDark = Color(0xFFB8960C);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: _charcoal,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Orders',
                style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text('注文履歴', style: TextStyle(color: Color(0xB3D4AF37), fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[orders.length - 1 - index];
                    return _buildOrderCard(order);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No orders yet', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(
            'Add items from Home or Menu,\nthen place your order.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(PlacedOrder order) {
    final time =
        '${order.placedAt.hour.toString().padLeft(2, '0')}:${order.placedAt.minute.toString().padLeft(2, '0')}';
    final date =
        '${order.placedAt.day}/${order.placedAt.month}/${order.placedAt.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                _statusChip(order.status),
              ],
            ),
            const SizedBox(height: 4),
            Text('$date at $time', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const Divider(height: 20),
            ...order.items.entries.map((entry) {
              final item = menuItems.firstWhere((m) => m.name == entry.key);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Text(item.emoji, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(child: Text('${entry.value}x ${item.name}', style: const TextStyle(fontSize: 14))),
                    Text('\$${(item.price * entry.value).toStringAsFixed(2)}'),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _goldDark),
                ),
                Row(
                  children: [
                    if (order.status != OrderStatus.completed)
                      TextButton(
                        onPressed: () => onAdvanceStatus(order),
                        child: Text(
                          order.status == OrderStatus.preparing ? 'Mark Ready' : 'Complete',
                          style: const TextStyle(color: _goldDark),
                        ),
                      ),
                    OutlinedButton(
                      onPressed: () => onReorder(order),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _goldDark,
                        side: const BorderSide(color: _gold),
                      ),
                      child: const Text('Reorder'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(OrderStatus status) {
    final String label;
    final Color background;
    final Color textColor;

    switch (status) {
      case OrderStatus.preparing:
        label = 'Preparing';
        background = Colors.orange.withValues(alpha: 0.15);
        textColor = Colors.orange.shade800;
      case OrderStatus.ready:
        label = 'Ready';
        background = Colors.green.withValues(alpha: 0.15);
        textColor = Colors.green.shade800;
      case OrderStatus.completed:
        label = 'Completed';
        background = Colors.grey.withValues(alpha: 0.15);
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/reservation.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'reservations_screen.dart';


class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key});

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  static const _cream = Color(0xFFFFF8F0);
  static const _charcoal = Color(0xFF1A1A1A);
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFE8C872);
  static const _goldDark = Color(0xFFB8960C);

  String _selectedCategory = 'All';
  int _navIndex = 0;
  int _orderCounter = 1000;
  int _reservationCounter = 1;
  final Map<String, int> _cart = {};
  final List<PlacedOrder> _orders = [];
  final List<Reservation> _reservations = [];

  List<MenuItem> get _filteredItems {
    if (_selectedCategory == 'All') return menuItems;
    return menuItems.where((item) => item.category == _selectedCategory).toList();
  }

  int get _cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  double get _cartTotal {
    var total = 0.0;
    for (final entry in _cart.entries) {
      final item = menuItems.firstWhere((m) => m.name == entry.key);
      total += item.price * entry.value;
    }
    return total;
  }

  void _addToCart(MenuItem item) {
    setState(() => _cart[item.name] = (_cart[item.name] ?? 0) + 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${item.name} to cart'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _charcoal,
        ),
      );
  }

  void _placeOrder() {
    if (_cart.isEmpty) return;

    final order = PlacedOrder(
      id: '${_orderCounter++}',
      items: Map<String, int>.from(_cart),
      total: _cartTotal,
      placedAt: DateTime.now(),
    );

    setState(() {
      _orders.add(order);
      _cart.clear();
      _navIndex = 2;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order placed! いただきます 🍱'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _advanceOrderStatus(PlacedOrder order) {
    setState(() {
      if (order.status == OrderStatus.preparing) {
        order.status = OrderStatus.ready;
      } else if (order.status == OrderStatus.ready) {
        order.status = OrderStatus.completed;
      }
    });
  }

  void _reorder(PlacedOrder order) {
    setState(() {
      for (final entry in order.items.entries) {
        _cart[entry.key] = (_cart[entry.key] ?? 0) + entry.value;
      }
      _navIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Items added back to cart'), behavior: SnackBarBehavior.floating),
    );
  }

  void _bookReservation(String name, DateTime date, String time, int guests) {
    setState(() {
      _reservations.add(
        Reservation(
          id: 'R${_reservationCounter++}',
          name: name,
          date: date,
          time: time,
          guests: guests,
          createdAt: DateTime.now(),
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Table booked for $name on ${date.day}/${date.month}/${date.year} at $time'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _cancelReservation(Reservation reservation) {
    setState(() => _reservations.remove(reservation));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reservation cancelled'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: switch (_navIndex) {
        0 => _buildHome(),
        1 => MenuScreen(onAddToCart: _addToCart),
        2 => OrdersScreen(
            orders: _orders,
            onAdvanceStatus: _advanceOrderStatus,
            onReorder: _reorder,
          ),
        3 => ReservationsScreen(
            reservations: _reservations,
            onBook: _bookReservation,
            onCancel: _cancelReservation,
          ),
        4 => ProfileScreen(
            onSignIn: (email, password) async {
              try {
                await FirebaseAuth.instance.signInWithEmailAndPassword(
                  email: email.trim(),
                  password: password.trim(),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Successfully logged in!')),
                );
              } on FirebaseAuthException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.message ?? 'Sign in failed.')),
                );
              }
            },
            onSignUp: (email, password) async {
              try {
                final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
                  email: email.trim(),
                  password: password.trim(),
                );

                await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
                  'email': email.trim(),
                  'createdAt': FieldValue.serverTimestamp(),
                });

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account created successfully!')),
                );
              } on FirebaseAuthException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.message ?? 'Sign up failed.')),
                );
              }
            },
          ),
        _ => _buildHome(),
      },
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHome() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          backgroundColor: _charcoal,
          foregroundColor: _gold,
          iconTheme: const IconThemeData(color: _gold),
          flexibleSpace: FlexibleSpaceBar(
            title: const Text(
              'Kuro',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: _gold,
              ),
            ),
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A0A0A),
                    Color(0xFF1A1A1A),
                    Color(0xFF2A2418),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    top: 30,
                    child: Text(
                      '黒',
                      style: TextStyle(
                        fontSize: 120,
                        color: _gold.withValues(alpha: 0.08),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 20,
                    bottom: 60,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '桜キッチン',
                          style: TextStyle(
                            color: _goldLight,
                            fontSize: 14,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Japanese Fine Dining',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: Badge(
                isLabelVisible: _cartCount > 0,
                label: Text(
                  '$_cartCount',
                  style: const TextStyle(color: _charcoal),
                ),
                backgroundColor: _gold,
                child: const Icon(Icons.shopping_bag_outlined, color: _gold),
              ),
              onPressed: _showCartSheet,
            ),
          ],
        ),
        SliverToBoxAdapter(child: _buildInfoCards()),
        SliverToBoxAdapter(child: _buildCategoryChips()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildMenuCard(_filteredItems[index]),
              childCount: _filteredItems.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCards() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _infoTile(Icons.star, '4.8', 'Rating'),
          const SizedBox(width: 12),
          _infoTile(Icons.schedule, '25 min', 'Delivery'),
          const SizedBox(width: 12),
          _infoTile(Icons.location_on, '2.1 km', 'Distance'),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: _gold, size: 22),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category == _selectedCategory;
          return FilterChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) => setState(() => _selectedCategory = category),
            selectedColor: _gold.withValues(alpha: 0.15),
            checkmarkColor: _goldDark,
            labelStyle: TextStyle(
              color: selected ? _goldDark : _charcoal,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
            side: BorderSide(color: selected ? _gold : Colors.grey.shade300),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(MenuItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    item.japaneseName,
                    style: TextStyle(color: _goldDark, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _charcoal,
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => _addToCart(item),
                        icon: const Icon(Icons.add, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: _charcoal,
                          minimumSize: const Size(36, 36),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_cartCount > 0 && (_navIndex == 0 || _navIndex == 1))
          Material(
            elevation: 8,
            child: InkWell(
              onTap: _showCartSheet,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                color: _charcoal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_cartCount item${_cartCount == 1 ? '' : 's'} in cart',
                      style: const TextStyle(color: _goldLight, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      '\$${_cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: _gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        NavigationBar(
          selectedIndex: _navIndex,
          onDestinationSelected: (index) => setState(() => _navIndex = index),
          backgroundColor: Colors.white,
          indicatorColor: _gold.withValues(alpha: 0.15),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: _goldDark, fontWeight: FontWeight.w600);
            }
            return TextStyle(color: Colors.grey[600]);
          }),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu), label: 'Menu'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
            NavigationDestination(icon: Icon(Icons.event_seat_outlined), selectedIcon: Icon(Icons.event_seat), label: 'Reserve'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ],
    );
  }

  void _showCartSheet() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Your Order', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('$_cartCount items', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              const SizedBox(height: 16),
              ..._cart.entries.map((entry) {
                final item = menuItems.firstWhere((m) => m.name == entry.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Text(item.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(child: Text('${entry.value}x ${item.name}')),
                      Text('\$${(item.price * entry.value).toStringAsFixed(2)}'),
                    ],
                  ),
                );
              }),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('\$${_cartTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _goldDark)),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  _placeOrder();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _charcoal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Place Order', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }
}

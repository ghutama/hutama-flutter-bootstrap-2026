import 'package:flutter/material.dart';

import '../models/menu_item.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.onAddToCart,
  });

  final void Function(MenuItem item) onAddToCart;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const _cream = Color(0xFFFFF8F0);
  static const _charcoal = Color(0xFF1A1A1A);
  static const _gold = Color(0xFFD4AF37);
  static const _goldDark = Color(0xFFB8960C);

  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<MenuItem> get _filteredItems {
    var items = _selectedCategory == 'All'
        ? menuItems
        : menuItems.where((item) => item.category == _selectedCategory);
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      items = items.where(
        (item) =>
            item.name.toLowerCase().contains(query) ||
            item.japaneseName.contains(query) ||
            item.category.toLowerCase().contains(query),
      );
    }
    return items.toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: _charcoal,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Full Menu',
                style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('メニュー', style: TextStyle(color: _gold.withValues(alpha: 0.7), fontSize: 13)),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                style: const TextStyle(color: _charcoal),
                decoration: InputDecoration(
                  hintText: 'Search dishes...',
                  prefixIcon: const Icon(Icons.search, color: _gold),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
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
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('No dishes found', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _buildMenuCard(items[index]),
                ),
        ),
      ],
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
              child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 32))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.category,
                          style: const TextStyle(fontSize: 10, color: _goldDark, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  Text(item.japaneseName, style: const TextStyle(color: _goldDark, fontSize: 12)),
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
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _charcoal),
                      ),
                      IconButton.filled(
                        onPressed: () => widget.onAddToCart(item),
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
}

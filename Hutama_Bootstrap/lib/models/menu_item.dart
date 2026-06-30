class MenuItem {
  const MenuItem({
    required this.name,
    required this.japaneseName,
    required this.description,
    required this.price,
    required this.category,
    required this.emoji,
  });

  final String name;
  final String japaneseName;
  final String description;
  final double price;
  final String category;
  final String emoji;
}

const List<MenuItem> menuItems = [
  MenuItem(
    name: 'Salmon Nigiri',
    japaneseName: 'サーモン握り',
    description: 'Fresh Atlantic salmon over seasoned rice.',
    price: 6.50,
    category: 'Sushi',
    emoji: '🍣',
  ),
  MenuItem(
    name: 'Dragon Roll',
    japaneseName: 'ドラゴンロール',
    description: 'Eel, avocado, cucumber with spicy mayo.',
    price: 14.00,
    category: 'Sushi',
    emoji: '🐉',
  ),
  MenuItem(
    name: 'Tonkotsu Ramen',
    japaneseName: '豚骨ラーメン',
    description: 'Rich pork broth, chashu, soft egg, nori.',
    price: 13.50,
    category: 'Ramen',
    emoji: '🍜',
  ),
  MenuItem(
    name: 'Miso Ramen',
    japaneseName: '味噌ラーメン',
    description: 'Savory miso broth with corn and butter.',
    price: 12.00,
    category: 'Ramen',
    emoji: '🥣',
  ),
  MenuItem(
    name: 'Chicken Teriyaki Bento',
    japaneseName: '照り焼き弁当',
    description: 'Grilled chicken, rice, salad, and miso soup.',
    price: 15.00,
    category: 'Bento',
    emoji: '🍱',
  ),
  MenuItem(
    name: 'Edamame',
    japaneseName: '枝豆',
    description: 'Steamed soybeans with sea salt.',
    price: 5.00,
    category: 'Appetizer',
    emoji: '🫛',
  ),
  MenuItem(
    name: 'Gyoza',
    japaneseName: '餃子',
    description: 'Pan-fried pork dumplings (6 pcs).',
    price: 7.50,
    category: 'Appetizer',
    emoji: '🥟',
  ),
  MenuItem(
    name: 'Matcha Latte',
    japaneseName: '抹茶ラテ',
    description: 'Ceremonial grade matcha with steamed milk.',
    price: 4.50,
    category: 'Drinks',
    emoji: '🍵',
  ),
  MenuItem(
    name: 'Sake',
    japaneseName: '日本酒',
    description: 'Warm junmai sake, 180ml.',
    price: 8.00,
    category: 'Drinks',
    emoji: '🍶',
  ),
];

const List<String> categories = [
  'All',
  'Sushi',
  'Ramen',
  'Bento',
  'Appetizer',
  'Drinks',
];

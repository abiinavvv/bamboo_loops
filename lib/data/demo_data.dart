import 'dart:typed_data';

import 'package:flutter/material.dart';

Color hexColor(int rgb) {
  return Color.fromARGB(0xFF, (rgb >> 16) & 0xFF, (rgb >> 8) & 0xFF, rgb & 0xFF);
}

String grouped(int value) {
  final digits = value.abs().toString();
  if (digits.length <= 3) return digits;
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) parts.insert(0, head);
  return '${parts.join(',')},$tail';
}

String inr(int value) => '₹${grouped(value)}';

String ratingText(double rating) {
  if (rating == rating.roundToDouble()) return rating.toStringAsFixed(0);
  return rating.toStringAsFixed(1);
}

String shortDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${date.day} ${months[date.month - 1]}';
}

String initialOf(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Y';
  return trimmed[0].toUpperCase();
}

class GroveUser {
  const GroveUser(this.handle, this.place, this.color);
  final String handle;
  final String place;
  final Color color;
}

class Comment {
  Comment({required this.user, required this.text});
  final String user;
  final String text;
}

class Post {
  Post({
    required this.id,
    required this.user,
    required this.loc,
    required this.color,
    required this.caption,
    required this.tags,
    required this.artIndex,
    required this.likes,
    required this.time,
    required this.comments,
    this.photo,
    this.liked = false,
    this.saved = false,
  });

  final int id;
  final String user;
  final String loc;
  final Color color;
  String caption;
  String tags;
  final int artIndex;
  Uint8List? photo;
  int likes;
  bool liked;
  bool saved;
  final String time;
  final List<Comment> comments;
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.seller,
    required this.rating,
    required this.artIndex,
    this.photo,
  });

  final int id;
  final String name;
  final String category;
  final int price;
  final String seller;
  final double rating;
  final int artIndex;
  Uint8List? photo;
}

class CartLine {
  CartLine(this.productId, this.qty);
  final int productId;
  int qty;
}

class OrderLine {
  const OrderLine({required this.name, required this.qty, required this.artIndex, this.photo});
  final String name;
  final int qty;
  final int artIndex;
  final Uint8List? photo;
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.items,
    required this.total,
    required this.pay,
    required this.date,
  });

  final String id;
  final List<OrderLine> items;
  final int total;
  final String pay;
  final String date;
}

class Lesson {
  const Lesson(this.title, this.length, this.emoji, this.body);
  final String title;
  final String length;
  final String emoji;
  final String body;
}

class SectionItem {
  const SectionItem(this.title, this.detail);
  final String title;
  final String detail;
}

class HubSection {
  const HubSection({
    required this.id,
    required this.title,
    required this.emoji,
    required this.action,
    required this.doneLabel,
    required this.items,
  });

  final String id;
  final String title;
  final String emoji;
  final String action;
  final String doneLabel;
  final List<SectionItem> items;
}

class HeroSlide {
  const HeroSlide(this.title, this.subtitle, this.target, this.art, this.emoji);
  final String title;
  final String subtitle;
  final String target;
  final int art;
  final String emoji;
}

class HubTile {
  const HubTile(this.id, this.title, this.subtitle, this.icon, this.background, this.accent);
  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final Color background;
  final Color accent;
}

const categories = ['Poles', 'Furniture', 'Crafts', 'Plants', 'Kitchen', 'Decor'];

const categoryImage = {
  'All': 'assets/categories/all.png',
  'Poles': 'assets/categories/poles.png',
  'Furniture': 'assets/categories/furniture.png',
  'Crafts': 'assets/categories/crafts.png',
  'Plants': 'assets/categories/plants.png',
  'Kitchen': 'assets/categories/kitchen.png',
  'Decor': 'assets/categories/decor.png',
};

const heroSlides = [
  HeroSlide('Bamboo Products Marketplace', 'Buy and sell poles, furniture and crafts', 'market', 2, '🪑'),
  HeroSlide('Learn from master growers', 'Training and courses for every level', 'training', 3, '🎓'),
  HeroSlide('Meet buyers at bamboo events', 'Expos, meet-ups and export calls', 'events', 5, '📅'),
];

const hubTiles = [
  HubTile('market', 'Marketplace', 'Buy & Sell', 'cart', Color(0xFFDFF3D4), Color(0xFF2E9A4F)),
  HubTile('training', 'Training', '& Courses', 'cap', Color(0xFFDCEBFA), Color(0xFF2478C2)),
  HubTile('tools', 'Tools', '& Equipment', 'gear', Color(0xFFFBEAD2), Color(0xFFE08A12)),
  HubTile('resources', 'Resources', '(Designs, Manuals)', 'sprout', Color(0xFFE8E0F7), Color(0xFF7A4FC2)),
  HubTile('producers', 'Producers', '& Enterprises', 'people', Color(0xFFD6F1EE), Color(0xFF1C9A8F)),
  HubTile('events', 'Events', '& Opportunities', 'cal', Color(0xFFFBDFE8), Color(0xFFD6336C)),
];

const lessons = [
  Lesson(
    'Why bamboo is a super material',
    '4 min',
    '🌿',
    'Bamboo is a grass, not a tree. Some species grow up to 90 cm a day, mature in 3 to 5 years and regrow after harvest without replanting. Its tensile strength rivals steel.',
  ),
  Lesson(
    'How to choose quality poles',
    '3 min',
    '🎋',
    'Pick mature poles (3+ years), straight, with an even golden-green color. Avoid cracks and tiny holes, which signal borers. Tap it: a clear ring means dry, dense culm.',
  ),
  Lesson(
    'Curing and treating bamboo',
    '5 min',
    '🧪',
    'Soak freshly cut poles in a borax and boric acid solution, then dry in shade for 2 to 4 weeks. Treated bamboo resists insects and rot and can last 15 years or more.',
  ),
  Lesson(
    'Growing your own grove',
    '6 min',
    '🌱',
    'Choose clumping species for small plots. Plant at the start of monsoon, 3 to 4 metres apart, mulch well and water deeply through the first year.',
  ),
  Lesson(
    'Bamboo crafts to start with',
    '4 min',
    '🧺',
    'Begin with coasters, baskets and lamp shades. Split bamboo along the grain with a sharp knife, smooth the edges with sandpaper and seal with natural oil.',
  ),
  Lesson(
    'Pricing and selling tips',
    '3 min',
    '💰',
    'Photograph in daylight, state pole size and age, and price per piece. Bundles and free local delivery help listings sell faster.',
  ),
];

const facts = [
  ['90 cm', 'growth in one day'],
  ['3 to 5 yrs', 'to mature'],
  ['1,400+', 'species worldwide'],
  ['Grass', 'not a tree'],
];

const searchSuggestions = ['poles', 'furniture', 'scaffolding', 'plants', 'basket', 'Kochi'];

const notifications = [
  ('📦', 'Your order is being packed', '2m ago'),
  ('❤️', 'bamboo_grove liked your post', '1h ago'),
  ('📅', 'Bamboo Expo 2026 registrations are open', 'Today'),
];

final groveUsers = [
  GroveUser('bamboo_grove', 'Wayanad', hexColor(0x2E8B57)),
  GroveUser('green_mason', 'Kochi', hexColor(0xC98B2B)),
  GroveUser('kerala_crafts', 'Thrissur', hexColor(0x7A5CC4)),
  GroveUser('eco.living', 'Munnar', hexColor(0x2B8AA8)),
  GroveUser('bella.bamboo', 'Alappuzha', hexColor(0xC4496A)),
  GroveUser('forest_fern', 'Idukki', hexColor(0x4A8A2A)),
];

const hubSections = [
  HubSection(
    id: 'training',
    title: 'Training & Courses',
    emoji: '🎓',
    action: 'Enroll',
    doneLabel: 'Enrolled ✓',
    items: [
      SectionItem('Bamboo Farming Basics', '6 weeks, online, beginner'),
      SectionItem('Bamboo Treatment and Curing', '3 days, hands-on, Wayanad'),
      SectionItem('Furniture Making Workshop', '2 weeks, Kochi studio'),
      SectionItem('Bamboo Business Starter', '4 weeks, online, free'),
    ],
  ),
  HubSection(
    id: 'tools',
    title: 'Tools & Equipment',
    emoji: '🛠️',
    action: 'Enquire',
    doneLabel: 'Enquiry sent ✓',
    items: [
      SectionItem('Bamboo Splitting Machine', 'from ₹18,500'),
      SectionItem('Node Cutter Set', 'from ₹2,400'),
      SectionItem('Treatment Soak Tank', 'from ₹9,900'),
      SectionItem('Precision Planer', 'from ₹14,000'),
    ],
  ),
  HubSection(
    id: 'resources',
    title: 'Resources',
    emoji: '📘',
    action: 'Save',
    doneLabel: 'Saved ✓',
    items: [
      SectionItem('Chair and Table Designs', '12 design drawings (PDF)'),
      SectionItem('Treatment Manual', 'Step-by-step guide'),
      SectionItem('Grove Planting Guide', 'Spacing and care calendar'),
      SectionItem('Pricing Sheet Template', 'Calculator for small makers'),
    ],
  ),
  HubSection(
    id: 'producers',
    title: 'Producers & Enterprises',
    emoji: '🏭',
    action: 'Follow',
    doneLabel: 'Following ✓',
    items: [
      SectionItem('Wayanad Bamboo Co-op', 'Wayanad, 40 growers'),
      SectionItem('Kerala Craft Collective', 'Thrissur, weavers'),
      SectionItem('GreenMason Studio', 'Kochi, furniture'),
      SectionItem('Idukki Grove Farms', 'Idukki, poles and seedlings'),
    ],
  ),
  HubSection(
    id: 'events',
    title: 'Events & Opportunities',
    emoji: '📅',
    action: 'Register',
    doneLabel: 'Registered ✓',
    items: [
      SectionItem('Bamboo Expo 2026', '28 Nov, Kochi'),
      SectionItem('Weavers Meet-up', '5 Dec, Thrissur'),
      SectionItem('Export Buyers Call', '12 Dec, online'),
      SectionItem('Grove Planting Day', '20 Dec, Munnar'),
    ],
  ),
];

HubSection sectionById(String id) => hubSections.firstWhere((section) => section.id == id);

List<Post> seedPosts() {
  const seeds = [
    ('Harvest morning at the grove. 40 fresh Moso poles cut today.', '#harvest #moso', 1284),
    ('Hand-built bamboo lounge chair, finished with natural oil.', '#furniture #handmade', 932),
    ('Weaving baskets the way my grandmother taught me.', '#craft #weaving', 2210),
    ('Our rooftop bamboo garden is finally thick enough for shade.', '#plants #green', 764),
    ('Zero-plastic kitchen: bamboo spoons, boards and straws.', '#kitchen #ecoliving', 1503),
    ('Sunrise through the bamboo forest in Idukki.', '#nature #forest', 3120),
  ];
  return [
    for (var i = 0; i < seeds.length; i++)
      Post(
        id: i + 1,
        user: groveUsers[i].handle,
        loc: groveUsers[i].place,
        color: groveUsers[i].color,
        caption: seeds[i].$1,
        tags: seeds[i].$2,
        artIndex: i,
        likes: seeds[i].$3,
        time: '${i + 1}h',
        comments: [
          Comment(user: groveUsers[(i + 1) % 6].handle, text: 'Beautiful work! 🌿'),
          Comment(user: groveUsers[(i + 3) % 6].handle, text: 'Where can I buy this?'),
        ],
      ),
  ];
}

List<Product> seedProducts() {
  const seeds = [
    ('Moso Bamboo Poles (10 pcs)', 'Poles', 1499, 'bamboo_grove', 4.8),
    ('Scaffolding Bamboo Set', 'Poles', 3299, 'green_mason', 4.6),
    ('Bamboo Lounge Chair', 'Furniture', 5499, 'green_mason', 4.9),
    ('Folding Bamboo Table', 'Furniture', 3899, 'bamboo_grove', 4.7),
    ('Handwoven Basket Set', 'Crafts', 799, 'kerala_crafts', 4.9),
    ('Bamboo Wind Chimes', 'Crafts', 449, 'kerala_crafts', 4.5),
    ('Moso Bamboo Seedling', 'Plants', 299, 'forest_fern', 4.8),
    ('Golden Bamboo Pot Plant', 'Plants', 649, 'eco.living', 4.6),
    ('Bamboo Cutting Board', 'Kitchen', 599, 'eco.living', 4.7),
    ('Spoon and Straw Combo', 'Kitchen', 249, 'bella.bamboo', 4.8),
    ('Bamboo Pendant Lamp', 'Decor', 1799, 'bella.bamboo', 4.9),
    ('Wall Bamboo Screen', 'Decor', 2199, 'kerala_crafts', 4.5),
  ];
  return [
    for (var i = 0; i < seeds.length; i++)
      Product(
        id: i + 1,
        name: seeds[i].$1,
        category: seeds[i].$2,
        price: seeds[i].$3,
        seller: seeds[i].$4,
        rating: seeds[i].$5,
        artIndex: i + 2,
      ),
  ];
}

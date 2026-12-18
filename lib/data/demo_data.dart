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
    this.settlement = '',
    this.maker = '',
    this.origin = '',
    this.material = '',
    this.making = '',
    this.grade = '',
    this.length = '',
    this.photo,
    this.asset,
  });

  final int id;
  final String name;
  final String category;
  final int price;
  final String seller;
  final double rating;
  final int artIndex;
  final String settlement;
  final String maker;
  final String origin;
  final String material;
  final String making;
  final String grade;
  final String length;
  Uint8List? photo;
  final String? asset;

  String get detailLine {
    if (grade.isNotEmpty) return '$grade · $length';
    if (maker.isNotEmpty) return '$maker · $origin';
    return '';
  }
}

class QuoteMessage {
  QuoteMessage({
    required this.fromSeller,
    required this.text,
    this.original,
    this.flagged = false,
    this.system = false,
    DateTime? sentAt,
  }) : sentAt = sentAt ?? DateTime.now();

  final DateTime sentAt;
  final bool fromSeller;
  final String text;
  final String? original;
  final bool flagged;
  final bool system;
  bool showOriginal = false;
  bool reported = false;
}

class QuoteThread {
  QuoteThread({
    required this.productId,
    required this.maker,
    required this.qty,
    required this.neededBy,
    required this.deliverTo,
  });

  final int productId;
  final String maker;
  final int qty;
  final String neededBy;
  final String deliverTo;
  final List<QuoteMessage> messages = [];
  int? quotePrice;
  bool asSeller = false;
  bool accepted = false;
  bool grievance = false;

  /// How many messages the user has already seen in this chat.
  int seen = 0;

  /// Messages from the other person that arrived after the user last looked.
  int get unread => messages.skip(seen).where((message) => !message.system && message.fromSeller != asSeller).length;
}

/// A new message arrived in a chat the user is not looking at.
class MessagePing {
  const MessagePing(this.productId);

  final int productId;
}

class OrderLine {
  const OrderLine({required this.name, required this.qty, required this.artIndex, this.photo, this.asset});
  final String name;
  final int qty;
  final int artIndex;
  final Uint8List? photo;
  final String? asset;
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.productId,
    required this.items,
    required this.total,
    required this.pay,
    required this.status,
    required this.date,
    required this.deliverTo,
  });

  final String id;
  final int productId;
  final List<OrderLine> items;
  final int total;
  final String pay;
  final String status;
  final String date;
  final String deliverTo;

  bool get paid => pay != 'Cash on delivery';
}

class Lesson {
  const Lesson(this.title, this.length, this.emoji, this.body);
  final String title;
  final String length;
  final String emoji;
  final String body;
}

class Course {
  const Course({
    required this.title,
    required this.topics,
    required this.level,
    required this.emoji,
    required this.skill,
    required this.lessonIndexes,
  });

  final String title;
  final List<String> topics;
  final String level;
  final String emoji;
  final String skill;
  final List<int> lessonIndexes;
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

class Settlement {
  const Settlement(this.name, this.line, this.image);

  final String name;
  final String line;
  final String image;
}

const settlements = [
  Settlement('Kottoor', 'Curtains, kitchen tools, rain sticks.', 'assets/categories/decor.png'),
  Settlement('Ambalathinkara', 'Boxes, racks, and furniture.', 'assets/categories/furniture.png'),
  Settlement('Vithura', 'Baskets and handmade crafts.', 'assets/categories/crafts.png'),
];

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

const courses = [
  Course(
    title: 'Bamboo foundations',
    topics: ['Growing'],
    level: 'Beginner',
    emoji: '🌿',
    skill: 'Grass, not a tree',
    lessonIndexes: [0],
  ),
  Course(
    title: 'Poles and treatment',
    topics: ['Materials'],
    level: 'Beginner',
    emoji: '🎋',
    skill: '3 to 5 yrs to mature',
    lessonIndexes: [1, 2],
  ),
  Course(
    title: 'Grow a grove',
    topics: ['Growing'],
    level: 'Beginner',
    emoji: '🌱',
    skill: '90 cm growth in one day',
    lessonIndexes: [3],
  ),
  Course(
    title: 'Craft and sell',
    topics: ['Crafts', 'Business'],
    level: 'Beginner',
    emoji: '🧺',
    skill: '1,400+ species worldwide',
    lessonIndexes: [4, 5],
  ),
];

const courseFilters = ['All', 'Growing', 'Materials', 'Crafts', 'Business'];

int lessonMinutes(Lesson lesson) => int.tryParse(lesson.length.split(' ').first) ?? 0;

int courseMinutes(Course course) {
  var total = 0;
  for (final index in course.lessonIndexes) {
    total += lessonMinutes(lessons[index]);
  }
  return total;
}

List<String> courseOutcomes(Course course) {
  final lines = <String>[];
  for (final index in course.lessonIndexes) {
    for (final part in lessons[index].body.split('. ')) {
      final sentence = part.trim();
      if (sentence.isEmpty) continue;
      lines.add(sentence.endsWith('.') ? sentence : '$sentence.');
      if (lines.length == 3) return lines;
    }
  }
  if (lines.length >= 3 || lines.isEmpty) return lines;
  final last = lines.removeLast();
  final comma = last.indexOf(',');
  if (comma <= 0) return [...lines, last];
  final head = last.substring(0, comma).trim();
  var rest = last.substring(comma + 1).trim();
  if (!rest.endsWith('.')) rest = '$rest.';
  return [...lines, head.endsWith('.') ? head : '$head.', rest];
}

Course courseToContinue(Set<int> read) {
  for (final course in courses) {
    if (course.lessonIndexes.any((index) => !read.contains(index))) return course;
  }
  return courses.first;
}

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
    doneLabel: 'Enrolled',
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
    doneLabel: 'Enquiry sent',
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
    doneLabel: 'Saved',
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
    doneLabel: 'Following',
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
    doneLabel: 'Registered',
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

class _ListingFacts {
  const _ListingFacts({
    this.settlement = '',
    this.maker = '',
    this.origin = '',
    this.material = '',
    this.making = '',
    this.asset = '',
  });

  final String settlement;
  final String maker;
  final String origin;
  final String material;
  final String making;
  final String asset;
}

const _listingFacts = {
  'Flower stand': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Rishma',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/flower_stand.jpg',
  ),
  'Mobile stand': _ListingFacts(
    settlement: 'Vithura',
    maker: 'Kerala Crafts',
    origin: 'Vithura',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/mobile_stand.jpg',
  ),
  'Pencil stand': _ListingFacts(
    settlement: 'Vithura',
    maker: 'Kerala Crafts',
    origin: 'Vithura',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/pencil_stand.jpg',
  ),
  'Tea tray': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Ayana',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/tea_tray.jpg',
  ),
  'Fruits tray': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Ayana',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/fruits_tray.jpg',
  ),
  'Agarbathi stand': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Bhagavathi Kani',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/agarbathi_stand.jpg',
  ),
  'Tissue stand': _ListingFacts(
    settlement: 'Ambalathinkara',
    maker: "Women's group",
    origin: 'Ambalathinkara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/tissue_stand.jpg',
  ),
  'Window curtain': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Vikraman Kani',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/window_curtain.jpg',
  ),
  'Mazha mulli': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Rishma',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/mazha_mulli.jpg',
  ),
  'Lamp shade': _ListingFacts(
    settlement: 'Ambalathinkara',
    maker: "Women's group",
    origin: 'Ambalathinkara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/lamp_shade.jpg',
  ),
  'Visari': _ListingFacts(
    settlement: 'Vithura',
    maker: 'Kerala Crafts',
    origin: 'Vithura',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/visari.jpg',
  ),
  'Spatula': _ListingFacts(
    settlement: 'Kottoor',
    maker: 'Bhagavathi Kani',
    origin: 'Chonampara',
    material: 'Bamboo',
    making: 'Handmade',
    asset: 'assets/products/spatula.jpg',
  ),
};

_ListingFacts _factsFor(String name) => _listingFacts[name] ?? const _ListingFacts();

List<Product> seedProducts() {
  const seeds = [
    ('Flower stand', 'Decor', 699, 'kerala_crafts', 4.8),
    ('Mobile stand', 'Crafts', 349, 'kerala_crafts', 4.7),
    ('Pencil stand', 'Crafts', 299, 'kerala_crafts', 4.6),
    ('Tea tray', 'Kitchen', 549, 'bella.bamboo', 4.8),
    ('Fruits tray', 'Kitchen', 649, 'bella.bamboo', 4.7),
    ('Agarbathi stand', 'Decor', 199, 'kerala_crafts', 4.6),
    ('Tissue stand', 'Decor', 799, 'green_mason', 4.8),
    ('Window curtain', 'Decor', 1899, 'kerala_crafts', 4.7),
    ('Mazha mulli', 'Crafts', 399, 'kerala_crafts', 4.9),
    ('Lamp shade', 'Decor', 1299, 'green_mason', 4.8),
    ('Visari', 'Crafts', 349, 'kerala_crafts', 4.6),
    ('Spatula', 'Kitchen', 179, 'bella.bamboo', 4.7),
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
        settlement: _factsFor(seeds[i].$1).settlement,
        maker: _factsFor(seeds[i].$1).maker,
        origin: _factsFor(seeds[i].$1).origin,
        material: _factsFor(seeds[i].$1).material,
        making: _factsFor(seeds[i].$1).making,
        asset: _factsFor(seeds[i].$1).asset.isEmpty ? null : _factsFor(seeds[i].$1).asset,
      ),
  ];
}

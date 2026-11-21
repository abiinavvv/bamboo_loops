import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/demo_data.dart';

enum AppTab { feed, market, home, learn, assistant }

class AppState extends ChangeNotifier {
  AppState() {
    posts = seedPosts();
    products = seedProducts();
    _nextPostId = posts.length;
    _nextProductId = products.length;
  }

  late final List<Post> posts;
  late final List<Product> products;
  final List<CartLine> cart = [];
  final List<CustomerOrder> orders = [];
  final Set<int> readLessons = {};
  final Set<String> sectionToggles = {};

  AppTab tab = AppTab.home;
  AppTab _returnTab = AppTab.home;
  String category = 'All';
  int profileTab = 0;
  int heroIndex = 0;
  String name = 'You';
  String bio = 'Bamboo lover from Kerala 🎋';
  ThemeMode themeMode = ThemeMode.system;
  bool started = false;
  bool notificationsSeen = false;

  late int _nextPostId;
  late int _nextProductId;
  final _random = Random();

  int get cartCount => cart.fold(0, (sum, line) => sum + line.qty);

  int get subtotal => cart.fold(0, (sum, line) => sum + productById(line.productId).price * line.qty);

  int get shipping => cart.isEmpty || subtotal >= 999 ? 0 : 49;

  int get total => subtotal + shipping;

  int get myPostCount => posts.where((post) => post.user == 'you').length;

  int get myListingCount => products.where((product) => product.seller == 'you').length;

  List<Post> get myPosts => posts.where((post) => post.user == 'you').toList();

  List<Product> get myListings => products.where((product) => product.seller == 'you').toList();

  List<Product> get visibleProducts =>
      products.where((product) => category == 'All' || product.category == category).toList();

  Product productById(int id) => products.firstWhere((product) => product.id == id);

  void setTab(AppTab value) {
    if (tab == value) return;
    if (value == AppTab.assistant) _returnTab = tab;
    tab = value;
    notifyListeners();
  }

  void leaveAssistant() => setTab(_returnTab);

  void setCategory(String value) {
    if (category == value) return;
    category = value;
    notifyListeners();
  }

  void setProfileTab(int value) {
    if (profileTab == value) return;
    profileTab = value;
    notifyListeners();
  }

  void setHero(int index) {
    final next = index % heroSlides.length;
    if (next == heroIndex) return;
    heroIndex = next;
    notifyListeners();
  }

  void nextHero() => setHero(heroIndex + 1);

  void toggleTheme(Brightness current) {
    themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void finishSplash() {
    if (started) return;
    started = true;
    notifyListeners();
  }

  void markNotificationsSeen() {
    if (notificationsSeen) return;
    notificationsSeen = true;
    notifyListeners();
  }

  void toggleLike(Post post) {
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    notifyListeners();
  }

  void likeFromDoubleTap(Post post) {
    if (post.liked) return;
    post.liked = true;
    post.likes += 1;
    notifyListeners();
  }

  void toggleSave(Post post) {
    post.saved = !post.saved;
    notifyListeners();
  }

  void addComment(Post post, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    post.comments.add(Comment(user: 'you', text: trimmed));
    notifyListeners();
  }

  void addPost({required String caption, required String tags, Uint8List? photo}) {
    _nextPostId += 1;
    posts.insert(
      0,
      Post(
        id: _nextPostId,
        user: 'you',
        loc: 'India',
        color: hexColor(0x2E8B57),
        caption: caption,
        tags: tags,
        artIndex: _nextPostId,
        likes: 0,
        time: 'now',
        comments: [],
        photo: photo,
      ),
    );
    tab = AppTab.feed;
    notifyListeners();
  }

  void addProduct({required String name, required int price, required String category, Uint8List? photo}) {
    _nextProductId += 1;
    products.insert(
      0,
      Product(
        id: _nextProductId,
        name: name,
        category: category,
        price: price,
        seller: 'you',
        rating: 5,
        artIndex: _nextProductId,
        photo: photo,
      ),
    );
    this.category = 'All';
    tab = AppTab.market;
    notifyListeners();
  }

  void markRead(int index) {
    if (readLessons.add(index)) notifyListeners();
  }

  bool sectionOn(String id, int index) => sectionToggles.contains('$id$index');

  /// Returns true when the row was already selected.
  bool toggleSection(String id, int index) {
    final key = '$id$index';
    final wasOn = !sectionToggles.add(key);
    if (wasOn) sectionToggles.remove(key);
    notifyListeners();
    return wasOn;
  }

  int qtyOf(int productId) {
    final index = cart.indexWhere((line) => line.productId == productId);
    if (index < 0) return 0;
    return cart[index].qty;
  }

  void addToCart(int productId) {
    final index = cart.indexWhere((line) => line.productId == productId);
    if (index < 0) {
      cart.add(CartLine(productId, 1));
    } else {
      cart[index].qty += 1;
    }
    notifyListeners();
  }

  void changeQty(int productId, int delta) {
    final index = cart.indexWhere((line) => line.productId == productId);
    if (index < 0) return;
    cart[index].qty += delta;
    if (cart[index].qty < 1) cart.removeAt(index);
    notifyListeners();
  }

  void removeFromCart(int productId) {
    cart.removeWhere((line) => line.productId == productId);
    notifyListeners();
  }

  CustomerOrder placeOrder(String pay) {
    final order = CustomerOrder(
      id: 'BMB${100000 + _random.nextInt(900000)}',
      items: [
        for (final line in cart)
          OrderLine(
            name: productById(line.productId).name,
            qty: line.qty,
            artIndex: productById(line.productId).artIndex,
            photo: productById(line.productId).photo,
          ),
      ],
      total: total,
      pay: pay,
      date: shortDate(DateTime.now()),
    );
    orders.insert(0, order);
    cart.clear();
    notifyListeners();
    return order;
  }

  void updateProfile(String nextName, String nextBio) {
    name = nextName.trim().isEmpty ? 'You' : nextName.trim();
    bio = nextBio;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({required AppState state, required super.child, super.key}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing');
    return scope!.notifier!;
  }
}

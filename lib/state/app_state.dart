import 'dart:async';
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
  final List<CustomerOrder> orders = [];
  final Map<int, QuoteThread> threads = {};
  Timer? _quoteReply;

  /// The chat currently on screen, if any. Messages arriving there count as
  /// seen straight away.
  int? openThreadId;

  /// Fires when a message lands in a chat the user is not looking at.
  final ValueNotifier<MessagePing?> messagePing = ValueNotifier(null);
  final Set<int> readLessons = {};
  final Set<String> sectionToggles = {};

  AppTab tab = AppTab.home;
  AppTab _returnTab = AppTab.home;
  String category = 'All';
  String settlement = '';
  bool marketNavVisible = true;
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

  int get myPostCount => posts.where((post) => post.user == 'you').length;

  int get myListingCount => products.where((product) => product.seller == 'you').length;

  List<Post> get myPosts => posts.where((post) => post.user == 'you').toList();

  List<Product> get myListings => products.where((product) => product.seller == 'you').toList();

  List<Product> get visibleProducts => products.where((product) {
    final inCategory = category == 'All' || product.category == category;
    final inPlace = settlement.isEmpty || product.settlement == settlement;
    return inCategory && inPlace;
  }).toList();

  Product productById(int id) => products.firstWhere((product) => product.id == id);

  void setTab(AppTab value) {
    if (tab == value) return;
    if (value == AppTab.assistant) _returnTab = tab;
    tab = value;
    marketNavVisible = true;
    notifyListeners();
  }

  void leaveAssistant() => setTab(_returnTab);

  void setCategory(String value) {
    if (category == value) return;
    category = value;
    notifyListeners();
  }

  void setMarketNavVisible(bool value) {
    if (marketNavVisible == value) return;
    marketNavVisible = value;
    notifyListeners();
  }

  void setProfileTab(int value) {
    if (profileTab == value) return;
    profileTab = value;
    notifyListeners();
  }

  void setSettlement(String value) {
    if (settlement == value) return;
    settlement = value;
    notifyListeners();
  }

  void openSettlement(String place) {
    settlement = place;
    category = 'All';
    tab = AppTab.market;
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
    settlement = '';
    tab = AppTab.market;
    notifyListeners();
  }

  void markRead(int index) {
    if (readLessons.add(index)) notifyListeners();
  }

  void completeCourse(Course course) {
    final before = readLessons.length;
    readLessons.addAll(course.lessonIndexes);
    if (readLessons.length != before) notifyListeners();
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

  QuoteThread? threadFor(int productId) => threads[productId];

  /// Unread messages across every chat, for the Messages badge.
  int get unreadMessages => threads.values.fold(0, (sum, thread) => sum + thread.unread);

  void openThread(int productId) {
    openThreadId = productId;
    final thread = threads[productId];
    if (thread == null) return;
    thread.seen = thread.messages.length;
    notifyListeners();
  }

  /// Called from the chat screen's dispose, so it must not notify.
  void closeThread(int productId) {
    if (openThreadId == productId) openThreadId = null;
  }

  /// Marks a chat read if it is on screen, otherwise announces the new
  /// message. Call after adding a message, before notifying.
  void _arrived(QuoteThread thread, {bool fromOther = false}) {
    if (openThreadId == thread.productId) {
      thread.seen = thread.messages.length;
    } else if (fromOther) {
      messagePing.value = MessagePing(thread.productId);
    }
  }

  @override
  void dispose() {
    _quoteReply?.cancel();
    messagePing.dispose();
    super.dispose();
  }

  List<QuoteThread> get quoteThreads {
    final list = threads.values.toList();
    list.sort((a, b) => b.productId.compareTo(a.productId));
    return list;
  }

  bool listingIsMine(int productId) => productById(productId).seller == 'you';

  List<QuoteThread> get enquiries => quoteThreads.where((thread) => !listingIsMine(thread.productId)).toList();

  List<QuoteThread> get sellerQuotes => quoteThreads.where((thread) => listingIsMine(thread.productId)).toList();

  void confirmQuote(Product product, int qty, String neededBy, String deliverTo) {
    if (threads.containsKey(product.id)) return;
    final maker = product.maker.isNotEmpty ? product.maker : product.seller;
    final place = product.origin.isNotEmpty
        ? product.origin
        : (product.settlement.isNotEmpty ? product.settlement : 'the workshop');
    final thread = QuoteThread(productId: product.id, maker: maker, qty: qty, neededBy: neededBy, deliverTo: deliverTo);
    thread.messages.add(
      QuoteMessage(
        fromSeller: false,
        text: 'I would like $qty × ${product.name}, by $neededBy, delivered to $deliverTo.',
      ),
    );
    thread.seen = thread.messages.length;
    threads[product.id] = thread;
    notifyListeners();
    _quoteReply?.cancel();
    _quoteReply = Timer(const Duration(milliseconds: 1100), () {
      final current = threads[product.id];
      if (current == null || current.messages.any((message) => message.fromSeller)) return;
      final quote = product.price >= 500
          ? product.price - 20
          : (product.price > 10 ? product.price - 10 : product.price);
      current.quotePrice = quote;
      current.messages.add(
        QuoteMessage(
          fromSeller: true,
          text: 'This is $maker. Ready on Tuesday. Pickup from $place. Quoted ${inr(quote)} each.',
          original: 'ഞാൻ $maker. ചൊവ്വാഴ്ച തയ്യാർ. $place നിന്ന് എടുക്കാമോ? വില ${inr(quote)}.',
        ),
      );
      _arrived(current, fromOther: !current.asSeller);
      notifyListeners();
    });
  }

  void acceptQuote(int productId) {
    final thread = threads[productId];
    if (thread == null || thread.quotePrice == null || thread.accepted) return;
    thread.accepted = true;
    notifyListeners();
  }

  CustomerOrder? orderFor(int productId) {
    for (final order in orders) {
      if (order.productId == productId) return order;
    }
    return null;
  }

  int quoteTotal(int productId) {
    final thread = threads[productId];
    if (thread == null || thread.quotePrice == null) return 0;
    return thread.quotePrice! * thread.qty;
  }

  /// Places the order for an accepted quote. Paying twice for the same quote
  /// returns the order already placed.
  CustomerOrder placeQuoteOrder(int productId, String pay) {
    final existing = orderFor(productId);
    if (existing != null) return existing;
    return _placeOrder(productId, pay);
  }

  /// Buy again: a new order with the same quantity and price as the last one.
  CustomerOrder reorder(int productId, String pay) => _placeOrder(productId, pay);

  /// Orders the buyer has placed, newest first.
  List<CustomerOrder> get buyerOrders => orders.where((order) => !listingIsMine(order.productId)).toList();

  CustomerOrder _placeOrder(int productId, String pay) {
    final thread = threads[productId]!;
    final product = productById(productId);
    final order = CustomerOrder(
      id: 'BMB${100000 + _random.nextInt(900000)}',
      productId: productId,
      items: [
        OrderLine(
          name: product.name,
          qty: thread.qty,
          artIndex: product.artIndex,
          photo: product.photo,
          asset: product.asset,
        ),
      ],
      total: thread.quotePrice! * thread.qty,
      pay: pay,
      status: 'Placed',
      date: shortDate(DateTime.now()),
      deliverTo: thread.deliverTo,
    );
    orders.insert(0, order);
    thread.messages.add(
      QuoteMessage(
        fromSeller: false,
        system: true,
        text: order.paid
            ? 'Payment received. ${inr(order.total)} by ${order.pay}. Order ${order.id} is placed, on the way to ${order.deliverTo}.'
            : 'Order ${order.id} placed. Pay ${inr(order.total)} in cash when it arrives at ${order.deliverTo}.',
      ),
    );
    _arrived(thread);
    notifyListeners();
    return order;
  }

  void setQuoteSide(int productId, bool asSeller) {
    final thread = threads[productId];
    if (thread == null || thread.asSeller == asSeller) return;
    thread.asSeller = asSeller;
    _arrived(thread);
    notifyListeners();
  }

  void sendQuote(int productId, String text, {bool flagged = false}) {
    final thread = threads[productId];
    if (thread == null) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    thread.messages.add(QuoteMessage(fromSeller: thread.asSeller, text: trimmed, flagged: flagged && thread.asSeller));
    _arrived(thread);
    notifyListeners();
  }

  void toggleQuoteOriginal(int productId, int index) {
    final thread = threads[productId];
    if (thread == null || index < 0 || index >= thread.messages.length) return;
    final message = thread.messages[index];
    if (message.original == null) return;
    message.showOriginal = !message.showOriginal;
    notifyListeners();
  }

  void reportQuote(int productId, int index) {
    final thread = threads[productId];
    if (thread == null || index < 0 || index >= thread.messages.length) return;
    thread.messages[index].reported = true;
    thread.grievance = true;
    notifyListeners();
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

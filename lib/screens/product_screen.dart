import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../screens/thread_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import '../widgets/person_avatar.dart';
import 'learn_screen.dart';
import 'payment_screen.dart';

const _gold = Color(0xFFE8A317);

String _makerOf(Product product) => product.maker.isNotEmpty ? product.maker : product.seller;

/// The course that teaches how this kind of product is made or grown.
Course? _courseFor(Product product) {
  final title = switch (product.category) {
    'Plants' => 'Grow a grove',
    'Poles' => 'Poles and treatment',
    _ => 'Craft and sell',
  };
  for (final course in courses) {
    if (course.title == title) return course;
  }
  return courses.isEmpty ? null : courses.first;
}

/// Same category first, then same settlement, never the product itself.
List<Product> _similarTo(Product product, List<Product> all) {
  final sameCategory = all.where((other) => other.id != product.id && other.category == product.category);
  final samePlace = all.where(
    (other) =>
        other.id != product.id &&
        other.category != product.category &&
        product.settlement.isNotEmpty &&
        other.settlement == product.settlement,
  );
  return [...sameCategory, ...samePlace].take(8).toList();
}

class ProductScreen extends StatelessWidget {
  const ProductScreen({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    final thread = state.threadFor(product.id);
    final order = state.orderFor(product.id);
    final awaitingPay = thread != null && thread.accepted && order == null;
    final course = _courseFor(product);
    final similar = _similarTo(product, state.products);
    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Back',
                    child: Pressable(
                      onTap: () => Navigator.pop(context),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: LoopIcon('back', size: 22, color: colors.ink),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text('Details', textAlign: TextAlign.center, style: BambooType.display(22, colors.ink)),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  _Photo(product: product),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.category,
                          style: BambooType.body(13, colors.muted, weight: FontWeight.w600),
                        ),
                      ),
                      _Rating(rating: product.rating),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(product.name, style: BambooType.display(26, colors.ink, height: 1.15)),
                  if (product.detailLine.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(product.detailLine, style: BambooType.body(16, colors.ink, weight: FontWeight.w600)),
                  ],
                  if (product.material.isNotEmpty) ...[const SizedBox(height: 12), ProductChips(product: product)],
                  if (_about(product).isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('About this piece', style: BambooType.display(18, colors.ink)),
                    const SizedBox(height: 6),
                    Text(_about(product), style: BambooType.body(15, colors.ink, height: 1.45)),
                  ],
                  const SizedBox(height: 18),
                  _MakerCard(product: product),
                  if (course != null) ...[const SizedBox(height: 12), _CourseLink(course: course)],
                  if (similar.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text('More like this', style: BambooType.display(18, colors.ink)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 196,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: similar.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) => _SimilarCard(product: similar[index]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: page,
                border: Border(top: BorderSide(color: colors.line)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Indicative price',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BambooType.body(13, colors.muted),
                          ),
                          Text(
                            inr(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BambooType.display(22, colors.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Pressable(
                      onTap: () {
                        if (order != null) {
                          openOrders(context);
                          return;
                        }
                        if (awaitingPay) {
                          Navigator.of(context).push(slideUp(PaymentScreen(productId: product.id)));
                          return;
                        }
                        askMaker(context, product);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(24)),
                        child: Text(
                          thread == null
                              ? 'Request quote'
                              : order != null
                              ? 'Track order'
                              : awaitingPay
                              ? 'Make payment'
                              : 'Open quote',
                          style: BambooType.body(15, Colors.white, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A short description built only from the facts we have on the listing.
  static String _about(Product product) {
    final parts = <String>[];
    final how = [
      if (product.making.isNotEmpty) product.making,
      if (product.material.isNotEmpty) 'from ${product.material.toLowerCase()}',
    ].join(' ');
    if (how.isNotEmpty) parts.add(how);
    if (product.maker.isNotEmpty) parts.add('by ${product.maker}');
    if (product.origin.isNotEmpty) parts.add('in ${product.origin}');
    if (parts.isEmpty) return '';
    var line = parts.join(' ');
    line = line[0].toUpperCase() + line.substring(1);
    if (product.settlement.isNotEmpty && product.settlement != product.origin) {
      line = '$line, part of the ${product.settlement} bamboo settlement';
    }
    return '$line.';
  }
}

/// The main photo. It flies in from the market grid via the shared Hero tag.
class _Photo extends StatelessWidget {
  const _Photo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'product-${product.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: 1,
          child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      label: 'Rated ${ratingText(rating)} out of 5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LoopIcon('star', size: 15, color: _gold, filled: true),
            const SizedBox(width: 4),
            Text(ratingText(rating), style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// Who made it: avatar, where they work, their rating across listings, and
/// quick ways to message them or browse their settlement.
class _MakerCard extends StatelessWidget {
  const _MakerCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final maker = _makerOf(product);
    final theirs = state.products.where((other) => _makerOf(other) == maker).toList();
    final rating = theirs.isEmpty
        ? product.rating
        : theirs.map((other) => other.rating).reduce((a, b) => a + b) / theirs.length;
    final place = [
      if (product.origin.isNotEmpty) product.origin,
      if (product.settlement.isNotEmpty && product.settlement != product.origin) product.settlement,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PersonAvatar(name: maker, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Made by', style: BambooType.body(13, colors.muted)),
                    Text(
                      maker,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.body(16, colors.ink, weight: FontWeight.w700),
                    ),
                    if (place.isNotEmpty)
                      Text(
                        place,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(13, colors.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(
                icon: const LoopIcon('star', size: 14, color: _gold, filled: true),
                label: ratingText(double.parse(rating.toStringAsFixed(1))),
                semantics: 'Average rating ${rating.toStringAsFixed(1)}',
              ),
              const SizedBox(width: 16),
              _Stat(
                icon: LoopIcon('box', size: 14, color: colors.green),
                label: '${theirs.length} ${theirs.length == 1 ? 'item' : 'items'}',
                semantics: '${theirs.length} items listed',
              ),
              if (product.making.isNotEmpty) ...[
                const SizedBox(width: 16),
                Flexible(
                  child: _Stat(
                    icon: LoopIcon('sprout', size: 14, color: colors.green),
                    label: product.making,
                    semantics: product.making,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlineAction(icon: 'comment', label: 'Message', onTap: () => askMaker(context, product)),
              ),
              if (product.settlement.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlineAction(
                    icon: 'home',
                    label: product.settlement,
                    semantics: 'Browse ${product.settlement} settlement',
                    onTap: () {
                      state.setSettlement(product.settlement);
                      state.setTab(AppTab.market);
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.semantics});

  final Widget icon;
  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      label: semantics,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BambooType.body(13, colors.ink, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Link to the Learn course that teaches the craft behind this product.
class _CourseLink extends StatelessWidget {
  const _CourseLink({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      button: true,
      label: 'Learn the craft: ${course.title}, ${course.level}',
      child: ExcludeSemantics(
        child: Pressable(
          onTap: () => Navigator.of(context).push(slideIn(CourseScreen(course: course))),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(12)),
                  child: Text(course.emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Learn the craft', style: BambooType.body(13, colors.green, weight: FontWeight.w700)),
                      Text(
                        course.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(15, colors.ink, weight: FontWeight.w700),
                      ),
                      Text(
                        '${course.level} · ${course.lessonIndexes.length} '
                        '${course.lessonIndexes.length == 1 ? 'lesson' : 'lessons'}',
                        style: BambooType.body(13, colors.muted),
                      ),
                    ],
                  ),
                ),
                LoopIcon('chevron', size: 18, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SimilarCard extends StatelessWidget {
  const _SimilarCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      button: true,
      label: '${product.name}, ${inr(product.price)}',
      child: ExcludeSemantics(
        child: Pressable(
          onTap: () => openProduct(context, product),
          child: SizedBox(
            width: 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 140,
                    height: 130,
                    child: Hero(
                      tag: 'product-${product.id}',
                      child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        inr(product.price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(13, colors.ink),
                      ),
                    ),
                    const LoopIcon('star', size: 12, color: _gold, filled: true),
                    const SizedBox(width: 2),
                    Text(ratingText(product.rating), style: BambooType.body(13, colors.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductChips extends StatelessWidget {
  const ProductChips({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _FactChip(label: product.material),
        if (product.making.isNotEmpty) _FactChip(label: product.making),
      ],
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.line),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BambooType.body(12, colors.ink, weight: FontWeight.w600),
      ),
    );
  }
}

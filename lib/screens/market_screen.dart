import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import 'sheets.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final products = state.visibleProducts;
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    return ColoredBox(
      color: page,
      child: Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, products.isEmpty ? pageBottomGap : 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  PageHeader(
                    eyebrow: 'Marketplace',
                    title: 'Bamboo market',
                    actions: [
                      CircleButton(
                        key: const Key('market-cart'),
                        semanticLabel: 'Cart',
                        badge: state.cartCount,
                        onTap: () => openCart(context),
                        icon: LoopIcon('cart', size: 20, color: colors.ink),
                      ),
                      CircleButton(
                        semanticLabel: 'Profile',
                        onTap: () => openProfile(context),
                        icon: LoopIcon('user', size: 22, color: colors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SearchBarButton(hint: 'Search products', onTap: () => openSearch(context)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 80,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      children: [
                        for (final category in ['All', ...categories])
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _CategoryTile(
                              label: category,
                              image: categoryImage[category]!,
                              selected: state.category == category,
                              onTap: () => state.setCategory(category),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    products.length == 1 ? '1 listing' : '${products.length} listings',
                    style: BambooType.body(13, colors.muted),
                  ),
                  if (products.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Text(
                        'Nothing in this category yet.',
                        textAlign: TextAlign.center,
                        style: BambooType.body(14, colors.muted),
                      ),
                    ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            if (products.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, pageBottomGap),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 236,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ProductCard(product: products[index]),
                    childCount: products.length,
                  ),
                ),
              ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 108,
          child: Pressable(
            onTap: () => openSell(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: colors.lime,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(color: colors.lime.withValues(alpha: 0.95), blurRadius: 18, offset: const Offset(0, 6)),
                  const BoxShadow(color: Color(0x592E8B57), blurRadius: 10, offset: Offset(0, 3)),
                ],
              ),
              child: Text('Sell', style: BambooType.body(16, colors.dark, weight: FontWeight.w700)),
            ),
          ),
        ),
      ],
      ),
    );
  }
}

List<BoxShadow> _marketShadow(BuildContext context) {
  final color = Theme.of(context).brightness == Brightness.dark ? const Color(0x80000000) : const Color(0x2E12261A);
  return [BoxShadow(color: color, blurRadius: 16, offset: const Offset(0, 8))];
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.image, required this.selected, required this.onTap});

  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final foreground = selected ? colors.green : colors.ink;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 68,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? colors.green : colors.line, width: selected ? 2 : 1),
          boxShadow: _marketShadow(context),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32,
              width: 56,
              child: Image.asset(image, fit: BoxFit.contain),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BambooType.body(11, foreground, weight: FontWeight.w600, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.line),
        boxShadow: _marketShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArtOrPhoto(seed: product.artIndex, photo: product.photo),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(12)),
                      child: Text(product.category, style: BambooType.body(11, colors.ink, weight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BambooType.body(14, colors.ink, weight: FontWeight.w700, height: 1.2),
                ),
                const SizedBox(height: 2),
                Text(
                  'by ${product.seller}, ★ ${ratingText(product.rating)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BambooType.body(12, colors.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        inr(product.price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(15, colors.green, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 5,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: ProductCartControl(productId: product.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

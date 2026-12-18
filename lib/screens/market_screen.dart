import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/app_header.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final listed = state.visibleProducts;
    final products = [
      ...listed.where((product) => product.asset != null && product.asset!.isNotEmpty),
      ...listed.where((product) => product.asset == null || product.asset!.isEmpty),
    ];
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    return ColoredBox(
      color: page,
      child: Stack(
        children: [
          NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis != Axis.vertical) return false;
              if (notification.direction == ScrollDirection.reverse) {
                state.setMarketNavVisible(false);
              } else if (notification.direction == ScrollDirection.forward) {
                state.setMarketNavVisible(true);
              }
              return false;
            },
            child: PullToRefresh(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, products.isEmpty ? pageBottomGap : 0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const AppHeader(eyebrow: 'Marketplace', title: 'Bamboo market'),
                        const SizedBox(height: 12),
                        SearchBarButton(hint: 'Search products', onTap: () => openSearch(context)),
                        const SizedBox(height: 14),
                        _OfferStrip(products: state.products),
                        if (state.settlement.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Pressable(
                              onTap: () => state.setSettlement(''),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: colors.card,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: colors.green),
                                ),
                                child: Text(
                                  state.settlement,
                                  style: BambooType.body(13, colors.ink, weight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Categories',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.display(18, colors.ink),
                              ),
                            ),
                            Pressable(
                              onTap: () => state.setCategory('All'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                child: Text(
                                  'See all',
                                  style: BambooType.body(14, colors.green, weight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 78,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            children: [
                              for (final category in ['All', ...categories])
                                Padding(
                                  padding: const EdgeInsets.only(right: 14),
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
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'New arrivals',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.display(18, colors.ink),
                              ),
                            ),
                            Pressable(
                              onTap: () => state.setCategory('All'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                child: Text(
                                  'See all',
                                  style: BambooType.body(14, colors.green, weight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (products.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: EmptyState(
                              icon: 'shop',
                              title: 'Nothing here yet',
                              message: state.settlement.isNotEmpty
                                  ? 'No ${state.category.toLowerCase()} from ${state.settlement} yet.'
                                  : 'No ${state.category.toLowerCase()} for sale yet.',
                              action: 'Show everything',
                              onAction: () => state.setCategory('All'),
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
                          mainAxisExtent: 224,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ProductCard(product: products[index]),
                          childCount: products.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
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

class _OfferStrip extends StatefulWidget {
  const _OfferStrip({required this.products});

  final List<Product> products;

  @override
  State<_OfferStrip> createState() => _OfferStripState();
}

class _OfferStripState extends State<_OfferStrip> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Product? _named(String name) {
    for (final product in widget.products) {
      if (product.name == name) return product;
    }
    return widget.products.isEmpty ? null : widget.products.first;
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final offers = [
      (_named('Window curtain'), 'Curtains from Kottoor', const Color(0xFFF4EBE4)),
      (_named('Lamp shade'), 'Lamps from Ambalathinkara', const Color(0xFFE6DDD6)),
      (_named('Visari'), 'Hand fans from Vithura', const Color(0xFFEFEAE4)),
    ].where((offer) => offer.$1 != null).toList();
    if (offers.isEmpty) return const SizedBox.shrink();
    // 132 fits default text; the label, two-line title and button need room
    // to grow when the system text size is larger.
    final tall = 132 + 80 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 2.0);
    return Column(
      children: [
        SizedBox(
          height: tall,
          child: PageView.builder(
            controller: _pages,
            itemCount: offers.length,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) {
              final product = offers[index].$1!;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: offers[index].$3, borderRadius: BorderRadius.circular(22)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Handmade', style: BambooType.body(13, colors.green, weight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(
                                offers[index].$2,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BambooType.display(18, colors.dark, height: 1.15),
                              ),
                              const Spacer(),
                              Pressable(
                                onTap: () => openProduct(context, product),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Shop',
                                    style: BambooType.body(13, Colors.white, weight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(22)),
                        child: SizedBox(
                          width: 120,
                          height: tall,
                          child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < offers.length; i++)
              Container(
                width: i == _index ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _index ? colors.green : colors.line,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        ),
      ],
    );
  }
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
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? colors.green : colors.line, width: selected ? 2 : 1),
              ),
              child: LoadingImage(asset: image, fit: BoxFit.contain),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BambooType.body(12, foreground, weight: FontWeight.w600, height: 1.1),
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
    return Pressable(
      onTap: () => openProduct(context, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 148,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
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
            style: BambooType.body(14, colors.ink, weight: FontWeight.w700, height: 1.15),
          ),
          if (product.detailLine.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              product.detailLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BambooType.body(13, colors.muted, height: 1.15),
            ),
          ],
          const SizedBox(height: 4),
          Text(inr(product.price), style: BambooType.body(15, colors.ink, weight: FontWeight.w700, height: 1.1)),
        ],
      ),
    );
  }
}

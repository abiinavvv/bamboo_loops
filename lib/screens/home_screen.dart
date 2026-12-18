import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, pageBottomGap),
      children: [
        AppHeader(eyebrow: 'Namaste, ${state.name}', title: 'Bamboo Loops'),
        const SizedBox(height: 14),
        _HeroCard(index: state.heroIndex),
        const SizedBox(height: 18),
        Text('From the settlements', style: BambooType.display(18, colors.ink)),
        const SizedBox(height: 10),
        SizedBox(
          // 204 fits default text; the two text lines below the photo need
          // about 58px more per 100% of extra text size.
          height: 204 + 58 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 2.0),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: settlements.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) => _SettlementCard(place: settlements[index]),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: hubTiles.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 204,
          ),
          itemBuilder: (context, index) => _HubCard(tile: hubTiles[index]),
        ),
      ],
    );
  }
}

class _SettlementCard extends StatelessWidget {
  const _SettlementCard({required this.place});

  final Settlement place;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: () => AppScope.of(context).openSettlement(place.name),
      child: SizedBox(
        width: 168,
        child: Align(
          alignment: Alignment.topCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                  child: LoadingImage(asset: place.image, height: 96, width: 168),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        place.line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(13, colors.muted, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({required this.tile});

  final HubTile tile;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: () => openTarget(context, tile.id),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: colors.line),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0x80000000)
                  : const Color(0x2E12261A),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              child: ColoredBox(
                color: tile.background,
                child: SizedBox(
                  height: 104,
                  child: Center(child: LoopIcon(tile.icon, size: 72, color: tile.accent)),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tile.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.display(16, colors.ink, height: 1.05),
                    ),
                    Text(
                      tile.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.body(13, colors.muted, height: 1.15),
                    ),
                    const Spacer(),
                    Text(
                      _countLine(state),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.body(13, colors.green, weight: FontWeight.w600, height: 1.1),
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

  String _countLine(AppState state) {
    if (tile.id == 'market') {
      final count = state.products.length;
      return '$count ${count == 1 ? 'listing' : 'listings'}';
    }
    final count = sectionById(tile.id).items.length;
    final label = switch (tile.id) {
      'training' => count == 1 ? 'course' : 'courses',
      'tools' => count == 1 ? 'tool' : 'tools',
      'resources' => count == 1 ? 'guide' : 'guides',
      'producers' => count == 1 ? 'producer' : 'producers',
      'events' => count == 1 ? 'event' : 'events',
      _ => count == 1 ? 'item' : 'items',
    };
    return '$count $label';
  }
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({required this.index});

  final int index;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  late final PageController _pages;
  var _following = false;

  @override
  void initState() {
    super.initState();
    _pages = PageController(initialPage: widget.index);
  }

  @override
  void didUpdateWidget(covariant _HeroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index || !_pages.hasClients) return;
    final shown = _pages.page?.round();
    if (shown == widget.index) return;
    _following = true;
    _pages
        .animateToPage(widget.index, duration: const Duration(milliseconds: 450), curve: enterCurve)
        .whenComplete(() => _following = false);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 172,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: heroSlides.length,
              onPageChanged: (index) {
                if (_following) return;
                AppScope.of(context).setHero(index);
              },
              itemBuilder: (context, index) {
                final slide = heroSlides[index];
                return Pressable(
                  onTap: () => openTarget(context, slide.target),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      BambooArt(seed: slide.art),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [Color(0xED08281B), Color(0x4D08281B)]),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 86, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slide.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: BambooType.display(22, Colors.white, height: 1.05),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              slide.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: BambooType.body(13, const Color(0xD9FFFFFF), height: 1.2),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 8,
                        bottom: -6,
                        child: Text(slide.emoji, style: const TextStyle(fontSize: 72, height: 1)),
                      ),
                      Positioned(
                        left: 18,
                        bottom: 12,
                        child: Row(
                          children: [
                            for (var i = 0; i < heroSlides.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(right: 5),
                                width: i == widget.index ? 20 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: i == widget.index
                                      ? const Color(0xFFB6E36B)
                                      : Colors.white.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Semantics(
                button: true,
                label: 'Next',
                child: Pressable(
                  onTap: AppScope.of(context).nextHero,
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), shape: BoxShape.circle),
                    child: const LoopIcon('chevron', size: 20, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

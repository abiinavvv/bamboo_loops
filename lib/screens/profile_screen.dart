import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import 'market_screen.dart';
import 'sheets.dart';

List<BoxShadow> _profileShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: dark ? const Color(0x80000000) : const Color(0x2E12261A),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final posts = state.myPosts;
    final listings = state.myListings;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final page = dark ? colors.bg : Colors.white;
    return Scaffold(
      backgroundColor: page,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Row(
              children: [
                CircleButton(
                  key: const Key('profile-back'),
                  semanticLabel: 'Back',
                  onTap: () => Navigator.pop(context),
                  icon: LoopIcon('back', size: 22, color: colors.ink),
                ),
                Expanded(
                  child: Text('Profile', textAlign: TextAlign.center, style: BambooType.display(22, colors.ink)),
                ),
                const SizedBox(width: 44),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colors.line),
                boxShadow: _profileShadow(context),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1F6B43), Color(0xFF0F3D2A)],
                      ),
                    ),
                    child: Column(
                      children: [
                        Avatar(letter: initialOf(state.name), color: const Color(0xFF46B36E), size: 88),
                        const SizedBox(height: 12),
                        Text(state.name, textAlign: TextAlign.center, style: BambooType.display(26, Colors.white)),
                        const SizedBox(height: 4),
                        Text(
                          state.bio,
                          textAlign: TextAlign.center,
                          style: BambooType.body(14, const Color(0xFFD7EBD4)),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _Stat(value: '${state.myPostCount}', label: 'Posts'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Stat(value: '${state.myListingCount}', label: 'Listings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _Stat(
                                value: '${state.enquiries.length}',
                                label: 'Enquiries',
                                onTap: () => openOrders(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Stat(
                                value: '${state.sellerQuotes.length}',
                                label: 'Quotes',
                                onTap: () => openOrders(context, selling: true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        AppButton(label: 'Edit profile', onTap: () => openEditProfile(context)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ActionTile(
              icon: 'send',
              title: 'Your orders',
              subtitle: state.enquiries.isEmpty
                  ? 'Orders and quote requests'
                  : '${state.buyerOrders.length} ordered, ${state.enquiries.length} enquiries',
              onTap: () => openOrders(context),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: 'comment',
              title: 'Quotes',
              subtitle: state.sellerQuotes.isEmpty
                  ? 'Requests on listings you sell'
                  : '${state.sellerQuotes.length} on your listings',
              onTap: () => openOrders(context, selling: true),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: 'gear',
              title: 'Appearance',
              subtitle: dark ? 'Dark mode' : 'Light mode',
              onTap: () => state.toggleTheme(Theme.of(context).brightness),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.line),
                      boxShadow: _profileShadow(context),
                    ),
                    child: Row(
                      children: [
                        _Segment(label: 'Posts', selected: state.profileTab == 0, onTap: () => state.setProfileTab(0)),
                        _Segment(
                          label: 'Listings',
                          selected: state.profileTab == 1,
                          onTap: () => state.setProfileTab(1),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.profileTab == 0) ...[
                  const SizedBox(width: 10),
                  Pressable(
                    onTap: () => openNewPost(context),
                    child: Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.green,
                        shape: BoxShape.circle,
                        boxShadow: _profileShadow(context),
                      ),
                      child: const LoopIcon('plus', size: 24, color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (state.profileTab == 0)
              posts.isEmpty
                  ? EmptyState(
                      icon: 'image',
                      title: 'No posts yet',
                      message: 'Share a photo of something you grew, made or found.',
                      action: 'Share a post',
                      onAction: () => openNewPost(context),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: posts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                      ),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return Pressable(
                          onTap: () => openPostPreview(context, post),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ArtOrPhoto(seed: post.artIndex, photo: post.photo),
                                Positioned(
                                  left: 5,
                                  bottom: 4,
                                  child: Row(
                                    children: [
                                      const LoopIcon('heart', size: 13, color: Colors.white, filled: true),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${post.likes}',
                                        style: BambooType.body(12, Colors.white, weight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
            else
              listings.isEmpty
                  ? EmptyState(
                      icon: 'shop',
                      title: 'Nothing for sale yet',
                      message: 'List something you made and buyers can find it in the market.',
                      action: 'Sell something',
                      onAction: () => openSell(context),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listings.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 224,
                      ),
                      itemBuilder: (context, index) => ProductCard(product: listings[index]),
                    ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.onTap});

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final tile = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(value, style: BambooType.display(20, colors.green, weight: FontWeight.w800)),
          Text(label, style: BambooType.body(13, colors.muted)),
        ],
      ),
    );
    if (onTap == null) return tile;
    return Pressable(onTap: onTap, child: tile);
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.line),
          boxShadow: _profileShadow(context),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: colors.green, shape: BoxShape.circle),
              child: LoopIcon(icon, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                  Text(subtitle, style: BambooType.body(13, colors.muted)),
                ],
              ),
            ),
            Transform.flip(flipX: true, child: LoopIcon('back', size: 18, color: colors.muted)),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.dark : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: BambooType.body(14, selected ? const Color(0xFFE9F8D4) : colors.muted, weight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

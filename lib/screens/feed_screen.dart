import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import 'sheets.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final page = Theme.of(context).brightness == Brightness.dark ? colors.bg : Colors.white;
    return ColoredBox(
      color: page,
      child: Stack(
        children: [
          PullToRefresh(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, pageBottomGap),
              children: [
                const AppHeader(eyebrow: 'Share and discover', title: 'Community'),
                const SizedBox(height: 12),
                SearchBarButton(onTap: () => openSearch(context)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 92,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _Story(
                        label: 'Your story',
                        onTap: () => openNewPost(context),
                        child: Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.green, width: 2),
                            color: colors.card,
                          ),
                          child: LoopIcon('plus', size: 26, color: colors.green),
                        ),
                      ),
                      for (final user in groveUsers)
                        _Story(
                          label: user.handle,
                          onTap: () => openSearch(context, query: user.handle),
                          child: Container(
                            width: 64,
                            height: 64,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(colors: [user.color, const Color(0xFFF7C948), user.color]),
                            ),
                            child: Avatar(letter: initialOf(user.handle), color: user.color, size: 58),
                          ),
                        ),
                    ],
                  ),
                ),
                Pressable(
                  onTap: () => openNewPost(context),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(22),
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
                    child: Row(
                      children: [
                        Avatar(letter: initialOf(state.name), color: const Color(0xFF46B36E)),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Share your bamboo moment...', style: BambooType.body(15, colors.muted))),
                        LoopIcon('plus', size: 22, color: colors.green),
                      ],
                    ),
                  ),
                ),
                for (final post in state.posts) ...[PostCard(post: post), const SizedBox(height: 18)],
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 108,
            child: Semantics(
              button: true,
              label: 'New post',
              child: Pressable(
                onTap: () => openNewPost(context),
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.lime,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(color: colors.lime.withValues(alpha: 0.95), blurRadius: 18, offset: const Offset(0, 6)),
                      const BoxShadow(color: Color(0x592E8B57), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: LoopIcon('plus', size: 28, color: colors.dark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({required this.label, required this.onTap, required this.child});

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 66,
          child: Column(
            children: [
              child,
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BambooType.body(12, BambooColors.of(context).muted, height: 1.1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PostCard extends StatefulWidget {
  const PostCard({required this.post, super.key});

  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  int _burst = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final post = widget.post;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(26), boxShadow: colors.shadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Avatar(letter: initialOf(post.user), color: post.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.user,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(15, colors.ink, weight: FontWeight.w700),
                      ),
                      Text(
                        '${post.loc}, ${post.time}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BambooType.body(13, colors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onDoubleTap: () {
              state.likeFromDoubleTap(post);
              setState(() => _burst++);
            },
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArtOrPhoto(seed: post.artIndex, photo: post.photo),
                  if (_burst > 0)
                    IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_burst),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 800),
                        builder: (context, value, child) {
                          final opacity = value < 0.3 ? value / 0.3 : 1 - ((value - 0.3) / 0.7);
                          return Opacity(
                            opacity: opacity.clamp(0, 1),
                            child: Transform.scale(scale: 0.3 + value * 0.9, child: child),
                          );
                        },
                        child: const Center(child: LoopIcon('heart', size: 96, color: Colors.white, filled: true)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Row(
              children: [
                _Action(
                  icon: 'heart',
                  color: post.liked ? const Color(0xFFE5484D) : colors.ink,
                  filled: post.liked,
                  onTap: () => state.toggleLike(post),
                ),
                _Action(icon: 'comment', color: colors.ink, onTap: () => openComments(context, post)),
                _Action(icon: 'share', color: colors.ink, onTap: () => _share(context, post)),
                const Spacer(),
                _Action(
                  icon: 'bm',
                  color: post.saved ? colors.green : colors.ink,
                  filled: post.saved,
                  onTap: () {
                    state.toggleSave(post);
                    showToast(context, post.saved ? 'Saved to your collection' : 'Removed from saved');
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${grouped(post.likes)} likes', style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: post.user,
                        style: BambooType.body(14, colors.ink, weight: FontWeight.w700),
                      ),
                      TextSpan(text: ' ${post.caption} ', style: BambooType.body(14, colors.ink)),
                      if (post.tags.isNotEmpty) TextSpan(text: post.tags, style: BambooType.body(14, colors.green)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Pressable(
                  onTap: () => openComments(context, post),
                  child: Text('View all ${post.comments.length} comments', style: BambooType.body(13, colors.muted)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _share(BuildContext context, Post post) async {
    final text = '${post.user}: ${post.caption}';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'Bamboo Loops'));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showToast(context, 'Link copied to clipboard');
    }
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.color, required this.onTap, this.filled = false});

  final String icon;
  final Color color;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: LoopIcon(icon, size: 26, color: color, filled: filled),
      ),
    );
  }
}

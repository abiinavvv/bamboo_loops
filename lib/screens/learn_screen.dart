import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../navigation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';

List<BoxShadow> _learnShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(
      color: dark ? const Color(0x80000000) : const Color(0x2E12261A),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
}

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final read = state.readLessons.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, pageBottomGap),
      children: [
        PageHeader(
          eyebrow: 'Bamboo academy',
          title: 'Learn',
          actions: [
            CircleButton(
              semanticLabel: 'Theme',
              onTap: () => state.toggleTheme(Theme.of(context).brightness),
              icon: Text('◐', style: TextStyle(fontSize: 18, color: colors.ink)),
            ),
            CircleButton(
              semanticLabel: 'Profile',
              onTap: () => openProfile(context),
              icon: LoopIcon('user', size: 22, color: colors.ink),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: _learnShadow(context),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F3D2A), Color(0xFF2E8B57)],
            ),
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Grow your bamboo\nknow-how',
                    style: BambooType.display(24, const Color(0xFFEAF8D8)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$read of ${lessons.length} lessons read',
                    style: BambooType.body(14, const Color(0xD9EAF8D8)),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      key: const Key('lesson-progress'),
                      height: 8,
                      width: MediaQuery.sizeOf(context).width * 0.5,
                      child: Stack(
                        children: [
                          const ColoredBox(color: Color(0x33FFFFFF), child: SizedBox.expand()),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: lessons.isEmpty ? 0 : read / lessons.length,
                              heightFactor: 1,
                              child: const ColoredBox(key: Key('lesson-progress-fill'), color: Color(0xFFB6E36B)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Positioned(right: 0, bottom: 0, child: _Stalks()),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 6),
            itemCount: facts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final fact = facts[index];
              return Container(
                width: 148,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.line),
                  boxShadow: _learnShadow(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fact[0],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.display(18, colors.green, weight: FontWeight.w800, height: 1.05),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fact[1],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BambooType.body(12, colors.muted, height: 1.15),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < lessons.length; i++) _LessonTile(index: i, lesson: lessons[i]),
      ],
    );
  }
}

class _Stalks extends StatelessWidget {
  const _Stalks();

  @override
  Widget build(BuildContext context) {
    const heights = [48.0, 72.0, 56.0, 88.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < heights.length; i++)
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 900 + i * 180),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Align(
                alignment: Alignment.bottomCenter,
                heightFactor: value,
                child: child,
              ),
              child: Container(
                width: 14,
                height: heights[i],
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF7BCF6A), Color(0xFF2A7A4A)],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LessonTile extends StatefulWidget {
  const _LessonTile({required this.index, required this.lesson});

  final int index;
  final Lesson lesson;

  @override
  State<_LessonTile> createState() => _LessonTileState();
}

class _LessonTileState extends State<_LessonTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final read = AppScope.of(context).readLessons.contains(widget.index);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.line),
        boxShadow: _learnShadow(context),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          children: [
            Pressable(
              onTap: () {
                setState(() => _open = !_open);
                AppScope.of(context).markRead(widget.index);
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors.bg, borderRadius: BorderRadius.circular(16)),
                      child: Text(widget.lesson.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.lesson.title, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                          Text('${widget.lesson.length} read', style: BambooType.body(12, colors.muted)),
                          if (read)
                            Text('Read', style: BambooType.body(12, colors.green, weight: FontWeight.w700, height: 1.2)),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Text('›', style: TextStyle(fontSize: 22, height: 1, color: colors.muted)),
                    ),
                  ],
                ),
              ),
            ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(widget.lesson.body, style: BambooType.body(14, colors.muted)),
            ),
            crossFadeState: _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
          ],
        ),
      ),
    );
  }
}

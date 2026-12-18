import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'loop_icon.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(33),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.nav,
                  borderRadius: BorderRadius.circular(33),
                  border: Border.all(color: colors.line),
                  boxShadow: [BoxShadow(color: const Color(0x400A3219), blurRadius: 36, offset: const Offset(0, 14))],
                ),
                child: SizedBox(
                  height: 66,
                  child: Row(
                    children: [
                      _item(context, state, AppTab.home, 'home', 'Home'),
                      _item(context, state, AppTab.feed, 'plus', 'Post'),
                      _item(context, state, AppTab.market, 'shop', 'Market'),
                      _item(context, state, AppTab.learn, 'book', 'Learn'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        _AiFab(selected: state.tab == AppTab.assistant, onTap: () => state.setTab(AppTab.assistant)),
      ],
    );
  }

  Widget _item(BuildContext context, AppState state, AppTab tab, String icon, String label) {
    final colors = BambooColors.of(context);
    final selected = state.tab == tab;
    final color = selected ? colors.green : colors.muted;
    return Expanded(
      child: Pressable(
        onTap: () {
          if (tab == AppTab.market) state.setSettlement('');
          state.setTab(tab);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              child: Transform.translate(
                offset: Offset(0, selected ? -2 : 0),
                child: LoopIcon(icon, size: 22, color: color),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: BambooType.body(12, color, weight: selected ? FontWeight.w700 : FontWeight.w500, height: 1.1),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: selected ? 22 : 0),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              builder: (context, value, _) {
                return Container(
                  margin: const EdgeInsets.only(top: 3),
                  width: value < 0 ? 0 : value,
                  height: 4,
                  decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(2)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AiFab extends StatelessWidget {
  const _AiFab({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'AI',
      child: Pressable(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.08 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF46B36E), Color(0xFF0F3D2A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2E8B57).withValues(alpha: 0.55),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Center(child: LoopIcon('spark', size: 28, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

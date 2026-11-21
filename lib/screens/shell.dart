import 'dart:async';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'feed_screen.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'market_screen.dart';
import 'splash_screen.dart';

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      reverseDuration: Duration.zero,
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      layoutBuilder: (currentChild, _) => currentChild ?? const SizedBox.shrink(),
      transitionBuilder: (child, animation) => _RiseIn(animation: animation, child: child),
      child: state.started
          ? const Shell(key: ValueKey('app'))
          : SplashScreen(key: const ValueKey('splash'), onDone: state.finishSplash),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  Timer? _heroTimer;
  AppState? _state;
  var _routeCovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.of(context);
    final route = ModalRoute.of(context);
    _routeCovered = route != null && !route.isCurrent;
  }

  @override
  void initState() {
    super.initState();
    _heroTimer = Timer.periodic(const Duration(milliseconds: 4500), (_) {
      final state = _state;
      if (!mounted || state == null || _routeCovered) return;
      if (state.tab != AppTab.home) return;
      state.nextHero();
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final page = switch (state.tab) {
      AppTab.feed => const FeedScreen(),
      AppTab.market => const MarketScreen(),
      AppTab.home => const HomeScreen(),
      AppTab.learn => const LearnScreen(),
      AppTab.assistant => const ChatScreen(),
    };
    return Scaffold(
      backgroundColor: BambooColors.of(context).bg,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                reverseDuration: Duration.zero,
                switchInCurve: Curves.linear,
                switchOutCurve: Curves.linear,
                layoutBuilder: (currentChild, _) => currentChild ?? const SizedBox.shrink(),
                transitionBuilder: (child, animation) => _RiseIn(animation: animation, child: child),
                child: KeyedSubtree(key: ValueKey(state.tab), child: page),
              ),
            ),
            if (state.tab != AppTab.assistant)
              const Positioned(left: 14, right: 14, bottom: 12, child: BottomNav()),
          ],
        ),
      ),
    );
  }
}

class _RiseIn extends AnimatedWidget {
  const _RiseIn({required Animation<double> animation, required this.child}) : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    final progress = animation.status == AnimationStatus.reverse ? 1.0 : animation.value;
    final curved = enterCurve.transform(progress.clamp(0.0, 1.0));
    return FractionalTranslation(
      translation: Offset(0, 1 - curved),
      child: child,
    );
  }
}

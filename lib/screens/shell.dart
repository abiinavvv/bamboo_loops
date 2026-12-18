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
import 'thread_screen.dart';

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
    final state = AppScope.of(context);
    if (!identical(state, _state)) {
      _state?.messagePing.removeListener(_onMessagePing);
      state.messagePing.addListener(_onMessagePing);
    }
    _state = state;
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

  /// A maker replied in a chat that is not on screen: drop a banner over
  /// whatever page is open.
  void _onMessagePing() {
    final ping = _state?.messagePing.value;
    if (ping == null || !mounted) return;
    showMessageBanner(context, ping.productId);
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _state?.messagePing.removeListener(_onMessagePing);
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
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: IgnorePointer(
                  ignoring: state.tab == AppTab.market && !state.marketNavVisible,
                  child: AnimatedSlide(
                    offset: state.tab == AppTab.market && !state.marketNavVisible ? const Offset(0, 2.2) : Offset.zero,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOut,
                    child: const BottomNav(),
                  ),
                ),
              ),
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
    return FractionalTranslation(translation: Offset(0, 1 - curved), child: child);
  }
}

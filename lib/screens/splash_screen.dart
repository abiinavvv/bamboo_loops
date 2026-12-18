import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/common.dart';
import '../widgets/painters.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _spin;
  Timer? _welcomeTimer;
  bool _welcome = false;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
    _welcomeTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _welcome = true);
    });
  }

  @override
  void dispose() {
    _welcomeTimer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _leave() => widget.onDone();

  TextStyle _engine(
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      inherit: false,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedOpacity(
                opacity: _welcome ? 1 : 0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: _welcome ? Offset.zero : const Offset(0, 0.35),
                  duration: const Duration(milliseconds: 900),
                  curve: enterCurve,
                  child: Column(
                    children: [
                      // Already 36px: let it grow only a little with large system text.
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.1,
                        child: Text(
                          'Bamboo Loops',
                          textAlign: TextAlign.center,
                          style: _engine(36, const Color(0xFF12261A), weight: FontWeight.w700, height: 1),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'by SoLVE',
                        textAlign: TextAlign.center,
                        style: _engine(13, const Color(0xFF2E8B57), weight: FontWeight.w500, letterSpacing: 3),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: Center(child: _mark())),
              AnimatedSlide(
                offset: _welcome ? Offset.zero : const Offset(0, 1.2),
                duration: const Duration(milliseconds: 900),
                curve: enterCurve,
                child: AnimatedOpacity(
                  opacity: _welcome ? 1 : 0,
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOut,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.1,
                        child: Text(
                          'Buy, sell, learn and grow\nwith bamboo.',
                          style: _engine(32, const Color(0xFF12261A), weight: FontWeight.w700, height: 1.1),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Marketplace, training, tools, producers and events, all in one place.',
                        style: _engine(15, const Color(0xFF667A6B)),
                      ),
                      const SizedBox(height: 18),
                      Pressable(
                        key: const Key('get-started'),
                        onTap: _leave,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E8B57),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Text(
                            'Get started',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _engine(16, Colors.white, weight: FontWeight.w700),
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
      ),
    );
  }

  Widget _mark() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(220.0, math.min(constraints.maxWidth, constraints.maxHeight));
        return ClipOval(
          child: ColoredBox(
            color: const Color(0xFFF1F5E9),
            child: SizedBox(
              width: side,
              height: side,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: side * 0.08,
                    // The mark shrinks when large text needs the room; the
                    // stalks keep their width, so scale them down with it.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _GrowingStalk(height: side * 0.38, delay: const Duration(milliseconds: 200)),
                          SizedBox(width: side * 0.06),
                          _GrowingStalk(height: side * 0.56, delay: Duration.zero),
                          SizedBox(width: side * 0.06),
                          _GrowingStalk(height: side * 0.44, delay: const Duration(milliseconds: 400)),
                        ],
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _spin,
                      builder: (context, _) => _ring(side * 0.86, _spin.value, false, const Color(0x662E8B57)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ring(double size, double turns, bool reverse, Color color) {
    return Transform.rotate(
      angle: (reverse ? -turns : turns) * math.pi * 2,
      child: CustomPaint(size: Size.square(size), painter: DashCirclePainter(color)),
    );
  }
}

class _GrowingStalk extends StatefulWidget {
  const _GrowingStalk({required this.height, required this.delay});

  final double height;
  final Duration delay;

  @override
  State<_GrowingStalk> createState() => _GrowingStalkState();
}

class _GrowingStalkState extends State<_GrowingStalk> {
  Timer? _timer;
  var _grow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _grow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = 22 + widget.height % 9;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _grow ? 1 : 0),
      duration: const Duration(milliseconds: 1800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, value, 1),
          child: child,
        );
      },
      child: CustomPaint(size: Size(width, widget.height), painter: const StalkPainter()),
    );
  }
}

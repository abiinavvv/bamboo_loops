import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import '../widgets/tracking_steps.dart';
import 'orders_screen.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({required this.order, super.key});

  final CustomerOrder order;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> with TickerProviderStateMixin {
  late final AnimationController _lorry;
  late final AnimationController _confetti;
  late final List<_Bit> _bits;

  @override
  void initState() {
    super.initState();
    _lorry = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200))..forward();
    _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..forward();
    final random = math.Random(7);
    const palette = [
      Color(0xFFB6E36B),
      Color(0xFF2E8B57),
      Color(0xFFF7C948),
      Color(0xFFFF7A59),
      Color(0xFF6EC1E4),
      Color(0xFFE86AA6),
    ];
    _bits = [
      for (var i = 0; i < 48; i++)
        _Bit(
          fromLeft: i.isEven,
          color: palette[i % palette.length],
          angle: (random.nextDouble() * 60 + 15) * math.pi / 180,
          distance: 180 + random.nextDouble() * 220,
          spin: random.nextDouble() * 6,
          delay: 0.15 + random.nextDouble() * 0.35,
        ),
    ];
  }

  @override
  void dispose() {
    _lorry.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final order = widget.order;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confetti,
                  builder: (context, _) => CustomPaint(painter: _ConfettiPainter(_bits, _confetti.value)),
                ),
              ),
            ),
            // Scrolls only when large text makes it taller than the screen;
            // otherwise the spacers centre it as before.
            LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 48),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const Spacer(),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) => Transform.scale(scale: value, child: child),
                          child: Container(
                            width: 84,
                            height: 84,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.green,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: colors.green.withValues(alpha: 0.18), spreadRadius: 12)],
                            ),
                            child: const LoopIcon('check', size: 44, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Order placed!', style: BambooType.display(30, colors.ink)),
                        const SizedBox(height: 4),
                        Text('Order ${order.id} is placed', style: BambooType.body(15, colors.muted)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 130,
                          child: AnimatedBuilder(
                            animation: _lorry,
                            builder: (context, _) => _Lorry(progress: _lorry.value, muted: colors.muted),
                          ),
                        ),
                        Text('Arriving in 3 to 5 days', style: BambooType.body(15, colors.muted)),
                        const SizedBox(height: 16),
                        const TrackingSteps(),
                        const SizedBox(height: 8),
                        Text('Deliver to ${order.deliverTo}', style: BambooType.body(14, colors.muted)),
                        const SizedBox(height: 4),
                        Text(
                          order.paid ? 'Paid by ${order.pay}' : 'Pay ${inr(order.total)} in cash on delivery',
                          style: BambooType.body(14, order.paid ? colors.muted : colors.ink, weight: FontWeight.w700),
                        ),
                        const Spacer(),
                        AppButton(
                          label: 'View my orders',
                          onTap: () {
                            Navigator.of(context)
                                .pushAndRemoveUntil(slideIn(const OrdersScreen()), (route) => route.isFirst);
                          },
                        ),
                        const SizedBox(height: 8),
                        AppButton(
                          label: 'Keep exploring',
                          tone: AppButtonTone.ghost,
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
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

class _Lorry extends StatelessWidget {
  const _Lorry({required this.progress, required this.muted});

  final double progress;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    final shift = progress < 0.58
        ? 0.0
        : progress < 0.66
        ? -10 * ((progress - 0.58) / 0.08)
        : -10 + 520 * ((progress - 0.66) / 0.34);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned(left: 0, right: 0, bottom: 18, child: Container(height: 6, color: muted.withValues(alpha: 0.35))),
        Transform.translate(
          offset: Offset(shift, 0),
          child: SizedBox(
            width: 230,
            height: 96,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 8,
                  bottom: 28,
                  child: SizedBox(
                    width: 142,
                    height: 52,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [for (var i = 0; i < 7; i++) _Pole(progress: progress, delay: 0.08 + i * 0.045)],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  bottom: 22,
                  child: Container(
                    width: 150,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0x59D9E4CF),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF0F3D2A), width: 3),
                    ),
                  ),
                ),
                Positioned(
                  left: 148,
                  bottom: 22,
                  child: Container(
                    width: 62,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E8B57),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(4),
                      ),
                      border: Border.all(color: const Color(0xFF0F3D2A), width: 3),
                    ),
                  ),
                ),
                Positioned(left: 26, bottom: 8, child: _Wheel(spin: progress)),
                Positioned(left: 170, bottom: 8, child: _Wheel(spin: progress)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Pole extends StatelessWidget {
  const _Pole({required this.progress, required this.delay});

  final double progress;
  final double delay;

  @override
  Widget build(BuildContext context) {
    final t = ((progress - delay) / 0.12).clamp(0.0, 1.0);
    return Opacity(
      opacity: t,
      child: Container(
        margin: const EdgeInsets.only(bottom: 1),
        height: 5,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          gradient: const LinearGradient(colors: [Color(0xFF6FCF63), Color(0xFF1F6B43)]),
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({required this.spin});

  final double spin;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: spin * 24,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(color: Color(0xFF1B1B1B), shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Container(width: 10, height: 2, color: const Color(0xFF99AABB)),
      ),
    );
  }
}

class _Bit {
  const _Bit({
    required this.fromLeft,
    required this.color,
    required this.angle,
    required this.distance,
    required this.spin,
    required this.delay,
  });

  final bool fromLeft;
  final Color color;
  final double angle;
  final double distance;
  final double spin;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.bits, this.t);

  final List<_Bit> bits;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final bit in bits) {
      final local = ((t - bit.delay) / (1 - bit.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final direction = bit.fromLeft ? 1.0 : -1.0;
      final x =
          (bit.fromLeft ? size.width * 0.1 : size.width * 0.9) + direction * math.cos(bit.angle) * bit.distance * local;
      final y = size.height * 0.55 - math.sin(bit.angle) * bit.distance * local + (local * local * 280);
      final paint = Paint()..color = bit.color.withValues(alpha: (1 - local).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(bit.spin * local);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -7, 8, 14), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.t != t;
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'loop_icon.dart';

const pageBottomGap = 120.0;
const enterCurve = Cubic(0.2, 0.8, 0.2, 1);

class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

enum AppButtonTone { green, lime, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onTap,
    this.tone = AppButtonTone.green,
    this.expand = true,
    this.busy = false,
    this.foreground,
    this.borderColor,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonTone tone;
  final bool expand;
  final bool busy;
  final Color? foreground;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final fg = foreground ??
        switch (tone) {
          AppButtonTone.green => Colors.white,
          AppButtonTone.lime => colors.dark,
          AppButtonTone.ghost => colors.green,
        };
    final decoration = switch (tone) {
      AppButtonTone.green => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF46B36E), Color(0xFF1F6B43)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: colors.green.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      AppButtonTone.lime => BoxDecoration(color: colors.lime, borderRadius: BorderRadius.circular(28)),
      AppButtonTone.ghost => BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? colors.green, width: 1.5),
      ),
    };
    return Pressable(
      onTap: busy ? null : onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: expand ? 18 : 18, vertical: expand ? 15 : 10),
        decoration: decoration,
        alignment: Alignment.center,
        child: busy
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Processing payment', style: BambooType.body(16, fg, weight: FontWeight.w700)),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                ],
              )
            : Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BambooType.body(expand ? 16 : 14, fg, weight: FontWeight.w700),
              ),
      ),
    );
  }
}

class CircleButton extends StatelessWidget {
  const CircleButton({required this.icon, required this.onTap, this.badge = 0, this.semanticLabel, super.key});

  final Widget icon;
  final VoidCallback onTap;
  final int badge;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: colors.card, shape: BoxShape.circle, boxShadow: colors.shadow),
                child: Center(child: icon),
              ),
              if (badge > 0)
                Positioned(
                  top: -3,
                  right: -3,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE5484D), borderRadius: BorderRadius.circular(9)),
                    alignment: Alignment.center,
                    child: Text(
                      '$badge',
                      style: BambooType.body(11, Colors.white, weight: FontWeight.w700, height: 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar({required this.letter, required this.color, this.size = 38, super.key});

  final String letter;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: BambooColors.of(context).card, width: size > 60 ? 4 : 2),
      ),
      child: Text(
        letter,
        style: BambooType.body(size * 0.4, Colors.white, weight: FontWeight.w700, height: 1),
      ),
    );
  }
}

class SearchBarButton extends StatelessWidget {
  const SearchBarButton({required this.onTap, this.hint = 'Search bamboo, posts, sellers', super.key});

  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.line),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0x80000000) : const Color(0x2E12261A),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: colors.green, shape: BoxShape.circle),
              child: const LoopIcon('search', size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(hint, style: BambooType.body(15, colors.muted))),
          ],
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({required this.eyebrow, required this.title, this.actions = const [], super.key});

  final String eyebrow;
  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: BambooType.body(13, colors.muted)),
              Text(title, style: BambooType.display(28, colors.ink)),
            ],
          ),
        ),
        ...[
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            actions[i],
          ],
        ],
      ],
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip({required this.label, required this.onTap, this.selected = false, super.key});

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? colors.dark : colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? colors.dark : colors.line),
        ),
        child: Text(
          label,
          style: BambooType.body(14, selected ? const Color(0xFFE9F8D4) : colors.ink, weight: FontWeight.w500),
        ),
      ),
    );
  }
}

class ProductCartControl extends StatelessWidget {
  const ProductCartControl({required this.productId, this.expand = false, super.key});

  final int productId;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final qty = state.qtyOf(productId);
    final colors = BambooColors.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: enterCurve,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: qty < 1
          ? BuyButton(
              key: const ValueKey('add'),
              expand: expand,
              onTap: () => state.addToCart(productId),
            )
          : Container(
              key: const ValueKey('qty'),
              width: expand ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(color: colors.green, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _QtyStep(label: '−', onTap: () => state.changeQty(productId, -1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      switchInCurve: enterCurve,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0, 0.7), end: Offset.zero).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '$qty',
                        key: ValueKey(qty),
                        style: BambooType.body(14, Colors.white, weight: FontWeight.w700),
                      ),
                    ),
                  ),
                  _QtyStep(label: '+', onTap: () => state.changeQty(productId, 1)),
                ],
              ),
            ),
    );
  }
}

class _QtyStep extends StatelessWidget {
  const _QtyStep({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(label, style: BambooType.body(18, Colors.white, weight: FontWeight.w700, height: 1)),
      ),
    );
  }
}

class BuyButton extends StatelessWidget {
  const BuyButton({required this.onTap, this.expand = false, super.key});

  final VoidCallback onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        alignment: expand ? Alignment.center : null,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: BambooColors.of(context).green, borderRadius: BorderRadius.circular(16)),
        child: Text(
          'Add to cart',
          maxLines: 1,
          style: BambooType.body(12, Colors.white, weight: FontWeight.w700),
        ),
      ),
    );
  }
}

Route<T> slideUp<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondary) => page,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: enterCurve, reverseCurve: Curves.easeInCubic);
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
        child: child,
      );
    },
  );
}

class SubScreen extends StatelessWidget {
  const SubScreen({required this.title, required this.body, this.footer, super.key});

  final String title;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(
                children: [
                  Pressable(
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: LoopIcon('x', color: colors.green),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(child: Text(title, style: BambooType.display(22, colors.ink))),
                ],
              ),
            ),
            Expanded(child: body),
            if (footer != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 30, offset: const Offset(0, -8)),
                  ],
                ),
                child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 18), child: footer),
              ),
          ],
        ),
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: BambooColors.of(context).line, borderRadius: BorderRadius.circular(3)),
      ),
    );
  }
}

Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  final colors = BambooColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.card,
    barrierColor: const Color(0x80081E10),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    builder: (context) {
      final inset = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(18, 10, 18, 22 + inset),
        child: child,
      );
    },
  );
}

void showToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 24,
      right: 24,
      bottom: 100,
      child: IgnorePointer(
        child: Center(child: _ToastBanner(message: message, onDone: () {
          if (entry.mounted) entry.remove();
        })),
      ),
    ),
  );
  overlay.insert(entry);
}

class _ToastBanner extends StatefulWidget {
  const _ToastBanner({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_ToastBanner> createState() => _ToastBannerState();
}

class _ToastBannerState extends State<_ToastBanner> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), widget.onDone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF0F3D2A),
          borderRadius: BorderRadius.circular(22),
          boxShadow: BambooColors.of(context).shadow,
        ),
        child: Text(
          widget.message,
          style: BambooType.body(14, const Color(0xFFEAF8D8), weight: FontWeight.w500),
        ),
      ),
    );
  }
}

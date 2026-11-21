import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/loop_icon.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final lines = state.cart;
    return SubScreen(
      title: 'Your cart',
      footer: lines.isEmpty
          ? null
          : Column(
              children: [
                _Sum(label: 'Subtotal', value: inr(state.subtotal)),
                _Sum(label: 'Delivery', value: state.shipping == 0 ? 'Free' : inr(state.shipping)),
                _Sum(label: 'Total', value: inr(state.total), strong: true),
                const SizedBox(height: 8),
                AppButton(
                  label: 'Checkout',
                  onTap: () => Navigator.of(context).push(slideUp(const PaymentScreen())),
                ),
              ],
            ),
      body: lines.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'Your cart is empty. Browse the market and tap Add to cart.',
                  textAlign: TextAlign.center,
                  style: BambooType.body(14, colors.muted),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: lines.length,
              itemBuilder: (context, index) {
                final line = lines[index];
                final product = state.productById(line.productId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 58,
                          height: 58,
                          child: ArtOrPhoto(seed: product.artIndex, photo: product.photo),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: BambooType.body(14, colors.ink, weight: FontWeight.w700)),
                            Text(inr(product.price), style: BambooType.body(12, colors.muted)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _Qty(label: '−', onTap: () => state.changeQty(product.id, -1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('${line.qty}', style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                                ),
                                _Qty(label: '+', onTap: () => state.changeQty(product.id, 1)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Pressable(
                        onTap: () => state.removeFromCart(product.id),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: LoopIcon('x', size: 18, color: colors.muted),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _Qty extends StatelessWidget {
  const _Qty({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.bg, shape: BoxShape.circle),
        child: Text(label, style: BambooType.body(16, colors.ink, weight: FontWeight.w700, height: 1)),
      ),
    );
  }
}

class _Sum extends StatelessWidget {
  const _Sum({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    final style = strong
        ? BambooType.display(18, colors.ink)
        : BambooType.body(14, colors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: strong ? style : BambooType.body(14, colors.ink, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

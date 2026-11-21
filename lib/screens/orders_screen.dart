import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../data/demo_data.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final orders = state.orders;
    return SubScreen(
      title: 'My orders',
      body: orders.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No orders yet. Tap Add to cart on any product to place your first order.',
                  textAlign: TextAlign.center,
                  style: BambooType.body(14, colors.muted),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: colors.shadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order.id, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                          Text(order.date, style: BambooType.body(12, colors.muted)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: ArtOrPhoto(seed: item.artIndex, photo: item.photo),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text('${item.name} x${item.qty}', style: BambooType.body(14, colors.ink))),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 0.35),
                        duration: const Duration(milliseconds: 900),
                        builder: (context, value, _) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              backgroundColor: colors.line,
                              color: colors.green,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Placed', style: BambooType.body(11, colors.green, weight: FontWeight.w700)),
                          Text('Packed', style: BambooType.body(11, colors.muted)),
                          Text('Shipped', style: BambooType.body(11, colors.muted)),
                          Text('Delivered', style: BambooType.body(11, colors.muted)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total (${order.pay})', style: BambooType.body(14, colors.ink)),
                          Text(inr(order.total), style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

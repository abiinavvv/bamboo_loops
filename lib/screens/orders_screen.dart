import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../data/demo_data.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import '../widgets/tracking_steps.dart';
import 'payment_screen.dart';
import 'sheets.dart';
import 'thread_screen.dart';

/// Buyer: orders with tracking, then enquiries still waiting on a quote.
/// Seller: quotes on your listings.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({this.selling = false, super.key});

  final bool selling;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (selling) {
      final threads = state.sellerQuotes;
      return SubScreen(
        title: 'Quotes',
        body: threads.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    icon: 'shop',
                    title: 'No quotes yet',
                    message: 'When a buyer asks about one of your listings, it shows up here.',
                    action: 'List a product',
                    onAction: () => openSell(context),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [for (final thread in threads) _ThreadCard(thread: thread, selling: true)],
              ),
      );
    }

    final orders = state.buyerOrders;
    final waiting = state.enquiries.where((thread) => state.orderFor(thread.productId) == null).toList();
    return SubScreen(
      title: 'Your orders',
      body: orders.isEmpty && waiting.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: 'cart',
                  title: 'No orders yet',
                  message: 'Open a product and tap Request quote to ask the maker for a price.',
                  action: 'Browse the market',
                  onAction: () {
                    state.setTab(AppTab.market);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (orders.isNotEmpty) ...[
                  const _SectionTitle('Orders'),
                  for (final order in orders) _OrderCard(order: order),
                ],
                if (waiting.isNotEmpty) ...[
                  const _SectionTitle('Waiting on a maker'),
                  for (final thread in waiting) _ThreadCard(thread: thread, selling: false),
                ],
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      child: Text(text, style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
    );
  }
}

BoxDecoration _cardBox(BambooColors colors) =>
    BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(22), boxShadow: colors.shadow);

Widget _thumb(Product product, double size) => ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: SizedBox(
    width: size,
    height: size,
    child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
  ),
);

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final product = state.productById(order.productId);
    final thread = state.threadFor(order.productId);
    final qty = order.items.isEmpty ? 1 : order.items.first.qty;
    final step = trackingSteps.indexOf(order.status).clamp(0, trackingSteps.length - 1);
    final canReorder = thread?.quotePrice != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _cardBox(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _thumb(product, 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
                    Text('$qty pcs · ${order.id}', style: BambooType.body(13, colors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(inr(order.total), style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          TrackingTimeline(
            step: step,
            notes: [
              'On ${order.date}',
              'The maker packs your order',
              'On its way to ${order.deliverTo}',
              thread == null ? 'In 3 to 5 days' : 'Expected by ${thread.neededBy}',
            ],
          ),
          const SizedBox(height: 12),
          Text(
            order.paid ? 'Paid by ${order.pay}' : 'Pay ${inr(order.total)} in cash on delivery',
            style: BambooType.body(14, order.paid ? colors.muted : colors.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlineAction(
                  icon: 'comment',
                  label: 'Message maker',
                  onTap: () => Navigator.of(context).push(slideIn(ThreadScreen(productId: order.productId))),
                ),
              ),
              if (canReorder) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlineAction(
                    icon: 'cart',
                    label: 'Buy again',
                    semantics: 'Buy ${product.name} again',
                    onTap: () =>
                        Navigator.of(context).push(slideUp(PaymentScreen(productId: order.productId, again: true))),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// An enquiry or quote without an order yet. Tap opens the chat.
class _ThreadCard extends StatelessWidget {
  const _ThreadCard({required this.thread, required this.selling});

  final QuoteThread thread;
  final bool selling;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final product = state.productById(thread.productId);
    final order = state.orderFor(thread.productId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => Navigator.of(context).push(slideIn(ThreadScreen(productId: thread.productId))),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardBox(colors),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _thumb(product, 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                        Text(
                          order == null ? '${thread.qty} requested' : '${order.id} · ${order.date}',
                          style: BambooType.body(13, colors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (order != null) ...[
                const SizedBox(height: 10),
                TrackingSteps(step: trackingSteps.indexOf(order.status)),
                const SizedBox(height: 10),
                Text('Deliver to ${order.deliverTo}', style: BambooType.body(13, colors.muted)),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _status(thread, order, selling: selling),
                      style: BambooType.body(14, colors.ink, weight: FontWeight.w600),
                    ),
                  ),
                  if (order != null)
                    Text(inr(order.total), style: BambooType.body(15, colors.ink, weight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _status(QuoteThread thread, CustomerOrder? order, {required bool selling}) {
  if (order != null) return order.paid ? 'Paid by ${order.pay}' : 'Cash due on delivery';
  if (thread.quotePrice == null) return selling ? 'New enquiry' : 'Waiting for a quote';
  if (!thread.accepted) {
    return selling ? 'You quoted ${inr(thread.quotePrice!)}' : 'Quote ${inr(thread.quotePrice!)}';
  }
  return selling ? 'Buyer accepted' : 'Quote accepted';
}

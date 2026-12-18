import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bamboo_art.dart';
import '../widgets/common.dart';
import 'success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({required this.productId, this.again = false, super.key});

  final int productId;

  /// Buy again: places a new order instead of paying for the open quote.
  final bool again;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // UPI first: it is how most people in India pay.
  static const _methods = ['UPI', 'Card', 'Cash on delivery'];
  int _method = 0;
  bool _busy = false;
  Timer? _timer;
  final _card = TextEditingController(text: '4242 4242 4242 4242');
  final _expiry = TextEditingController(text: '12/30');
  final _cvv = TextEditingController(text: '123');
  final _upi = TextEditingController(text: 'demo@upi');

  bool get _cash => _methods[_method] == 'Cash on delivery';

  @override
  void dispose() {
    _timer?.cancel();
    _card.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _upi.dispose();
    super.dispose();
  }

  void _pay() {
    if (_busy) return;
    final state = AppScope.of(context);
    final navigator = Navigator.of(context);
    final method = _methods[_method];
    HapticFeedback.lightImpact();
    setState(() => _busy = true);
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      final order = widget.again
          ? state.reorder(widget.productId, method)
          : state.placeQuoteOrder(widget.productId, method);
      HapticFeedback.mediumImpact();
      navigator.pushAndRemoveUntil(slideUp(SuccessScreen(order: order)), (route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    final thread = state.threadFor(widget.productId);
    final product = state.productById(widget.productId);
    final total = state.quoteTotal(widget.productId);
    final qty = thread?.qty ?? 1;
    return SubScreen(
      title: 'Payment',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$qty ${qty == 1 ? 'item' : 'items'} · ${_methods[_method]}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BambooType.body(14, colors.muted),
                ),
              ),
              Text('Total ', style: BambooType.body(14, colors.muted)),
              Text(inr(total), style: BambooType.display(20, colors.ink)),
            ],
          ),
          const SizedBox(height: 10),
          AppButton(
            label: _cash ? 'Place order' : 'Pay ${inr(total)}',
            busy: _busy,
            busyLabel: _cash ? 'Placing order' : 'Processing payment',
            onTap: thread == null || thread.quotePrice == null ? null : _pay,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        children: [
          _DemoNotice(cash: _cash),
          const SizedBox(height: 12),
          _Summary(
            product: product,
            qty: qty,
            each: thread?.quotePrice ?? product.price,
            total: total,
            deliverTo: thread?.deliverTo,
            again: widget.again,
          ),
          const SizedBox(height: 18),
          Text('Pay with', style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _methods.length; i++)
                AppChip(label: _methods[i], selected: _method == i, onTap: () => setState(() => _method = i)),
            ],
          ),
          const SizedBox(height: 14),
          switch (_methods[_method]) {
            'UPI' => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _upi,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'UPI ID', helperText: 'Looks like name@bank'),
                ),
                const SizedBox(height: 6),
                Text('You approve the payment in your UPI app.', style: BambooType.body(13, colors.muted)),
              ],
            ),
            'Card' => Column(
              children: [
                const _TestCard(),
                const SizedBox(height: 12),
                TextField(
                  controller: _card,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Card number'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expiry,
                        decoration: const InputDecoration(labelText: 'Expiry'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _cvv,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'CVV'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _ => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(18)),
              child: Text(
                'Nothing is taken now. Pay ${inr(total)} in cash to the maker when the order arrives.',
                style: BambooType.body(14, colors.ink, height: 1.4),
              ),
            ),
          },
        ],
      ),
    );
  }
}

/// Says plainly that this is a test checkout.
class _DemoNotice extends StatelessWidget {
  const _DemoNotice({required this.cash});

  final bool cash;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF8A5A00);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF2D49B)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(8)),
            child: Text('DEMO', style: BambooType.body(12, Colors.white, weight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              cash ? 'Test order. Nothing is charged.' : 'Test payment. No real money is charged.',
              style: BambooType.body(14, ink, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.product,
    required this.qty,
    required this.each,
    required this.total,
    required this.deliverTo,
    required this.again,
  });

  final Product product;
  final int qty;
  final int each;
  final int total;
  final String? deliverTo;
  final bool again;

  @override
  Widget build(BuildContext context) {
    final colors = BambooColors.of(context);
    Widget line(String label, String value, {bool strong = false}) {
      final style = strong
          ? BambooType.body(16, colors.ink, weight: FontWeight.w700)
          : BambooType.body(14, colors.muted);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: style),
            const SizedBox(width: 12),
            Expanded(
              child: Text(value, textAlign: TextAlign.right, style: style),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(20), boxShadow: colors.shadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: ArtOrPhoto(seed: product.artIndex, photo: product.photo, asset: product.asset),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: BambooType.body(16, colors.ink, weight: FontWeight.w700)),
                    Text(again ? 'Buying again' : 'Order summary', style: BambooType.body(13, colors.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: colors.line),
          const SizedBox(height: 8),
          line('Price', '$qty × ${inr(each)}'),
          if (deliverTo != null) line('Deliver to', deliverTo!),
          const SizedBox(height: 6),
          Divider(height: 1, color: colors.line),
          const SizedBox(height: 6),
          line('Total', inr(total), strong: true),
        ],
      ),
    );
  }
}

/// Picture of the test card, clearly marked so nobody mistakes it for theirs.
class _TestCard extends StatelessWidget {
  const _TestCard();

  @override
  Widget build(BuildContext context) {
    const light = Color(0xFFEAF8D8);
    const soft = Color(0xCCEAF8D8);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F3D2A), Color(0xFF3DA468)],
        ),
        boxShadow: BambooColors.of(context).shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Loops Pay', style: BambooType.body(13, soft))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('TEST CARD', style: BambooType.body(12, light, weight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('4242 4242 4242 4242', style: BambooType.body(19, light, weight: FontWeight.w600)),
          ),
          const SizedBox(height: 20),
          Text('Demo Holder, 12/30', style: BambooType.body(13, soft)),
        ],
      ),
    );
  }
}

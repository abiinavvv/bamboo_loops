import 'dart:async';

import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _methods = ['Card', 'UPI', 'Cash on delivery'];
  int _method = 0;
  bool _busy = false;
  Timer? _timer;
  final _card = TextEditingController(text: '4242 4242 4242 4242');
  final _expiry = TextEditingController(text: '12/30');
  final _cvv = TextEditingController(text: '123');
  final _upi = TextEditingController(text: 'demo@bambu');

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
    setState(() => _busy = true);
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      final order = state.placeOrder(method);
      navigator.pushAndRemoveUntil(slideUp(SuccessScreen(order: order)), (route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = BambooColors.of(context);
    return SubScreen(
      title: 'Payment',
      footer: AppButton(
        label: 'Pay ${inr(state.total)}',
        busy: _busy,
        onTap: _pay,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _methods.length; i++) ...[
                  AppChip(label: _methods[i], selected: _method == i, onTap: () => setState(() => _method = i)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_method == 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F3D2A), Color(0xFF3DA468)],
                ),
                boxShadow: colors.shadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bambu Pay', style: BambooType.body(12, const Color(0xCCEAF8D8))),
                  const SizedBox(height: 20),
                  Text('4242 4242 4242 4242', style: BambooType.body(19, const Color(0xFFEAF8D8), weight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  Text('Demo Holder, 12/30', style: BambooType.body(12, const Color(0xCCEAF8D8))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextField(controller: _card),
            Row(
              children: [
                Expanded(child: TextField(controller: _expiry)),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _cvv, obscureText: true)),
              ],
            ),
          ] else if (_method == 1)
            TextField(controller: _upi)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 26),
              child: Text(
                'Pay in cash when the lorry arrives.',
                textAlign: TextAlign.center,
                style: BambooType.body(14, colors.muted),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Demo payment. No real money is charged.',
            textAlign: TextAlign.center,
            style: BambooType.body(13, colors.muted),
          ),
        ],
      ),
    );
  }
}

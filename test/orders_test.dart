import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bamboo_labs/main.dart';

/// Pay for a quote, follow the order in Your orders, then buy it again.
/// Runs on a small phone at 130% text size so the new cards are checked too.
void main() {
  testWidgets('an order can be tracked and bought again', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final overflows = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      if (text.contains('overflowed')) {
        final source = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(details.toString())?.group(0) ?? '?';
        overflows.add('${text.split('\n').first} ($source)');
      } else {
        previous?.call(details);
      }
    };

    // The page's own list, not the scrollables inside its text fields.
    Finder page() => find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;

    Future<void> settle([int ms = 600]) async {
      await tester.pump();
      await tester.pump(Duration(milliseconds: ms));
    }

    await tester.pumpWidget(const BambooApp());
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.tap(find.text('Get started'));
    await settle(700);

    await tester.tap(find.text('Market').last);
    await settle();
    final stand = find.text('Flower stand');
    await tester.scrollUntilVisible(stand, 200, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(stand), alignment: 0.3);
    await settle();
    await tester.tap(stand);
    await settle();
    await tester.tap(find.text('Request quote'));
    await settle(400);
    await tester.ensureVisible(find.text('Confirm'));
    await tester.tap(find.text('Confirm'));
    await settle(1200);
    await tester.tap(find.text('Accept quote'));
    await settle();
    await tester.tap(find.text('Make payment'));
    await settle();

    // UPI is picked first, the total sits by the button, and it says Demo.
    expect(find.text('DEMO'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('UPI ID'), 120, scrollable: page());
    expect(find.text('UPI ID'), findsOneWidget);
    await tester.tap(find.text('Pay ₹679'));
    await settle(1900);
    await settle();
    expect(find.text('Order placed!'), findsOneWidget);

    await tester.ensureVisible(find.text('View my orders'));
    await tester.tap(find.text('View my orders'));
    await settle();
    expect(find.text('Your orders'), findsOneWidget);
    expect(find.text('Paid by UPI'), findsOneWidget);
    expect(find.text('The maker packs your order'), findsOneWidget);
    expect(find.text('Message maker'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Buy Flower stand again'));
    await settle();
    expect(find.text('Buying again'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Card'), 120, scrollable: page());
    await tester.tap(find.text('Card'));
    await settle(200);
    await tester.scrollUntilVisible(find.text('TEST CARD'), 120, scrollable: page());
    expect(find.text('TEST CARD'), findsOneWidget);
    await tester.tap(find.text('Pay ₹679'));
    await settle(1900);
    await settle();
    expect(find.text('Order placed!'), findsOneWidget);

    await tester.ensureVisible(find.text('View my orders'));
    await tester.tap(find.text('View my orders'));
    await settle();
    expect(find.text('Paid by Card'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Paid by UPI'), 200, scrollable: page());
    expect(find.text('Paid by UPI'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    FlutterError.onError = previous;
    expect(overflows, isEmpty, reason: overflows.join('\n'));
  });
}

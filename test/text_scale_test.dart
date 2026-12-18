import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bamboo_labs/main.dart';
import 'package:bamboo_labs/state/app_state.dart';

/// Walks the main screens on a small phone with the system text size at 130%
/// and fails if any layout overflows. Many of our users enlarge text.
void main() {
  testWidgets('main screens fit a 360px phone at 130% text size', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Collect every overflow instead of stopping at the first one, and note
    // which screen it happened on.
    final overflows = <String>[];
    var where = 'start';
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      if (text.contains('overflowed')) {
        // Point at the widget in our code that caused it.
        final source = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(details.toString())?.group(0) ?? '?';
        overflows.add('$where: ${text.split('\n').first} ($source)');
      } else {
        previous?.call(details);
      }
    };

    Future<void> settle([int ms = 600]) async {
      await tester.pump();
      await tester.pump(Duration(milliseconds: ms));
    }

    Future<void> scrollAll() async {
      final scrollables = find.byType(Scrollable);
      for (var i = 0; i < 6; i++) {
        if (scrollables.evaluate().isEmpty) break;
        await tester.drag(scrollables.first, const Offset(0, -500), warnIfMissed: false);
        await settle(200);
      }
      // Scroll back up: Market hides the bottom bar while scrolling down.
      for (var i = 0; i < 6; i++) {
        if (scrollables.evaluate().isEmpty) break;
        await tester.drag(scrollables.first, const Offset(0, 500), warnIfMissed: false);
        await settle(200);
      }
    }

    /// Back to the main screen, on the Home tab.
    Future<void> home() async {
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.popUntil((route) => route.isFirst);
      AppScope.of(navigator.context).setTab(AppTab.home);
      await settle();
    }

    Finder labelled(String label) =>
        find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.label == label);

    await tester.pumpWidget(const BambooApp());
    where = 'splash';
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.tap(find.text('Get started'));
    await settle(700);

    where = 'home';
    await scrollAll();

    for (final tab in ['Post', 'Market', 'Learn']) {
      where = tab;
      await tester.tap(find.text(tab).last);
      await settle();
      await scrollAll();
    }

    where = 'product';
    await tester.tap(find.text('Market').last);
    await settle();
    await tester.scrollUntilVisible(find.text('Flower stand'), 200, scrollable: find.byType(Scrollable).first);
    // Bring it to the upper part of the screen, clear of the bottom bar.
    await Scrollable.ensureVisible(tester.element(find.text('Flower stand')), alignment: 0.3);
    await settle(300);
    await tester.tap(find.text('Flower stand'));
    await settle();
    await scrollAll();

    where = 'quote sheet';
    await tester.tap(find.text('Request quote'));
    await settle(400);
    await tester.tap(find.text('Confirm'));
    await settle(1300);

    where = 'chat';
    await scrollAll();
    await tester.tap(find.text('Accept quote'));
    await settle();

    where = 'payment';
    await tester.tap(find.text('Make payment'));
    await settle();
    await scrollAll();
    await home();

    where = 'inbox';
    await tester.tap(labelled('Messages').first, warnIfMissed: false);
    await settle();
    await home();

    where = 'profile';
    await tester.tap(labelled('Profile').first, warnIfMissed: false);
    await settle();
    await scrollAll();
    await home();

    where = 'assistant';
    await tester.tap(find.bySemanticsLabel('AI'));
    await settle();
    await tester.enterText(find.byType(TextField), 'Where can I buy bamboo poles near Kottoor?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await settle(1500);

    FlutterError.onError = previous;
    expect(overflows, isEmpty, reason: overflows.join('\n'));
  });
}

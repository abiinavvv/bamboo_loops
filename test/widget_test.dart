import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bamboo_labs/main.dart';

Future<void> openHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const BambooApp());
  await tester.pump(const Duration(milliseconds: 2900));
  await tester.pump(const Duration(milliseconds: 1000));
  expect(find.text('Get started'), findsOneWidget);

  await tester.tap(find.text('Get started'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  expect(find.text('Get started'), findsNothing);
  expect(find.text('Marketplace'), findsOneWidget);
}

void main() {
  testWidgets('splash opens the home hub', (tester) async {
    await tester.pumpWidget(const BambooApp());
    expect(find.text('Get started'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Bamboo Loops'), findsOneWidget);
    expect(find.text('by SoLVE'), findsOneWidget);
    expect(find.text('Buy, sell, learn and grow\nwith bamboo.'), findsOneWidget);
    expect(find.text('Marketplace, training, tools, producers and events, all in one place.'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Get started'), findsNothing);
    expect(find.text('Marketplace'), findsOneWidget);
    expect(find.text('Training'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('buying a product reaches checkout and a demo order', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Marketplace'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Bamboo market'), findsOneWidget);

    await tester.ensureVisible(find.text('Add to cart').first);
    await tester.tap(find.text('Add to cart').first);
    await tester.pump();
    expect(find.text('−'), findsWidgets);
    expect(find.text('+'), findsWidgets);

    await tester.dragUntilVisible(
      find.byKey(const Key('market-cart')),
      find.byType(CustomScrollView),
      const Offset(0, 300),
    );
    await tester.tap(find.byKey(const Key('market-cart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your cart'), findsOneWidget);
    expect(find.text('Moso Bamboo Poles (10 pcs)'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget);

    await tester.ensureVisible(find.text('Checkout'));
    await tester.tap(find.text('Checkout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Pay ₹1,499'), findsOneWidget);
    expect(find.text('Demo payment. No real money is charged.'), findsOneWidget);

    await tester.tap(find.text('Pay ₹1,499'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Order placed!'), findsOneWidget);

    await tester.tap(find.text('Keep exploring'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Moso Bamboo Poles (10 pcs)'), findsOneWidget);
    expect(find.text('Market'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('search post opens likes and comments', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Post'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Search bamboo, posts, sellers'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.enterText(find.byType(TextField), 'ds');
    await tester.pump();
    expect(find.text('Posts (1)'), findsOneWidget);

    await tester.tap(find.text('1503'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('1,503 likes'), findsWidgets);
    expect(find.textContaining('Beautiful work'), findsOneWidget);
    expect(find.textContaining('Where can I buy this'), findsOneWidget);
    expect(find.text('Add a comment...'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('lesson progress bar matches lessons read', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Learn'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('0 of 6 lessons read'), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('lesson-progress-fill'))).width, 0);

    await tester.ensureVisible(find.text('Why bamboo is a super material'));
    await tester.tap(find.text('Why bamboo is a super material'));
    await tester.pump();
    await tester.ensureVisible(find.text('How to choose quality poles'));
    await tester.tap(find.text('How to choose quality poles'));
    await tester.pump();
    expect(find.text('2 of 6 lessons read'), findsOneWidget);

    final track = tester.getSize(find.byKey(const Key('lesson-progress')));
    final fill = tester.getSize(find.byKey(const Key('lesson-progress-fill')));
    expect(fill.height, track.height);
    expect(fill.width, moreOrLessEquals(track.width * 2 / 6, epsilon: 1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('training enroll toggles and confirms', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Training'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Training & Courses'), findsOneWidget);

    await tester.tap(find.text('Enroll').first);
    await tester.pump();
    expect(find.text('Enrolled ✓'), findsOneWidget);
    expect(find.text('Enrolled'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

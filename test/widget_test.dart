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

    await tester.ensureVisible(find.text('Flower stand'));
    await tester.tap(find.text('Flower stand'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Request quote'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.textContaining('Quoted'), findsOneWidget);

    await tester.tap(find.text('Accept quote'));
    await tester.pump();
    expect(find.text('Payment'), findsNothing);
    expect(find.text('Quote accepted'), findsOneWidget);
    expect(find.text('Make payment'), findsOneWidget);

    await tester.tap(find.text('Make payment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Payment'), findsOneWidget);
    expect(find.textContaining('Flower stand'), findsWidgets);

    await tester.tap(find.text('Pay ₹679'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.text('Placed'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);

    await tester.tap(find.text('Keep exploring'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    for (final scroll in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
      if (scroll.position.axis == Axis.vertical && scroll.position.pixels > 0) {
        scroll.position.jumpTo(0);
      }
    }
    await tester.pump();
    // Everything in the chat was read, so the badge is gone; open Messages by its label.
    expect(find.text('1'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Messages').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Payment received'), findsOneWidget);
    await tester.tap(find.textContaining('Payment received'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Payment received'), findsOneWidget);
    expect(find.text('Placed'), findsWidgets);
    expect(find.text('Delivered'), findsWidgets);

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
    expect(find.text('0 of 6 lessons read'), findsNothing);
    expect(find.text('Bamboo foundations'), findsOneWidget);

    await tester.tap(find.text('Bamboo foundations'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Why bamboo is a super material'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Poles and treatment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('How to choose quality poles'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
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
    // The button now reads "Enrolled" next to a check icon, and the toast says
    // "Enrolled" too.
    expect(find.text('Enrolled'), findsNWidgets(2));
    expect(find.text('Enrolled ✓'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

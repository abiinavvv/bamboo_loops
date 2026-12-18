import 'package:flutter/material.dart';

import 'screens/orders_screen.dart';
import 'screens/product_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'screens/section_screen.dart';
import 'screens/thread_screen.dart';
import 'data/demo_data.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';

void openOrders(BuildContext context, {bool selling = false}) {
  Navigator.of(context).push(slideIn(OrdersScreen(selling: selling)));
}

void openSearch(BuildContext context, {String query = ''}) {
  Navigator.of(context).push(slideUp(SearchScreen(initialQuery: query)));
}

void openProfile(BuildContext context) {
  Navigator.of(context).push(slideIn(const ProfileScreen()));
}

void openProduct(BuildContext context, Product product) {
  Navigator.of(context).push(slideIn(ProductScreen(product: product)));
}

void openInbox(BuildContext context) {
  Navigator.of(context).push(slideIn(const InboxScreen()));
}

void openSection(BuildContext context, String id) {
  Navigator.of(context).push(slideIn(SectionScreen(sectionId: id)));
}

void openTarget(BuildContext context, String target) {
  if (target == 'market') {
    final state = AppScope.of(context);
    state.setSettlement('');
    state.setTab(AppTab.market);
    return;
  }
  openSection(context, target);
}

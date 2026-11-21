import 'package:flutter/material.dart';

import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'screens/section_screen.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';

void openCart(BuildContext context) {
  Navigator.of(context).push(slideUp(const CartScreen()));
}

void openOrders(BuildContext context) {
  Navigator.of(context).push(slideUp(const OrdersScreen()));
}

void openSearch(BuildContext context, {String query = ''}) {
  Navigator.of(context).push(slideUp(SearchScreen(initialQuery: query)));
}

void openProfile(BuildContext context) {
  Navigator.of(context).push(slideUp(const ProfileScreen()));
}

void openSection(BuildContext context, String id) {
  Navigator.of(context).push(slideUp(SectionScreen(sectionId: id)));
}

void openTarget(BuildContext context, String target) {
  if (target == 'market') {
    AppScope.of(context).setTab(AppTab.market);
    return;
  }
  openSection(context, target);
}

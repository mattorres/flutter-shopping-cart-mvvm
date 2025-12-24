import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/service_locator.dart';
import 'presentation/stores/cart_store.dart';

void main() {
  setupLocator();
  final cartStore = locator<CartStore>();

  runApp(ShoppingCartApp(cartStore: cartStore));
}

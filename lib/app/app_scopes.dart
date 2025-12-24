import 'package:flutter/widgets.dart';

import '../presentation/stores/cart_store.dart';

class CartScope extends InheritedNotifier<CartStore> {
  const CartScope({
    super.key,
    required CartStore cartStore,
    required super.child,
  }) : super(notifier: cartStore);

  static CartStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    if (scope == null || scope.notifier == null) {
      throw StateError('CartScope not found in widget tree.');
    }
    return scope.notifier!;
  }
}

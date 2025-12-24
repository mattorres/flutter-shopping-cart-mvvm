import 'cart_item.dart';

class OrderSummary {
  const OrderSummary({
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  final List<CartItem> items;
  final double subtotal;
  final double shipping;
  final double total;
}

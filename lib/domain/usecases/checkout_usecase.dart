import '../../core/result.dart';
import '../entities/cart_item.dart';
import '../entities/order_summary.dart';
import '../repositories/cart_repository.dart';
import '../repositories/checkout_repository.dart';

class CheckoutUseCase {
  CheckoutUseCase({
    required CartRepository cartRepository,
    required CheckoutRepository checkoutRepository,
  })  : _cartRepository = cartRepository,
        _checkoutRepository = checkoutRepository;

  static const double shippingFee = 12.0;

  final CartRepository _cartRepository;
  final CheckoutRepository _checkoutRepository;

  Future<Result<OrderSummary>> execute() async {
    final items = _copyItems(_cartRepository.getItems());
    if (items.isEmpty) {
      return Result.failure<OrderSummary>('Carrinho vazio.');
    }

    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );

    try {
      await _checkoutRepository.checkout();
      final summary = OrderSummary(
        items: items,
        subtotal: subtotal,
        shipping: shippingFee,
        total: subtotal + shippingFee,
      );
      _cartRepository.clear();
      return Result.success<OrderSummary>(summary);
    } catch (error, stackTrace) {
      return Result.failure<OrderSummary>(
        'Nao foi possivel finalizar o pedido.',
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

  List<CartItem> _copyItems(List<CartItem> items) {
    return items
        .map((item) => item.copyWith(quantity: item.quantity))
        .toList(growable: false);
  }
}

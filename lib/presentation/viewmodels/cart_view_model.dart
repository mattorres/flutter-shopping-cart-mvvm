import 'package:flutter/foundation.dart';

import '../../core/command.dart';
import '../../core/result.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/order_summary.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/checkout_usecase.dart';
import '../stores/cart_store.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel({
    required CartStore cartStore,
    required CheckoutUseCase checkoutUseCase,
  })  : _cartStore = cartStore,
        _checkoutUseCase = checkoutUseCase {
    checkoutCommand = Command<OrderSummary>(_checkout);
    _cartStore.addListener(_onCartUpdated);
  }

  final CartStore _cartStore;
  final CheckoutUseCase _checkoutUseCase;

  late final Command<OrderSummary> checkoutCommand;

  final Set<int> _pendingItemIds = {};

  List<CartItem> get items => _cartStore.items;
  double get subtotal => _cartStore.subtotal;
  double get total => _cartStore.subtotal;
  bool isItemUpdating(int productId) => _pendingItemIds.contains(productId);

  Future<Result<void>> incrementItem(Product product) async {
    return _performItemUpdate(
      product.id,
      action: () => _cartStore.addProduct(product),
    );
  }

  Future<Result<void>> decrementItem(Product product) async {
    final current = _cartStore.quantityFor(product.id);
    if (current <= 0) {
      return Result.success<void>(null);
    }

    return _performItemUpdate(
      product.id,
      action: () => _cartStore.setQuantity(product, current - 1),
    );
  }

  Future<Result<void>> removeItem(Product product) async {
    return _performItemUpdate(
      product.id,
      action: () => _cartStore.removeProduct(product.id),
    );
  }

  Future<Result<OrderSummary>> _checkout() async {
    final result = await _checkoutUseCase.execute();
    if (result.isSuccess) {
      _cartStore.refresh();
    }
    return result;
  }

  Future<Result<void>> _performItemUpdate(
    int productId, {
    required Future<Result<void>> Function() action,
  }) async {
    _pendingItemIds.add(productId);
    notifyListeners();

    try {
      return await action();
    } finally {
      _pendingItemIds.remove(productId);
      notifyListeners();
    }
  }

  void _onCartUpdated() {
    notifyListeners();
  }

  @override
  void dispose() {
    _cartStore.removeListener(_onCartUpdated);
    super.dispose();
  }
}

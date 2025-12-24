import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/add_product_to_cart_usecase.dart';
import '../../domain/usecases/clear_cart_usecase.dart';
import '../../domain/usecases/get_cart_items_usecase.dart';
import '../../domain/usecases/remove_cart_item_usecase.dart';
import '../../domain/usecases/update_cart_item_usecase.dart';

class CartStore extends ChangeNotifier {
  CartStore({
    required GetCartItemsUseCase getCartItems,
    required AddProductToCartUseCase addProduct,
    required UpdateCartItemUseCase updateItem,
    required RemoveCartItemUseCase removeItem,
    required ClearCartUseCase clearCart,
  })  : _getCartItems = getCartItems,
        _addProduct = addProduct,
        _updateItem = updateItem,
        _removeItem = removeItem,
        _clearCart = clearCart {
    _refreshItems();
  }

  final GetCartItemsUseCase _getCartItems;
  final AddProductToCartUseCase _addProduct;
  final UpdateCartItemUseCase _updateItem;
  final RemoveCartItemUseCase _removeItem;
  final ClearCartUseCase _clearCart;

  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  int quantityFor(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) {
        return item.quantity;
      }
    }
    return 0;
  }

  Future<Result<void>> addProduct(Product product) async {
    final result = await _addProduct.execute(product);
    if (result.isSuccess) {
      _refreshItems();
    }
    return result;
  }

  Future<Result<void>> setQuantity(Product product, int quantity) async {
    final result = await _updateItem.execute(product, quantity);
    if (result.isSuccess) {
      _refreshItems();
    }
    return result;
  }

  Future<Result<void>> removeProduct(int productId) async {
    final result = await _removeItem.execute(productId);
    if (result.isSuccess) {
      _refreshItems();
    }
    return result;
  }

  void clear() {
    _clearCart.execute();
    _refreshItems();
  }

  void refresh() {
    _refreshItems();
  }

  void _refreshItems() {
    _items = _getCartItems.execute();
    notifyListeners();
  }
}

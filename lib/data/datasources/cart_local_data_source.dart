import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';

class CartLocalDataSource {
  final Map<int, CartItem> _items = {};

  List<CartItem> getItems() => List.unmodifiable(_items.values);

  void setItem(Product product, int quantity) {
    _items[product.id] = CartItem(product: product, quantity: quantity);
  }

  void removeItem(int productId) {
    _items.remove(productId);
  }

  void clear() {
    _items.clear();
  }
}

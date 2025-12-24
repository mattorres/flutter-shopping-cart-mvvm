import '../entities/cart_item.dart';
import '../entities/product.dart';

abstract class CartRepository {
  List<CartItem> getItems();

  Future<void> addItem(Product product);

  Future<void> updateItem(Product product, int quantity);

  Future<void> removeItem(int productId);

  void clear();
}

import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class GetCartItemsUseCase {
  GetCartItemsUseCase(this._repository);

  final CartRepository _repository;

  List<CartItem> execute() {
    return _repository.getItems();
  }
}

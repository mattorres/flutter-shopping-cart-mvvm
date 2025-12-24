import '../../core/result.dart';
import '../entities/cart_item.dart';
import '../entities/product.dart';
import '../repositories/cart_repository.dart';
import 'cart_rules.dart';

class UpdateCartItemUseCase {
  UpdateCartItemUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<void>> execute(Product product, int quantity) async {
    final items = _repository.getItems();
    final existing = _findItem(items, product.id);

    if (quantity <= 0) {
      try {
        await _repository.removeItem(product.id);
        return Result.success<void>(null);
      } catch (error, stackTrace) {
        return Result.failure<void>(
          'Nao foi possivel remover o item do carrinho.',
          exception: error,
          stackTrace: stackTrace,
        );
      }
    }

    if (existing == null && items.length >= maxDistinctProducts) {
      return Result.failure<void>(
        'Limite de 10 produtos diferentes atingido.',
      );
    }

    try {
      await _repository.updateItem(product, quantity);
      return Result.success<void>(null);
    } catch (error, stackTrace) {
      return Result.failure<void>(
        'Nao foi possivel atualizar o carrinho.',
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

  CartItem? _findItem(List<CartItem> items, int productId) {
    for (final item in items) {
      if (item.product.id == productId) {
        return item;
      }
    }
    return null;
  }
}

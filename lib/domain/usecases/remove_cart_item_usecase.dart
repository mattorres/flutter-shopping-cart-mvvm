import '../../core/result.dart';
import '../repositories/cart_repository.dart';

class RemoveCartItemUseCase {
  RemoveCartItemUseCase(this._repository);

  final CartRepository _repository;

  Future<Result<void>> execute(int productId) async {
    try {
      await _repository.removeItem(productId);
      return Result.success<void>(null);
    } catch (error, stackTrace) {
      return Result.failure<void>(
        'Nao foi possivel remover o item do carrinho.',
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }
}

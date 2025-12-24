import '../entities/product.dart';
import '../repositories/products_repository.dart';

class FetchProductsUseCase {
  FetchProductsUseCase(this._repository);

  final ProductsRepository _repository;

  Future<List<Product>> execute() {
    return _repository.fetchProducts();
  }
}

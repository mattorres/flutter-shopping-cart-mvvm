import 'package:flutter/foundation.dart';

import '../../core/command.dart';
import '../../core/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/fetch_products_usecase.dart';
import '../stores/cart_store.dart';

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel({
    required FetchProductsUseCase fetchProducts,
    required CartStore cartStore,
  })  : _fetchProducts = fetchProducts,
        _cartStore = cartStore {
    loadProductsCommand = Command<List<Product>>(_loadProducts);
    _cartStore.addListener(_onCartUpdated);
  }

  final FetchProductsUseCase _fetchProducts;
  final CartStore _cartStore;

  late final Command<List<Product>> loadProductsCommand;

  List<Product> _products = [];
  String? _errorMessage;

  List<Product> get products => _products;
  String? get errorMessage => _errorMessage;

  int quantityFor(Product product) => _cartStore.quantityFor(product.id);

  Future<Result<void>> addProduct(Product product) {
    return _cartStore.addProduct(product);
  }

  Future<Result<void>> decrementProduct(Product product) {
    final current = _cartStore.quantityFor(product.id);
    return _cartStore.setQuantity(product, current - 1);
  }

  Future<Result<List<Product>>> _loadProducts() async {
    _errorMessage = null;
    notifyListeners();

    try {
      final products = await _fetchProducts.execute();
      _products = products;
      return Result.success<List<Product>>(products);
    } catch (error, stackTrace) {
      _errorMessage = 'Nao foi possivel carregar os produtos.';
      return Result.failure<List<Product>>(
        _errorMessage!,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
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

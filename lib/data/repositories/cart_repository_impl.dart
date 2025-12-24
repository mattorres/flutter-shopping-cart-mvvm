import '../../domain/entities/cart_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_data_source.dart';
import '../datasources/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({
    required CartLocalDataSource localDataSource,
    required CartRemoteDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  final CartLocalDataSource _localDataSource;
  final CartRemoteDataSource _remoteDataSource;

  @override
  List<CartItem> getItems() => _localDataSource.getItems();

  @override
  Future<void> addItem(Product product) async {
    final currentQuantity = _findQuantity(product.id);
    await _remoteDataSource.addItem();
    _localDataSource.setItem(product, currentQuantity + 1);
  }

  @override
  Future<void> updateItem(Product product, int quantity) async {
    await _remoteDataSource.updateItem();
    _localDataSource.setItem(product, quantity);
  }

  @override
  Future<void> removeItem(int productId) async {
    await _remoteDataSource.removeItem();
    _localDataSource.removeItem(productId);
  }

  @override
  void clear() {
    _localDataSource.clear();
  }

  int _findQuantity(int productId) {
    final items = _localDataSource.getItems();
    for (final item in items) {
      if (item.product.id == productId) {
        return item.quantity;
      }
    }
    return 0;
  }
}

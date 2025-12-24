import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_shopping_cart_mvvm/domain/entities/cart_item.dart';
import 'package:flutter_shopping_cart_mvvm/domain/entities/product.dart';
import 'package:flutter_shopping_cart_mvvm/domain/repositories/cart_repository.dart';
import 'package:flutter_shopping_cart_mvvm/domain/repositories/products_repository.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/add_product_to_cart_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/clear_cart_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/fetch_products_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/get_cart_items_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/remove_cart_item_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/update_cart_item_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/presentation/stores/cart_store.dart';
import 'package:flutter_shopping_cart_mvvm/presentation/viewmodels/products_view_model.dart';

class FakeProductsRepository implements ProductsRepository {
  FakeProductsRepository(this.fetcher);

  final Future<List<Product>> Function() fetcher;

  @override
  Future<List<Product>> fetchProducts() => fetcher();
}

class FakeCartRepository implements CartRepository {
  final Map<int, CartItem> _items = {};

  @override
  List<CartItem> getItems() => List.unmodifiable(_items.values);

  @override
  Future<void> addItem(Product product) async {
    final current = _items[product.id];
    final quantity = current?.quantity ?? 0;
    _items[product.id] = CartItem(product: product, quantity: quantity + 1);
  }

  @override
  Future<void> updateItem(Product product, int quantity) async {
    _items[product.id] = CartItem(product: product, quantity: quantity);
  }

  @override
  Future<void> removeItem(int productId) async {
    _items.remove(productId);
  }

  @override
  void clear() {
    _items.clear();
  }
}

CartStore buildCartStore(CartRepository cartRepository) {
  return CartStore(
    getCartItems: GetCartItemsUseCase(cartRepository),
    addProduct: AddProductToCartUseCase(cartRepository),
    updateItem: UpdateCartItemUseCase(cartRepository),
    removeItem: RemoveCartItemUseCase(cartRepository),
    clearCart: ClearCartUseCase(cartRepository),
  );
}

void main() {
  test('loadProducts updates products and clears error', () async {
    final repository = FakeProductsRepository(() async {
      return [
        const Product(
          id: 1,
          title: 'Produto 1',
          description: 'Descricao',
          imageUrl: 'url',
          category: 'cat',
          price: 10.0,
        ),
      ];
    });
    final cartStore = buildCartStore(FakeCartRepository());
    final viewModel = ProductsViewModel(
      fetchProducts: FetchProductsUseCase(repository),
      cartStore: cartStore,
    );

    final result = await viewModel.loadProductsCommand.execute();

    expect(result.isSuccess, true);
    expect(viewModel.products.length, 1);
    expect(viewModel.errorMessage, isNull);
  });

  test('loadProducts exposes error and loading state', () async {
    final completer = Completer<List<Product>>();
    final repository = FakeProductsRepository(() => completer.future);
    final cartStore = buildCartStore(FakeCartRepository());
    final viewModel = ProductsViewModel(
      fetchProducts: FetchProductsUseCase(repository),
      cartStore: cartStore,
    );

    final future = viewModel.loadProductsCommand.execute();
    expect(viewModel.loadProductsCommand.isRunning, true);

    completer.completeError(Exception('boom'));
    await future;

    expect(viewModel.loadProductsCommand.isRunning, false);
    expect(viewModel.errorMessage, isNotNull);
  });
}

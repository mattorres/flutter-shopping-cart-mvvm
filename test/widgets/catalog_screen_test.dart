import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_shopping_cart_mvvm/app/app_scopes.dart';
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
import 'package:flutter_shopping_cart_mvvm/presentation/screens/catalog_screen.dart';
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
  testWidgets('CatalogScreen shows loading state', (tester) async {
    final completer = Completer<List<Product>>();
    final productsRepository = FakeProductsRepository(() => completer.future);
    final cartRepository = FakeCartRepository();
    final cartStore = buildCartStore(cartRepository);
    final viewModel = ProductsViewModel(
      fetchProducts: FetchProductsUseCase(productsRepository),
      cartStore: cartStore,
    );

    await tester.pumpWidget(
      CartScope(
        cartStore: cartStore,
        child: MaterialApp(
          home: CatalogScreen(viewModel: viewModel),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

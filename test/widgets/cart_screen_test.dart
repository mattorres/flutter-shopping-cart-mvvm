import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_shopping_cart_mvvm/domain/entities/cart_item.dart';
import 'package:flutter_shopping_cart_mvvm/domain/entities/product.dart';
import 'package:flutter_shopping_cart_mvvm/domain/repositories/cart_repository.dart';
import 'package:flutter_shopping_cart_mvvm/domain/repositories/checkout_repository.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/add_product_to_cart_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/checkout_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/clear_cart_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/get_cart_items_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/remove_cart_item_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/domain/usecases/update_cart_item_usecase.dart';
import 'package:flutter_shopping_cart_mvvm/presentation/screens/cart_screen.dart';
import 'package:flutter_shopping_cart_mvvm/presentation/viewmodels/cart_view_model.dart';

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

class FakeCheckoutRepository implements CheckoutRepository {
  @override
  Future<void> checkout() async {}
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
  testWidgets('CartScreen shows empty state when cart is empty', (tester) async {
    final cartRepository = FakeCartRepository();
    final cartStore = buildCartStore(cartRepository);
    final viewModel = CartViewModel(
      cartStore: cartStore,
      checkoutUseCase: CheckoutUseCase(
        cartRepository: cartRepository,
        checkoutRepository: FakeCheckoutRepository(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(viewModel: viewModel),
      ),
    );

    expect(find.text('Seu carrinho esta vazio.'), findsOneWidget);
  });
}

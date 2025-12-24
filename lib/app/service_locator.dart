import 'package:get_it/get_it.dart';

import '../data/datasources/cart_local_data_source.dart';
import '../data/datasources/cart_remote_data_source.dart';
import '../data/datasources/checkout_remote_data_source.dart';
import '../data/datasources/products_remote_data_source.dart';
import '../data/repositories/cart_repository_impl.dart';
import '../data/repositories/checkout_repository_impl.dart';
import '../data/repositories/products_repository_impl.dart';
import '../domain/repositories/cart_repository.dart';
import '../domain/repositories/checkout_repository.dart';
import '../domain/repositories/products_repository.dart';
import '../domain/usecases/add_product_to_cart_usecase.dart';
import '../domain/usecases/checkout_usecase.dart';
import '../domain/usecases/clear_cart_usecase.dart';
import '../domain/usecases/fetch_products_usecase.dart';
import '../domain/usecases/get_cart_items_usecase.dart';
import '../domain/usecases/remove_cart_item_usecase.dart';
import '../domain/usecases/update_cart_item_usecase.dart';
import '../presentation/stores/cart_store.dart';
import '../presentation/viewmodels/cart_view_model.dart';
import '../presentation/viewmodels/products_view_model.dart';

final GetIt locator = GetIt.instance;

void setupLocator() {
  if (locator.isRegistered<CartStore>()) {
    return;
  }

  locator
    ..registerLazySingleton(() => ProductsRemoteDataSource())
    ..registerLazySingleton(() => CartLocalDataSource())
    ..registerLazySingleton(() => CartRemoteDataSource())
    ..registerLazySingleton(() => CheckoutRemoteDataSource())
    ..registerLazySingleton<ProductsRepository>(
      () => ProductsRepositoryImpl(locator()),
    )
    ..registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(
        localDataSource: locator(),
        remoteDataSource: locator(),
      ),
    )
    ..registerLazySingleton<CheckoutRepository>(
      () => CheckoutRepositoryImpl(locator()),
    )
    ..registerLazySingleton(() => FetchProductsUseCase(locator()))
    ..registerLazySingleton(() => GetCartItemsUseCase(locator()))
    ..registerLazySingleton(() => AddProductToCartUseCase(locator()))
    ..registerLazySingleton(() => UpdateCartItemUseCase(locator()))
    ..registerLazySingleton(() => RemoveCartItemUseCase(locator()))
    ..registerLazySingleton(() => ClearCartUseCase(locator()))
    ..registerLazySingleton(
      () => CheckoutUseCase(
        cartRepository: locator(),
        checkoutRepository: locator(),
      ),
    )
    ..registerLazySingleton(
      () => CartStore(
        getCartItems: locator(),
        addProduct: locator(),
        updateItem: locator(),
        removeItem: locator(),
        clearCart: locator(),
      ),
    )
    ..registerFactory(
      () => ProductsViewModel(
        fetchProducts: locator(),
        cartStore: locator(),
      ),
    )
    ..registerFactory(
      () => CartViewModel(
        cartStore: locator(),
        checkoutUseCase: locator(),
      ),
    );
}

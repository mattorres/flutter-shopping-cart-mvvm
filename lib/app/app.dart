import 'package:flutter/material.dart';

import '../domain/entities/order_summary.dart';
import '../presentation/screens/cart_screen.dart';
import '../presentation/screens/catalog_screen.dart';
import '../presentation/screens/order_complete_screen.dart';
import '../presentation/stores/cart_store.dart';
import 'app_routes.dart';
import 'app_scopes.dart';

class ShoppingCartApp extends StatelessWidget {
  const ShoppingCartApp({
    super.key,
    required this.cartStore,
  });

  final CartStore cartStore;

  @override
  Widget build(BuildContext context) {
    return CartScope(
      cartStore: cartStore,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Carrinho de Compras',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF0B7285),
        ),
        routes: {
          AppRoutes.catalog: (_) => const CatalogScreen(),
          AppRoutes.cart: (_) => const CartScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.orderComplete) {
            final summary = settings.arguments as OrderSummary?;
            return MaterialPageRoute(
              builder: (_) => OrderCompleteScreen(summary: summary),
              settings: settings,
            );
          }
          return null;
        },
      ),
    );
  }
}

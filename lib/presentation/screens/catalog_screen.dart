import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/service_locator.dart';
import '../../core/result.dart';
import '../viewmodels/products_view_model.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.viewModel});

  final ProductsViewModel? viewModel;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late ProductsViewModel _viewModel;
  bool _ownsViewModel = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }

    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
      _ownsViewModel = false;
    } else {
      _viewModel = locator<ProductsViewModel>();
      _ownsViewModel = true;
    }

    if (_viewModel.products.isEmpty) {
      _viewModel.loadProductsCommand.execute();
    }

    _initialized = true;
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listenable = Listenable.merge([
      _viewModel,
      _viewModel.loadProductsCommand,
    ]);

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Catalogo'),
            actions: [
              CartBadgeButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.cart),
              ),
            ],
          ),
          body: _buildBody(context),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_viewModel.loadProductsCommand.isRunning &&
        _viewModel.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _viewModel.loadProductsCommand.execute(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await _viewModel.loadProductsCommand.execute();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _viewModel.products.length,
        itemBuilder: (context, index) {
          final product = _viewModel.products[index];
          final quantity = _viewModel.quantityFor(product);

          return ProductCard(
            product: product,
            quantity: quantity,
            onAdd: () => _handleAsync(_viewModel.addProduct(product)),
            onIncrement: () => _handleAsync(_viewModel.addProduct(product)),
            onDecrement: () =>
                _handleAsync(_viewModel.decrementProduct(product)),
          );
        },
      ),
    );
  }

  Future<void> _handleAsync(Future<Result<void>> action) async {
    final result = await action;
    if (!mounted) {
      return;
    }
    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage ?? 'Erro desconhecido.')),
      );
    }
  }
}

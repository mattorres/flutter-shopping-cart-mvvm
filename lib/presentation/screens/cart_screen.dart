import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/service_locator.dart';
import '../../core/result.dart';
import '../formatters/price_formatter.dart';
import '../viewmodels/cart_view_model.dart';
import '../widgets/cart_item_tile.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.viewModel});

  final CartViewModel? viewModel;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late CartViewModel _viewModel;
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
      _viewModel = locator<CartViewModel>();
      _ownsViewModel = true;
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
      _viewModel.checkoutCommand,
    ]);

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Carrinho'),
          ),
          body: _viewModel.items.isEmpty ? _buildEmpty() : _buildContent(),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 64),
            const SizedBox(height: 16),
            Text(
              'Seu carrinho esta vazio.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Voltar ao catalogo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: _viewModel.items.length,
            itemBuilder: (context, index) {
              final item = _viewModel.items[index];
              final isBusy = _viewModel.isItemUpdating(item.product.id);

              return CartItemTile(
                item: item,
                isBusy: isBusy,
                onIncrement: () => _handleAsync(
                  _viewModel.incrementItem(item.product),
                ),
                onDecrement: () => _handleAsync(
                  _viewModel.decrementItem(item.product),
                ),
                onRemove: () => _handleAsync(
                  _viewModel.removeItem(item.product),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSummaryRow(
                'Subtotal',
                PriceFormatter.format(_viewModel.subtotal),
              ),
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Total',
                PriceFormatter.format(_viewModel.total),
                isEmphasis: true,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _viewModel.checkoutCommand.isRunning
                      ? null
                      : _handleCheckout,
                  child: _viewModel.checkoutCommand.isRunning
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Finalizar pedido'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isEmphasis = false}) {
    final style = isEmphasis
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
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

  Future<void> _handleCheckout() async {
    final result = await _viewModel.checkoutCommand.execute();
    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.errorMessage ?? 'Erro desconhecido.')),
      );
      return;
    }

    Navigator.of(context)
        .pushNamed(AppRoutes.orderComplete, arguments: result.data);
  }
}

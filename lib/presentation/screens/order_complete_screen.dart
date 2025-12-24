import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scopes.dart';
import '../../domain/entities/order_summary.dart';
import '../formatters/price_formatter.dart';

class OrderCompleteScreen extends StatelessWidget {
  const OrderCompleteScreen({super.key, required this.summary});

  final OrderSummary? summary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedido finalizado'),
      ),
      body: summary == null ? _buildMissingSummary(context) : _buildContent(context),
    );
  }

  Widget _buildMissingSummary(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long, size: 64),
            const SizedBox(height: 16),
            Text(
              'Resumo do pedido nao encontrado.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.catalog, (_) => false),
              child: const Text('Voltar ao catalogo'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final summaryData = summary!;

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: summaryData.items.length,
            itemBuilder: (context, index) {
              final item = summaryData.items[index];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.product.imageUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported_outlined,
                      size: 40,
                    ),
                  ),
                ),
                title: Text(
                  item.product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Qtd: ${item.quantity} | '
                  'Unitario: ${PriceFormatter.format(item.product.price)}\n'
                  'Subtotal: ${PriceFormatter.format(item.subtotal)}',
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
                PriceFormatter.format(summaryData.subtotal),
                context,
              ),
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Frete',
                PriceFormatter.format(summaryData.shipping),
                context,
              ),
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Total',
                PriceFormatter.format(summaryData.total),
                context,
                isEmphasis: true,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    CartScope.of(context).clear();
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(AppRoutes.catalog, (_) => false);
                  },
                  child: const Text('Novo pedido'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    BuildContext context, {
    bool isEmphasis = false,
  }) {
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
}

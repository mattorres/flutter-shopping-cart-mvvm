import 'dart:async';

import 'api_exception.dart';

class CartRemoteDataSource {
  CartRemoteDataSource({Duration? delay}) : _delay = delay ?? const Duration(milliseconds: 650);

  final Duration _delay;
  bool _failNextRemove = true;

  Future<void> addItem() async {
    await Future.delayed(_delay);
  }

  Future<void> updateItem() async {
    await Future.delayed(_delay);
  }

  Future<void> removeItem() async {
    await Future.delayed(_delay);
    if (_failNextRemove) {
      _failNextRemove = false;
      throw ApiException('Falha ao remover item do carrinho.');
    }
  }
}

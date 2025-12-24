import 'dart:async';

class CheckoutRemoteDataSource {
  CheckoutRemoteDataSource({Duration? delay})
      : _delay = delay ?? const Duration(milliseconds: 900);

  final Duration _delay;

  Future<void> checkout() async {
    await Future.delayed(_delay);
  }
}

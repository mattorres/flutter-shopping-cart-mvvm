import 'package:flutter/foundation.dart';

import 'result.dart';

class Command<T> extends ChangeNotifier {
  Command(this._action);

  final Future<Result<T>> Function() _action;

  bool _isRunning = false;
  Result<T>? _result;

  bool get isRunning => _isRunning;
  Result<T>? get result => _result;

  Future<Result<T>> execute() async {
    if (_isRunning) {
      return _result ?? Result.failure('Operacao em andamento.');
    }

    _isRunning = true;
    notifyListeners();

    try {
      _result = await _action();
      return _result!;
    } finally {
      _isRunning = false;
      notifyListeners();
    }
  }
}

import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';

abstract class ScreenModel extends ChangeNotifier {
  bool _disposed = false;
  bool loading = false;
  String? error;

  Future<bool> run(Future<void> Function() action) async {
    if (loading || _disposed) return false;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (failure) {
      error = failure.mensaje;
    } on Exception {
      error = 'No se pudo completar la operación. Vuelve a intentar.';
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

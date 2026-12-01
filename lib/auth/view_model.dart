import 'package:flutter/foundation.dart';
import 'service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.service);

  final AuthService service;

  bool busy = false;
  String? error;
  bool _disposed = false;

  Future<bool> submit(
    String email,
    String password,
    bool register,
  ) async {
    if (busy) return false;

    busy = true;
    error = null;

    if (!_disposed) notifyListeners();

    var success = false;

    try {
      if (register) {
        await service.register(email.trim(), password);
      } else {
        await service.login(email.trim(), password);
      }

      success = true;
    } catch (e) {
      error = 'Não foi possível autenticar. Confira os dados e a rede.';
    } finally {
      busy = false;

      if (!_disposed) {
        notifyListeners();
      }
    }

    return success;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

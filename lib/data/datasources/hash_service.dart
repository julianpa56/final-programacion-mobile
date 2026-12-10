import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';

class PasswordInvalidaException implements Exception {
  final String mensaje;
  const PasswordInvalidaException(this.mensaje);

  @override
  String toString() => mensaje;
}

class HashService {
  final int rounds;

  const HashService({this.rounds = 10});

  /// Valida las reglas de contraseña:
  /// - Mínimo 6 caracteres
  /// - Máximo 72 caracteres (límite de especificación BCrypt)
  void validarPassword(String password) {
    if (password.length < 6) {
      throw const PasswordInvalidaException(
        'La contraseña debe tener al menos 6 caracteres.',
      );
    }
    if (password.length > 72) {
      throw const PasswordInvalidaException(
        'La contraseña no puede superar los 72 caracteres (límite de seguridad).',
      );
    }
  }

  /// Hashea una contraseña usando BCrypt dentro de un Isolate para no bloquear la UI.
  Future<String> hashearPassword(String password) async {
    validarPassword(password);
    return compute(_hashearIsolate, _HashParam(password, rounds));
  }

  /// Verifica si una contraseña coincide con el hash en un Isolate.
  Future<bool> verificarPassword(String password, String hash) async {
    return compute(_verificarIsolate, _VerificarParam(password, hash));
  }
}

class _HashParam {
  final String password;
  final int rounds;
  const _HashParam(this.password, this.rounds);
}

class _VerificarParam {
  final String password;
  final String hash;
  const _VerificarParam(this.password, this.hash);
}

String _hashearIsolate(_HashParam param) {
  final salt = BCrypt.gensalt(logRounds: param.rounds);
  return BCrypt.hashpw(param.password, salt);
}

bool _verificarIsolate(_VerificarParam param) {
  return BCrypt.checkpw(param.password, param.hash);
}


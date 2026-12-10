import 'almacenamiento_seguro.dart';

class SesionStorage {
  static const String _claveToken = 'auth_session_jwt_token';
  final AlmacenamientoSeguro _storage;

  const SesionStorage(this._storage);

  Future<void> guardarToken(String token) async {
    await _storage.escribir(_claveToken, token);
  }

  Future<String?> obtenerToken() async {
    return _storage.leer(_claveToken);
  }

  Future<void> borrarToken() async {
    await _storage.borrar(_claveToken);
  }
}


import 'dart:convert';
import 'dart:math';
import 'almacenamiento_seguro.dart';

class ClaveFirmaService {
  static const String _claveStorage = 'jwt_secret_signing_key';
  final AlmacenamientoSeguro _storage;

  ClaveFirmaService(this._storage);

  /// Obtiene la clave de firma simétrica existente o genera una nueva de 256 bits
  /// en el primer arranque y la guarda en almacenamiento seguro.
  Future<String> obtenerOGenerarClave() async {
    final existente = await _storage.leer(_claveStorage);
    if (existente != null && existente.isNotEmpty) {
      return existente;
    }

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final nuevaClave = base64UrlEncode(bytes);

    await _storage.escribir(_claveStorage, nuevaClave);
    return nuevaClave;
  }
}


import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Interfaz para almacenamiento seguro de pares clave-valor.
abstract class AlmacenamientoSeguro {
  Future<String?> leer(String clave);
  Future<void> escribir(String clave, String valor);
  Future<void> borrar(String clave);
  Future<void> borrarTodo();
}

/// Implementación real que usa el hardware o almacén protegido del SO vía FlutterSecureStorage.
class SecureStorageImpl implements AlmacenamientoSeguro {
  final FlutterSecureStorage _storage;

  SecureStorageImpl([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<String?> leer(String clave) => _storage.read(key: clave);

  @override
  Future<void> escribir(String clave, String valor) =>
      _storage.write(key: clave, value: valor);

  @override
  Future<void> borrar(String clave) => _storage.delete(key: clave);

  @override
  Future<void> borrarTodo() => _storage.deleteAll();
}

/// Implementación en memoria para tests unitarios sin canales de plataforma.
class MemoriaSecureStorage implements AlmacenamientoSeguro {
  final Map<String, String> _datos = {};

  @override
  Future<String?> leer(String clave) async => _datos[clave];

  @override
  Future<void> escribir(String clave, String valor) async {
    _datos[clave] = valor;
  }

  @override
  Future<void> borrar(String clave) async {
    _datos.remove(clave);
  }

  @override
  Future<void> borrarTodo() async {
    _datos.clear();
  }
}


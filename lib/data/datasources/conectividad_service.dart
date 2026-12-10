import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConectividadService {
  Future<bool> hayConexion();
  Stream<bool> get alCambiarConexion;
}

class ConectividadServiceImpl implements ConectividadService {
  final Connectivity _connectivity;

  ConectividadServiceImpl([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  @override
  Future<bool> hayConexion() async {
    final resultados = await _connectivity.checkConnectivity();
    return _tieneRed(resultados);
  }

  @override
  Stream<bool> get alCambiarConexion {
    return _connectivity.onConnectivityChanged.map(_tieneRed);
  }

  bool _tieneRed(List<ConnectivityResult> resultados) {
    return resultados.any((r) => r != ConnectivityResult.none);
  }
}

/// Implementación para tests con estado simulable.
class MockConectividadService implements ConectividadService {
  bool conectado;

  MockConectividadService({this.conectado = true});

  @override
  Future<bool> hayConexion() async => conectado;

  @override
  Stream<bool> get alCambiarConexion => Stream.value(conectado);
}


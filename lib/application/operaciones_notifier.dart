import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/dinero.dart';
import '../domain/cartera/cartera_calculator.dart';
import '../domain/entidades.dart';
import '../domain/enums.dart';
import 'auth_notifier.dart';
import 'providers.dart';

class OperacionesNotifier extends AsyncNotifier<List<Operacion>> {
  @override
  Future<List<Operacion>> build() async {
    final sesion = ref.watch(sesionNotifierProvider).value;
    if (sesion == null) return const [];

    final repo = ref.watch(operacionesRepositoryProvider);
    return repo.obtenerOperacionesUsuario(sesion.usuarioId);
  }

  /// Registra una nueva compra o venta para el usuario actual.
  Future<Operacion> crearOperacion({
    required TipoOperacion tipo,
    required CasaDolar casa,
    required Dinero cantidad,
    required Dinero precio,
    DateTime? fecha,
  }) async {
    final sesion = ref.read(sesionNotifierProvider).value;
    if (sesion == null) {
      throw StateError('No hay una sesión activa para registrar la operación.');
    }

    final repo = ref.read(operacionesRepositoryProvider);
    final nueva = await repo.crearOperacion(
      usuarioId: sesion.usuarioId,
      tipo: tipo,
      casa: casa,
      cantidad: cantidad,
      precio: precio,
      fecha: fecha,
    );

    // Refrescamos la lista de operaciones
    ref.invalidateSelf();
    await future;
    return nueva;
  }

  /// Verifica si borrar una operación rompería la consistencia de ventas posteriores.
  Future<List<InconsistenciaOperacion>> verificarInconsistenciasAlBorrar(
    int operacionId,
  ) async {
    final sesion = ref.read(sesionNotifierProvider).value;
    if (sesion == null) return const [];

    final repo = ref.read(operacionesRepositoryProvider);
    return repo.verificarInconsistenciasAlBorrar(
      id: operacionId,
      usuarioId: sesion.usuarioId,
    );
  }

  /// Elimina una operación y actualiza el estado.
  Future<void> eliminarOperacion(int operacionId) async {
    final sesion = ref.read(sesionNotifierProvider).value;
    if (sesion == null) return;

    final repo = ref.read(operacionesRepositoryProvider);
    await repo.eliminarOperacion(
      id: operacionId,
      usuarioId: sesion.usuarioId,
    );

    ref.invalidateSelf();
    await future;
  }
}

final operacionesNotifierProvider =
    AsyncNotifierProvider<OperacionesNotifier, List<Operacion>>(
  OperacionesNotifier.new,
);


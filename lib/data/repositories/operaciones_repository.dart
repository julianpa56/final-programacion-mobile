import '../../core/dinero.dart';
import '../../domain/cartera/cartera_calculator.dart';
import '../../domain/cartera/estadisticas_cartera.dart';
import '../../domain/cartera/resumen_cartera.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';
import '../db/app_database.dart';
import '../db/daos/operaciones_dao.dart';

class ValidacionOperacionException implements Exception {
  final String mensaje;
  const ValidacionOperacionException(this.mensaje);

  @override
  String toString() => mensaje;
}

abstract class OperacionesRepository {
  Future<Operacion> crearOperacion({
    required int usuarioId,
    required TipoOperacion tipo,
    required CasaDolar casa,
    required Dinero cantidad,
    required Dinero precio,
    DateTime? fecha,
  });

  Future<List<Operacion>> obtenerOperacionesUsuario(int usuarioId);

  Future<List<InconsistenciaOperacion>> verificarInconsistenciasAlBorrar({
    required int id,
    required int usuarioId,
  });

  Future<void> eliminarOperacion({
    required int id,
    required int usuarioId,
  });

  Future<ResumenCartera> obtenerResumenCartera({
    required int usuarioId,
    required Map<CasaDolar, Dinero?> preciosActualesCompra,
  });

  Future<EstadisticasCartera> obtenerEstadisticas({
    required int usuarioId,
  });
}

class OperacionesRepositoryImpl implements OperacionesRepository {
  final OperacionesDao operacionesDao;
  final CarteraCalculator calculator;

  const OperacionesRepositoryImpl({
    required this.operacionesDao,
    this.calculator = const CarteraCalculator(),
  });

  @override
  Future<Operacion> crearOperacion({
    required int usuarioId,
    required TipoOperacion tipo,
    required CasaDolar casa,
    required Dinero cantidad,
    required Dinero precio,
    DateTime? fecha,
  }) async {
    if (cantidad.centavos <= 0) {
      throw const ValidacionOperacionException(
        'La cantidad de dólares debe ser mayor a cero.',
      );
    }
    if (precio.centavos <= 0) {
      throw const ValidacionOperacionException(
        'El precio en pesos debe ser mayor a cero.',
      );
    }

    final fechaOperacion = fecha ?? DateTime.now();

    // Si es venta, validamos disponibilidad de stock
    if (tipo == TipoOperacion.venta) {
      final operacionesExistentes = await obtenerOperacionesUsuario(usuarioId);
      calculator.validarVenta(
        operaciones: operacionesExistentes,
        casa: casa,
        cantidadVenta: cantidad,
        fechaVenta: fechaOperacion,
      );
    }

    final id = await operacionesDao.insertarOperacion(
      usuarioId: usuarioId,
      tipo: tipo,
      casa: casa,
      cantidadCentavos: cantidad.centavos,
      precioCentavos: precio.centavos,
      fecha: fechaOperacion,
    );

    return Operacion(
      id: id,
      usuarioId: usuarioId,
      tipo: tipo,
      casa: casa,
      cantidad: cantidad,
      precio: precio,
      fecha: fechaOperacion,
    );
  }

  @override
  Future<List<Operacion>> obtenerOperacionesUsuario(int usuarioId) async {
    final filas = await operacionesDao.obtenerOperacionesUsuario(usuarioId);
    return filas.map(_mapearOperacion).toList();
  }

  @override
  Future<List<InconsistenciaOperacion>> verificarInconsistenciasAlBorrar({
    required int id,
    required int usuarioId,
  }) async {
    final operaciones = await obtenerOperacionesUsuario(usuarioId);
    return calculator.validarConsistenciaTrasBorrado(
      operacionesActuales: operaciones,
      operacionIdABorrar: id,
    );
  }

  @override
  Future<void> eliminarOperacion({
    required int id,
    required int usuarioId,
  }) async {
    await operacionesDao.eliminarOperacion(
      id: id,
      usuarioId: usuarioId,
    );
  }

  @override
  Future<ResumenCartera> obtenerResumenCartera({
    required int usuarioId,
    required Map<CasaDolar, Dinero?> preciosActualesCompra,
  }) async {
    final operaciones = await obtenerOperacionesUsuario(usuarioId);
    return calculator.calcularResumen(
      operaciones: operaciones,
      preciosActualesCompra: preciosActualesCompra,
    );
  }

  @override
  Future<EstadisticasCartera> obtenerEstadisticas({
    required int usuarioId,
  }) async {
    final operaciones = await obtenerOperacionesUsuario(usuarioId);
    return calculator.calcularEstadisticas(operaciones);
  }

  Operacion _mapearOperacion(OperacionRow fila) {
    return Operacion(
      id: fila.id,
      usuarioId: fila.usuarioId,
      tipo: fila.tipo,
      casa: fila.casa,
      cantidad: Dinero(fila.cantidadCentavos),
      precio: Dinero(fila.precioCentavos),
      fecha: fila.fecha,
    );
  }
}


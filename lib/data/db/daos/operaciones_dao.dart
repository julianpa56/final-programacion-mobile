import 'package:drift/drift.dart';
import '../../../domain/enums.dart';
import '../app_database.dart';
import '../tablas.dart';

part 'operaciones_dao.g.dart';

@DriftAccessor(tables: [Operaciones])
class OperacionesDao extends DatabaseAccessor<AppDatabase>
    with _$OperacionesDaoMixin {
  OperacionesDao(super.db);

  /// Inserta una nueva operación para el usuario.
  Future<int> insertarOperacion({
    required int usuarioId,
    required TipoOperacion tipo,
    required CasaDolar casa,
    required int cantidadCentavos,
    required int precioCentavos,
    required DateTime fecha,
  }) {
    return into(operaciones).insert(
      OperacionesCompanion.insert(
        usuarioId: usuarioId,
        tipo: tipo,
        casa: casa,
        cantidadCentavos: cantidadCentavos,
        precioCentavos: precioCentavos,
        fecha: fecha,
      ),
    );
  }

  /// Obtiene todas las operaciones de un usuario ordenadas por fecha y luego por id.
  Future<List<OperacionRow>> obtenerOperacionesUsuario(int usuarioId) {
    return (select(operaciones)
          ..where((o) => o.usuarioId.equals(usuarioId))
          ..orderBy([
            (o) => OrderingTerm.asc(o.fecha),
            (o) => OrderingTerm.asc(o.id),
          ]))
        .get();
  }

  /// Obtiene las operaciones de un usuario filtradas por casa.
  Future<List<OperacionRow>> obtenerOperacionesPorCasa({
    required int usuarioId,
    required CasaDolar casa,
  }) {
    return (select(operaciones)
          ..where((o) => o.usuarioId.equals(usuarioId) & o.casa.equalsValue(casa))
          ..orderBy([
            (o) => OrderingTerm.asc(o.fecha),
            (o) => OrderingTerm.asc(o.id),
          ]))
        .get();
  }

  /// Obtiene una operación por su id y usuario.
  Future<OperacionRow?> obtenerPorId({
    required int id,
    required int usuarioId,
  }) {
    return (select(operaciones)
          ..where((o) => o.id.equals(id) & o.usuarioId.equals(usuarioId)))
        .getSingleOrNull();
  }

  /// Elimina una operación garantizando que pertenezca al usuario.
  Future<int> eliminarOperacion({
    required int id,
    required int usuarioId,
  }) {
    return (delete(operaciones)
          ..where((o) => o.id.equals(id) & o.usuarioId.equals(usuarioId)))
        .go();
  }
}


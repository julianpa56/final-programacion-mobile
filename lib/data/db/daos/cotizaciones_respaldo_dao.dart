import 'package:drift/drift.dart';
import '../../../domain/entidades.dart';
import '../../../domain/enums.dart';
import '../app_database.dart';
import '../tablas.dart';

part 'cotizaciones_respaldo_dao.g.dart';

@DriftAccessor(tables: [CotizacionesRespaldo])
class CotizacionesRespaldoDao extends DatabaseAccessor<AppDatabase>
    with _$CotizacionesRespaldoDaoMixin {
  CotizacionesRespaldoDao(super.db);

  /// Guarda o actualiza el respaldo de las cotizaciones en SQLite (upsert por PK casa).
  Future<void> guardarRespaldo(List<Cotizacion> cotizaciones) async {
    await batch((b) {
      for (final cot in cotizaciones) {
        b.insert(
          cotizacionesRespaldo,
          CotizacionesRespaldoCompanion.insert(
            casa: cot.casa,
            compraCentavos: Value(cot.compra?.centavos),
            ventaCentavos: Value(cot.venta?.centavos),
            fechaActualizacion: Value(cot.fechaActualizacion),
            guardadoEn: cot.capturadoEn,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  /// Obtiene todos los respaldos guardados.
  Future<List<CotizacionRespaldoRow>> obtenerTodos() {
    return select(cotizacionesRespaldo).get();
  }

  /// Obtiene el respaldo de una casa específica.
  Future<CotizacionRespaldoRow?> obtenerPorCasa(CasaDolar casa) {
    return (select(cotizacionesRespaldo)..where((c) => c.casa.equalsValue(casa)))
        .getSingleOrNull();
  }
}


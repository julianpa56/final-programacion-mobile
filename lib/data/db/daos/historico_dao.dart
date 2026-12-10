import 'package:drift/drift.dart';
import '../../../domain/enums.dart';
import '../app_database.dart';
import '../tablas.dart';

part 'historico_dao.g.dart';

@DriftAccessor(tables: [HistoricoCotizaciones])
class HistoricoDao extends DatabaseAccessor<AppDatabase>
    with _$HistoricoDaoMixin {
  HistoricoDao(super.db);

  /// Inserta una captura histórica de cotización.
  Future<int> insertarCaptura({
    required CasaDolar casa,
    int? compraCentavos,
    int? ventaCentavos,
    required DateTime capturadoEn,
    bool esDemo = false,
  }) {
    return into(historicoCotizaciones).insert(
      HistoricoCotizacionesCompanion.insert(
        casa: casa,
        compraCentavos: Value(compraCentavos),
        ventaCentavos: Value(ventaCentavos),
        capturadoEn: capturadoEn,
        esDemo: Value(esDemo),
      ),
    );
  }

  /// Inserta un lote de capturas históricas (usado para datos demo o capturas múltiples).
  Future<void> insertarLote(List<HistoricoCotizacionesCompanion> capturas) async {
    await batch((b) {
      b.insertAll(historicoCotizaciones, capturas);
    });
  }

  /// Obtiene la fecha de la última captura no-demo para una casa determinada.
  Future<DateTime?> obtenerUltimaFechaCaptura(CasaDolar casa) async {
    final query = select(historicoCotizaciones)
      ..where((h) => h.casa.equalsValue(casa) & h.esDemo.equals(false))
      ..orderBy([(h) => OrderingTerm.desc(h.capturadoEn)])
      ..limit(1);

    final resultado = await query.getSingleOrNull();
    return resultado?.capturadoEn;
  }

  /// Obtiene el histórico de cotizaciones de una casa a partir de una fecha límite.
  Future<List<HistoricoCotizacionRow>> obtenerHistorico({
    required CasaDolar casa,
    required DateTime desde,
    bool incluirDemo = true,
  }) {
    final query = select(historicoCotizaciones)
      ..where((h) {
        var filtro = h.casa.equalsValue(casa) & h.capturadoEn.isBiggerOrEqualValue(desde);
        if (!incluirDemo) {
          filtro = filtro & h.esDemo.equals(false);
        }
        return filtro;
      })
      ..orderBy([(h) => OrderingTerm.asc(h.capturadoEn)]);

    return query.get();
  }

  /// Borra todos los registros marcados como demo.
  Future<int> borrarDatosDemo() {
    return (delete(historicoCotizaciones)..where((h) => h.esDemo.equals(true)))
        .go();
  }
}


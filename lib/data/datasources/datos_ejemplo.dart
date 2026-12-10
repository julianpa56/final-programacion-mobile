import 'package:drift/drift.dart';
import '../../core/reloj.dart';
import '../../domain/enums.dart';
import '../db/app_database.dart';
import '../db/daos/historico_dao.dart';

class DatosEjemploService {
  final HistoricoDao historicoDao;
  final Reloj reloj;

  const DatosEjemploService({
    required this.historicoDao,
    this.reloj = relojSistema,
  });

  /// Genera y guarda en SQLite datos de muestra para las últimas 48 horas (cada 1 hora)
  /// para Oficial, Blue, MEP (Bolsa) y CCL con fluctuaciones realistas y `esDemo = true`.
  Future<void> cargarDatosDemo48Horas() async {
    final ahora = reloj();
    final capturas = <HistoricoCotizacionesCompanion>[];

    // Precios base en pesos para la simulación
    final bases = <CasaDolar, double>{
      CasaDolar.oficial: 1040.0,
      CasaDolar.blue: 1220.0,
      CasaDolar.bolsa: 1180.0,
      CasaDolar.contadoconliqui: 1210.0,
      CasaDolar.tarjeta: 1664.0,
      CasaDolar.mayorista: 1020.0,
      CasaDolar.cripto: 1225.0,
    };

    // Generamos 48 puntos (uno por hora)
    for (var h = 48; h >= 0; h--) {
      final fechaPunto = ahora.subtract(Duration(hours: h));
      final factorVariacion = (h % 5 - 2) * 1.5; // variación suave entre -3 y +3

      for (final casa in CasaDolar.values) {
        final base = bases[casa] ?? 1100.0;
        final spreadBase = casa == CasaDolar.blue ? 20.0 : 5.0;

        final venta = base + factorVariacion + (48 - h) * 0.2;
        final compra = venta - spreadBase;

        final compraCentavos = (compra * 100).round();
        final ventaCentavos = (venta * 100).round();

        capturas.add(
          HistoricoCotizacionesCompanion.insert(
            casa: casa,
            compraCentavos: Value(compraCentavos),
            ventaCentavos: Value(ventaCentavos),
            capturadoEn: fechaPunto,
            esDemo: const Value(true),
          ),
        );
      }
    }

    await historicoDao.insertarLote(capturas);
  }

  /// Elimina todas las cotizaciones del histórico marcadas con `esDemo = true`.
  Future<int> limpiarDatosDemo() {
    return historicoDao.borrarDatosDemo();
  }
}


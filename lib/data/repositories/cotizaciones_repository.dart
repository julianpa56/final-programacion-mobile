import '../../core/dinero.dart';
import '../../core/reloj.dart';
import '../../domain/entidades.dart';
import '../../domain/enums.dart';
import '../datasources/cache_cotizaciones.dart';
import '../datasources/conectividad_service.dart';
import '../datasources/dolar_api_client.dart';
import '../db/daos/cotizaciones_respaldo_dao.dart';
import '../db/daos/historico_dao.dart';
import 'ajustes_repository.dart';

abstract class CotizacionesRepository {
  Future<List<Cotizacion>> obtenerCotizaciones({bool forzarRefresco = false});
  Future<Cotizacion?> obtenerCotizacionPorCasa(CasaDolar casa);
  Future<List<HistoricoPunto>> obtenerHistorico({
    required CasaDolar casa,
    required Duration rango,
    bool incluirDemo = true,
  });
}

class HistoricoPunto {
  final DateTime fecha;
  final Dinero? compra;
  final Dinero? venta;
  final bool esDemo;

  const HistoricoPunto({
    required this.fecha,
    this.compra,
    this.venta,
    required this.esDemo,
  });
}

class CotizacionesRepositoryImpl implements CotizacionesRepository {
  final DolarApiClient apiClient;
  final CacheCotizaciones cache;
  final CotizacionesRespaldoDao respaldoDao;
  final HistoricoDao historicoDao;
  final AjustesRepository ajustesRepository;
  final ConectividadService conectividadService;
  final Reloj reloj;

  CotizacionesRepositoryImpl({
    required this.apiClient,
    required this.cache,
    required this.respaldoDao,
    required this.historicoDao,
    required this.ajustesRepository,
    required this.conectividadService,
    this.reloj = relojSistema,
  });

  @override
  Future<List<Cotizacion>> obtenerCotizaciones({
    bool forzarRefresco = false,
  }) async {
    // 1. Verificamos consentimiento de internet
    final consentimiento =
        await ajustesRepository.obtenerConsentimientoInternet();
    final tieneConsentimiento = consentimiento == true;

    // 2. Verificamos conectividad
    final hayRed = await conectividadService.hayConexion();

    // Si el usuario rechazó el consentimiento o no hay internet, usamos respaldo offline
    if (!tieneConsentimiento || !hayRed) {
      return _obtenerDesdeRespaldo();
    }

    // 3. Revisamos caché en memoria si no se forzó el refresco
    if (!forzarRefresco) {
      final desdeCache = cache.obtener();
      if (desdeCache != null && desdeCache.isNotEmpty) {
        return desdeCache;
      }
    }

    // 4. Consultamos API en vivo
    try {
      final cotizacionesApi = await apiClient.obtenerCotizaciones();

      // Guardamos en memoria
      cache.guardar(cotizacionesApi);

      // Guardamos respaldo en SQLite
      await respaldoDao.guardarRespaldo(cotizacionesApi);

      // Guardamos foto histórica si pasaron N minutos
      await _capturarHistoricoSiCorresponde(cotizacionesApi);

      return cotizacionesApi;
    } catch (_) {
      // 5. Ante cualquier falla de API o timeout, recurrimos al respaldo
      final respaldo = await _obtenerDesdeRespaldo();
      if (respaldo.isNotEmpty) {
        return respaldo;
      }
      rethrow;
    }
  }

  @override
  Future<Cotizacion?> obtenerCotizacionPorCasa(CasaDolar casa) async {
    final todas = await obtenerCotizaciones();
    for (final cot in todas) {
      if (cot.casa == casa) return cot;
    }

    // Si no vino en la lista, buscamos en el respaldo de esa casa
    final fila = await respaldoDao.obtenerPorCasa(casa);
    if (fila == null) return null;

    return Cotizacion(
      casa: fila.casa,
      nombre: fila.casa.etiqueta,
      compra: fila.compraCentavos != null ? Dinero(fila.compraCentavos!) : null,
      venta: fila.ventaCentavos != null ? Dinero(fila.ventaCentavos!) : null,
      fechaActualizacion: fila.fechaActualizacion,
      origen: OrigenDato.respaldo,
      desactualizada: true,
      capturadoEn: fila.guardadoEn,
    );
  }

  @override
  Future<List<HistoricoPunto>> obtenerHistorico({
    required CasaDolar casa,
    required Duration rango,
    bool incluirDemo = true,
  }) async {
    final ahora = reloj();
    final desde = ahora.subtract(rango);

    final filas = await historicoDao.obtenerHistorico(
      casa: casa,
      desde: desde,
      incluirDemo: incluirDemo,
    );

    return filas.map((f) {
      return HistoricoPunto(
        fecha: f.capturadoEn,
        compra: f.compraCentavos != null ? Dinero(f.compraCentavos!) : null,
        venta: f.ventaCentavos != null ? Dinero(f.ventaCentavos!) : null,
        esDemo: f.esDemo,
      );
    }).toList();
  }

  Future<List<Cotizacion>> _obtenerDesdeRespaldo() async {
    final filas = await respaldoDao.obtenerTodos();
    return filas.map((f) {
      return Cotizacion(
        casa: f.casa,
        nombre: f.casa.etiqueta,
        compra: f.compraCentavos != null ? Dinero(f.compraCentavos!) : null,
        venta: f.ventaCentavos != null ? Dinero(f.ventaCentavos!) : null,
        fechaActualizacion: f.fechaActualizacion,
        origen: OrigenDato.respaldo,
        desactualizada: true,
        capturadoEn: f.guardadoEn,
      );
    }).toList();
  }

  Future<void> _capturarHistoricoSiCorresponde(
    List<Cotizacion> cotizaciones,
  ) async {
    final intervaloMinutos =
        await ajustesRepository.obtenerIntervaloHistoricoMinutos();
    final intervaloDuration = Duration(minutes: intervaloMinutos);
    final ahora = reloj();

    for (final cot in cotizaciones) {
      final ultimaFecha =
          await historicoDao.obtenerUltimaFechaCaptura(cot.casa);

      final debeCapturar = ultimaFecha == null ||
          ahora.difference(ultimaFecha) >= intervaloDuration;

      if (debeCapturar) {
        await historicoDao.insertarCaptura(
          casa: cot.casa,
          compraCentavos: cot.compra?.centavos,
          ventaCentavos: cot.venta?.centavos,
          capturadoEn: ahora,
          esDemo: false,
        );
      }
    }
  }
}


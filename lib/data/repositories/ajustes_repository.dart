import '../datasources/datos_ejemplo.dart';
import '../db/daos/ajustes_dao.dart';

abstract class AjustesRepository {
  Future<bool?> obtenerConsentimientoInternet();
  Future<void> guardarConsentimientoInternet(bool consentido);

  Future<int> obtenerIntervaloHistoricoMinutos();
  Future<void> guardarIntervaloHistoricoMinutos(int minutos);

  Future<void> cargarDatosEjemplo();
  Future<void> eliminarDatosEjemplo();
}

class AjustesRepositoryImpl implements AjustesRepository {
  static const String claveConsentimiento = 'consentimiento_internet';
  static const String claveIntervaloHistorico = 'intervalo_historico_minutos';
  static const int intervaloDefaultMinutos = 5;

  final AjustesDao ajustesDao;
  final DatosEjemploService datosEjemploService;

  const AjustesRepositoryImpl({
    required this.ajustesDao,
    required this.datosEjemploService,
  });

  @override
  Future<bool?> obtenerConsentimientoInternet() async {
    final valor = await ajustesDao.obtenerAjuste(claveConsentimiento);
    if (valor == null) return null;
    return valor == 'true';
  }

  @override
  Future<void> guardarConsentimientoInternet(bool consentido) async {
    await ajustesDao.guardarAjuste(
      claveConsentimiento,
      consentido ? 'true' : 'false',
    );
  }

  @override
  Future<int> obtenerIntervaloHistoricoMinutos() async {
    final valor = await ajustesDao.obtenerAjuste(claveIntervaloHistorico);
    if (valor == null) return intervaloDefaultMinutos;
    return int.tryParse(valor) ?? intervaloDefaultMinutos;
  }

  @override
  Future<void> guardarIntervaloHistoricoMinutos(int minutos) async {
    final normalizado = minutos < 1 ? 1 : minutos;
    await ajustesDao.guardarAjuste(
      claveIntervaloHistorico,
      normalizado.toString(),
    );
  }

  @override
  Future<void> cargarDatosEjemplo() =>
      datosEjemploService.cargarDatosDemo48Horas();

  @override
  Future<void> eliminarDatosEjemplo() =>
      datosEjemploService.limpiarDatosDemo();
}


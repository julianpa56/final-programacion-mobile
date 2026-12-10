import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:dolar_app/data/datasources/cache_cotizaciones.dart';
import 'package:dolar_app/data/datasources/conectividad_service.dart';
import 'package:dolar_app/data/datasources/datos_ejemplo.dart';
import 'package:dolar_app/data/datasources/dolar_api_client.dart';
import 'package:dolar_app/data/db/app_database.dart';
import 'package:dolar_app/data/repositories/ajustes_repository.dart';
import 'package:dolar_app/data/repositories/cotizaciones_repository.dart';
import 'package:dolar_app/domain/enums.dart';

void main() {
  late AppDatabase db;
  late DateTime tiempoSimulado;
  late CacheCotizaciones cache;
  late MockConectividadService conectividadService;
  late AjustesRepositoryImpl ajustesRepository;
  late DatosEjemploService datosEjemploService;

  const jsonRespuesta = '''
  [
    {
      "moneda": "USD",
      "casa": "blue",
      "nombre": "Blue",
      "compra": 1200.0,
      "venta": 1220.0,
      "fechaActualizacion": "2026-11-10T12:00:00.000Z"
    },
    {
      "moneda": "USD",
      "casa": "oficial",
      "nombre": "Oficial",
      "compra": 1020.0,
      "venta": 1060.0,
      "fechaActualizacion": "2026-11-10T12:00:00.000Z"
    }
  ]
  ''';

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
    tiempoSimulado = DateTime(2026, 11, 10, 10, 0, 0);
    cache = CacheCotizaciones(reloj: () => tiempoSimulado);
    conectividadService = MockConectividadService(conectado: true);
    datosEjemploService = DatosEjemploService(
      historicoDao: db.historicoDao,
      reloj: () => tiempoSimulado,
    );
    ajustesRepository = AjustesRepositoryImpl(
      ajustesDao: db.ajustesDao,
      datosEjemploService: datosEjemploService,
    );
  });

  tearDown(() async {
    await db.close();
  });

  CotizacionesRepositoryImpl crearRepositorio({
    required http.Client httpClient,
  }) {
    final apiClient = DolarApiClient(
      client: httpClient,
      reloj: () => tiempoSimulado,
    );
    return CotizacionesRepositoryImpl(
      apiClient: apiClient,
      cache: cache,
      respaldoDao: db.cotizacionesRespaldoDao,
      historicoDao: db.historicoDao,
      ajustesRepository: ajustesRepository,
      conectividadService: conectividadService,
      reloj: () => tiempoSimulado,
    );
  }

  group('CotizacionesRepository (Caché, Respaldo, Histórico)', () {
    test('primera consulta con consentimiento guarda en caché y respaldo', () async {
      await ajustesRepository.guardarConsentimientoInternet(true);

      var llamadasHttp = 0;
      final mockClient = MockClient((request) async {
        llamadasHttp++;
        return http.Response(jsonRespuesta, 200, headers: {'content-type': 'application/json'});
      });

      final repo = crearRepositorio(httpClient: mockClient);
      final resultado = await repo.obtenerCotizaciones();

      expect(llamadasHttp, equals(1));
      expect(resultado.length, equals(2));
      expect(resultado.first.origen, equals(OrigenDato.api));

      // Verificamos que se persistió en SQLite el respaldo
      final respaldos = await db.cotizacionesRespaldoDao.obtenerTodos();
      expect(respaldos.length, equals(2));
    });

    test('segunda consulta dentro de 60 segundos devuelve caché sin llamar HTTP', () async {
      await ajustesRepository.guardarConsentimientoInternet(true);

      var llamadasHttp = 0;
      final mockClient = MockClient((request) async {
        llamadasHttp++;
        return http.Response(jsonRespuesta, 200, headers: {'content-type': 'application/json'});
      });

      final repo = crearRepositorio(httpClient: mockClient);
      await repo.obtenerCotizaciones();

      // Avanzamos 30 segundos
      tiempoSimulado = tiempoSimulado.add(const Duration(seconds: 30));

      final resultadoCache = await repo.obtenerCotizaciones();
      expect(llamadasHttp, equals(1)); // No incrementó
      expect(resultadoCache.first.origen, equals(OrigenDato.cache));
    });

    test('tras 61 segundos la caché expira y vuelve a consultar la API', () async {
      await ajustesRepository.guardarConsentimientoInternet(true);

      var llamadasHttp = 0;
      final mockClient = MockClient((request) async {
        llamadasHttp++;
        return http.Response(jsonRespuesta, 200, headers: {'content-type': 'application/json'});
      });

      final repo = crearRepositorio(httpClient: mockClient);
      await repo.obtenerCotizaciones();

      // Avanzamos 61 segundos
      tiempoSimulado = tiempoSimulado.add(const Duration(seconds: 61));

      final resultadoApi = await repo.obtenerCotizaciones();
      expect(llamadasHttp, equals(2));
      expect(resultadoApi.first.origen, equals(OrigenDato.api));
    });

    test('si la API falla, recurre a los datos de respaldo en SQLite', () async {
      await ajustesRepository.guardarConsentimientoInternet(true);

      // Primero guardamos datos buenos
      final clientOk = MockClient((request) async => http.Response(jsonRespuesta, 200));
      final repoOk = crearRepositorio(httpClient: clientOk);
      await repoOk.obtenerCotizaciones();

      // Limpiamos caché en memoria para forzar consulta
      cache.limpiar();

      // Ahora el servidor se cae (500)
      final clientError = MockClient((request) async => http.Response('Error', 500));
      final repoError = crearRepositorio(httpClient: clientError);

      final resultadoRespaldo = await repoError.obtenerCotizaciones();
      expect(resultadoRespaldo.length, equals(2));
      expect(resultadoRespaldo.first.origen, equals(OrigenDato.respaldo));
      expect(resultadoRespaldo.first.desactualizada, isTrue);
    });

    test('si no hay consentimiento de internet, usa respaldo sin llamar a la red', () async {
      await ajustesRepository.guardarConsentimientoInternet(false);

      var llamadasHttp = 0;
      final mockClient = MockClient((request) async {
        llamadasHttp++;
        return http.Response(jsonRespuesta, 200);
      });

      final repo = crearRepositorio(httpClient: mockClient);
      final resultado = await repo.obtenerCotizaciones();

      expect(llamadasHttp, equals(0)); // Ninguna llamada
      expect(resultado, isEmpty); // Todavía no había respaldo guardado
    });

    test('guarda histórico respetando el intervalo de 5 minutos', () async {
      await ajustesRepository.guardarConsentimientoInternet(true);

      final mockClient = MockClient((request) async => http.Response(jsonRespuesta, 200));
      final repo = crearRepositorio(httpClient: mockClient);

      // Captura inicial a t = 0
      await repo.obtenerCotizaciones();

      var historicoBlue = await db.historicoDao.obtenerHistorico(
        casa: CasaDolar.blue,
        desde: tiempoSimulado.subtract(const Duration(hours: 1)),
      );
      expect(historicoBlue.length, equals(1));

      // Avanzamos 3 minutos y forzamos refresco (no pasaron los 5 minutos)
      tiempoSimulado = tiempoSimulado.add(const Duration(minutes: 3));
      cache.limpiar();
      await repo.obtenerCotizaciones(forzarRefresco: true);

      historicoBlue = await db.historicoDao.obtenerHistorico(
        casa: CasaDolar.blue,
        desde: tiempoSimulado.subtract(const Duration(hours: 1)),
      );
      expect(historicoBlue.length, equals(1)); // No se duplicó

      // Avanzamos 3 minutos más (total 6 minutos desde la primera)
      tiempoSimulado = tiempoSimulado.add(const Duration(minutes: 3));
      cache.limpiar();
      await repo.obtenerCotizaciones(forzarRefresco: true);

      historicoBlue = await db.historicoDao.obtenerHistorico(
        casa: CasaDolar.blue,
        desde: tiempoSimulado.subtract(const Duration(hours: 1)),
      );
      expect(historicoBlue.length, equals(2)); // Se guardó la segunda foto
    });

    test('datos de ejemplo generan 48 horas con esDemo = true y se pueden limpiar', () async {
      await ajustesRepository.cargarDatosEjemplo();

      final historico = await db.historicoDao.obtenerHistorico(
        casa: CasaDolar.blue,
        desde: tiempoSimulado.subtract(const Duration(hours: 50)),
      );

      expect(historico.length, greaterThanOrEqualTo(48));
      expect(historico.every((h) => h.esDemo), isTrue);

      // Limpiamos los datos de prueba
      await ajustesRepository.eliminarDatosEjemplo();
      final historicoLimpio = await db.historicoDao.obtenerHistorico(
        casa: CasaDolar.blue,
        desde: tiempoSimulado.subtract(const Duration(hours: 50)),
      );
      expect(historicoLimpio, isEmpty);
    });
  });
}


import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/reloj.dart';
import '../data/datasources/almacenamiento_seguro.dart';
import '../data/datasources/cache_cotizaciones.dart';
import '../data/datasources/clave_firma_service.dart';
import '../data/datasources/conectividad_service.dart';
import '../data/datasources/datos_ejemplo.dart';
import '../data/datasources/dolar_api_client.dart';
import '../data/datasources/hash_service.dart';
import '../data/datasources/jwt_service.dart';
import '../data/datasources/sesion_storage.dart';
import '../data/db/app_database.dart';
import '../data/repositories/ajustes_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/cotizaciones_repository.dart';
import '../data/repositories/operaciones_repository.dart';

/// Provider singleton de la base de datos SQLite Drift.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Provider de almacenamiento seguro (FlutterSecureStorage).
final secureStorageProvider = Provider<AlmacenamientoSeguro>((ref) {
  return SecureStorageImpl();
});

/// Provider del reloj del sistema (inyectable en tests).
final relojProvider = Provider<Reloj>((ref) {
  return relojSistema;
});

/// Provider del servicio de conectividad.
final conectividadServiceProvider = Provider<ConectividadService>((ref) {
  return ConectividadServiceImpl();
});

/// Provider del servicio de hash BCrypt.
final hashServiceProvider = Provider<HashService>((ref) {
  return const HashService();
});

/// Provider del servicio de clave de firma JWT.
final claveFirmaServiceProvider = Provider<ClaveFirmaService>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return ClaveFirmaService(storage);
});

/// Provider del servicio de JWT.
final jwtServiceProvider = Provider<JwtService>((ref) {
  final reloj = ref.watch(relojProvider);
  return JwtService(reloj: reloj);
});

/// Provider del almacenamiento de sesión.
final sesionStorageProvider = Provider<SesionStorage>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return SesionStorage(storage);
});

/// Provider del cliente HTTP de DolarApi.
final dolarApiClientProvider = Provider<DolarApiClient>((ref) {
  final reloj = ref.watch(relojProvider);
  return DolarApiClient(reloj: reloj);
});

/// Provider de caché en memoria de cotizaciones (60 segundos).
final cacheCotizacionesProvider = Provider<CacheCotizaciones>((ref) {
  final reloj = ref.watch(relojProvider);
  return CacheCotizaciones(reloj: reloj);
});

/// Provider del generador de datos de ejemplo.
final datosEjemploServiceProvider = Provider<DatosEjemploService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final reloj = ref.watch(relojProvider);
  return DatosEjemploService(historicoDao: db.historicoDao, reloj: reloj);
});

/// Provider del repositorio de autenticación.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final hashService = ref.watch(hashServiceProvider);
  final claveFirmaService = ref.watch(claveFirmaServiceProvider);
  final jwtService = ref.watch(jwtServiceProvider);
  final sesionStorage = ref.watch(sesionStorageProvider);

  return AuthRepositoryImpl(
    usuariosDao: db.usuariosDao,
    hashService: hashService,
    claveFirmaService: claveFirmaService,
    jwtService: jwtService,
    sesionStorage: sesionStorage,
  );
});

/// Provider del repositorio de ajustes.
final ajustesRepositoryProvider = Provider<AjustesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final datosEjemplo = ref.watch(datosEjemploServiceProvider);
  return AjustesRepositoryImpl(
    ajustesDao: db.ajustesDao,
    datosEjemploService: datosEjemplo,
  );
});

/// Provider del repositorio de cotizaciones.
final cotizacionesRepositoryProvider = Provider<CotizacionesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final apiClient = ref.watch(dolarApiClientProvider);
  final cache = ref.watch(cacheCotizacionesProvider);
  final ajustesRepo = ref.watch(ajustesRepositoryProvider);
  final conectividad = ref.watch(conectividadServiceProvider);
  final reloj = ref.watch(relojProvider);

  return CotizacionesRepositoryImpl(
    apiClient: apiClient,
    cache: cache,
    respaldoDao: db.cotizacionesRespaldoDao,
    historicoDao: db.historicoDao,
    ajustesRepository: ajustesRepo,
    conectividadService: conectividad,
    reloj: reloj,
  );
});

/// Provider del repositorio de operaciones.
final operacionesRepositoryProvider = Provider<OperacionesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return OperacionesRepositoryImpl(operacionesDao: db.operacionesDao);
});

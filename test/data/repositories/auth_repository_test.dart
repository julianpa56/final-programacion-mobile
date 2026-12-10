import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/data/datasources/almacenamiento_seguro.dart';
import 'package:dolar_app/data/datasources/clave_firma_service.dart';
import 'package:dolar_app/data/datasources/hash_service.dart';
import 'package:dolar_app/data/datasources/jwt_service.dart';
import 'package:dolar_app/data/datasources/sesion_storage.dart';
import 'package:dolar_app/data/db/app_database.dart';
import 'package:dolar_app/data/repositories/auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MemoriaSecureStorage secureStorage;
  late ClaveFirmaService claveFirmaService;
  late SesionStorage sesionStorage;
  late HashService hashService;
  late DateTime tiempoSimulado;
  late JwtService jwtService;
  late AuthRepositoryImpl authRepository;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
    secureStorage = MemoriaSecureStorage();
    claveFirmaService = ClaveFirmaService(secureStorage);
    sesionStorage = SesionStorage(secureStorage);
    hashService = const HashService(rounds: 4); // Rápido para tests
    tiempoSimulado = DateTime(2026, 11, 10, 10, 0, 0);
    jwtService = JwtService(reloj: () => tiempoSimulado);

    authRepository = AuthRepositoryImpl(
      usuariosDao: db.usuariosDao,
      hashService: hashService,
      claveFirmaService: claveFirmaService,
      jwtService: jwtService,
      sesionStorage: sesionStorage,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('AuthRepository (Registro, Login, Sesión)', () {
    test('registro exitoso normaliza el email a minúsculas', () async {
      final usuario = await authRepository.registrar(
        nombre: 'Martín Fierro',
        email: 'Martin.Fierro@Facultad.EDU.AR ',
        password: 'passwordSegura123',
      );

      expect(usuario.id, equals(1));
      expect(usuario.nombre, equals('Martín Fierro'));
      expect(usuario.email, equals('martin.fierro@facultad.edu.ar'));

      final guardado = await db.usuariosDao.buscarPorEmail('martin.fierro@facultad.edu.ar');
      expect(guardado, isNotNull);
      expect(guardado!.email, equals('martin.fierro@facultad.edu.ar'));
    });

    test('registro con email duplicado (independiente de mayúsculas) lanza EmailDuplicadoException', () async {
      await authRepository.registrar(
        nombre: 'Usuario 1',
        email: 'juan@test.com',
        password: 'password123',
      );

      expect(
        () => authRepository.registrar(
          nombre: 'Usuario 2',
          email: 'JUAN@TEST.COM',
          password: 'otraPassword456',
        ),
        throwsA(isA<EmailDuplicadoException>()),
      );
    });

    test('login exitoso genera token JWT y guarda sesión', () async {
      await authRepository.registrar(
        nombre: 'Ana Gómez',
        email: 'ana@test.com',
        password: 'passwordAna123',
      );

      final sesion = await authRepository.login(
        email: 'ANA@TEST.COM',
        password: 'passwordAna123',
      );

      expect(sesion.usuarioId, equals(1));
      expect(sesion.email, equals('ana@test.com'));
      expect(sesion.tokenJwt, isNotEmpty);

      // Verificamos que se guardó en el almacenamiento seguro
      final tokenGuardado = await sesionStorage.obtenerToken();
      expect(tokenGuardado, equals(sesion.tokenJwt));
    });

    test('login con email inexistente lanza CredencialesInvalidasException', () {
      expect(
        () => authRepository.login(
          email: 'inexistente@test.com',
          password: 'password123',
        ),
        throwsA(isA<CredencialesInvalidasException>()),
      );
    });

    test('login con contraseña incorrecta lanza CredencialesInvalidasException', () async {
      await authRepository.registrar(
        nombre: 'Carlos',
        email: 'carlos@test.com',
        password: 'passwordCorrecta',
      );

      expect(
        () => authRepository.login(
          email: 'carlos@test.com',
          password: 'passwordErronea',
        ),
        throwsA(isA<CredencialesInvalidasException>()),
      );
    });

    test('obtenerSesionActual recupera sesión válida', () async {
      await authRepository.registrar(
        nombre: 'Lucía',
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );
      await authRepository.login(
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );

      final sesionActual = await authRepository.obtenerSesionActual();
      expect(sesionActual, isNotNull);
      expect(sesionActual!.usuarioId, equals(1));
      expect(sesionActual.email, equals('lucia@test.com'));
      expect(sesionActual.nombre, equals('Lucía'));
    });

    test('obtenerSesionActual con token vencido limpia storage y devuelve null', () async {
      await authRepository.registrar(
        nombre: 'Lucía',
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );
      await authRepository.login(
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );

      // Adelantamos el reloj 2 horas y 5 minutos
      tiempoSimulado = tiempoSimulado.add(const Duration(hours: 2, minutes: 5));

      final sesionActual = await authRepository.obtenerSesionActual();
      expect(sesionActual, isNull);

      final tokenEnStorage = await sesionStorage.obtenerToken();
      expect(tokenEnStorage, isNull);
    });

    test('cerrarSesion elimina el token guardado', () async {
      await authRepository.registrar(
        nombre: 'Lucía',
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );
      await authRepository.login(
        email: 'lucia@test.com',
        password: 'passwordLucia',
      );

      await authRepository.cerrarSesion();

      final sesion = await authRepository.obtenerSesionActual();
      expect(sesion, isNull);
    });
  });
}


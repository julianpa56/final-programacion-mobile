import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/core/dinero.dart';
import 'package:dolar_app/data/db/app_database.dart';
import 'package:dolar_app/data/repositories/operaciones_repository.dart';
import 'package:dolar_app/domain/cartera/cartera_calculator.dart';
import 'package:dolar_app/domain/enums.dart';

void main() {
  late AppDatabase db;
  late OperacionesRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
    repository = OperacionesRepositoryImpl(operacionesDao: db.operacionesDao);

    // Creamos dos usuarios de prueba
    await db.usuariosDao.crearUsuario(
      nombre: 'Usuario 1',
      email: 'u1@test.com',
      passwordHash: 'hash1',
    );
    await db.usuariosDao.crearUsuario(
      nombre: 'Usuario 2',
      email: 'u2@test.com',
      passwordHash: 'hash2',
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('OperacionesRepository (Aislamiento por usuario y validaciones)', () {
    test('crear compra exitosa y aislamiento por usuarioId', () async {
      await repository.crearOperacion(
        usuarioId: 1,
        tipo: TipoOperacion.compra,
        casa: CasaDolar.blue,
        cantidad: const Dinero(10000), // 100 USD
        precio: const Dinero(150000), // $1500
      );

      await repository.crearOperacion(
        usuarioId: 2,
        tipo: TipoOperacion.compra,
        casa: CasaDolar.oficial,
        cantidad: const Dinero(5000),
        precio: const Dinero(100000),
      );

      final opsU1 = await repository.obtenerOperacionesUsuario(1);
      final opsU2 = await repository.obtenerOperacionesUsuario(2);

      expect(opsU1.length, equals(1));
      expect(opsU1.first.casa, equals(CasaDolar.blue));

      expect(opsU2.length, equals(1));
      expect(opsU2.first.casa, equals(CasaDolar.oficial));
    });

    test('rechaza compra o venta con cantidad o precio cero/negativo', () async {
      expect(
        () => repository.crearOperacion(
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(0),
          precio: const Dinero(150000),
        ),
        throwsA(isA<ValidacionOperacionException>()),
      );

      expect(
        () => repository.crearOperacion(
          usuarioId: 1,
          tipo: TipoOperacion.compra,
          casa: CasaDolar.blue,
          cantidad: const Dinero(10000),
          precio: const Dinero(-500),
        ),
        throwsA(isA<ValidacionOperacionException>()),
      );
    });

    test('rechaza registrar venta si no hay stock suficiente', () async {
      await repository.crearOperacion(
        usuarioId: 1,
        tipo: TipoOperacion.compra,
        casa: CasaDolar.blue,
        cantidad: const Dinero(5000), // 50 USD
        precio: const Dinero(150000),
      );

      expect(
        () => repository.crearOperacion(
          usuarioId: 1,
          tipo: TipoOperacion.venta,
          casa: CasaDolar.blue,
          cantidad: const Dinero(6000), // 60 USD
          precio: const Dinero(160000),
        ),
        throwsA(isA<StockInsuficienteException>()),
      );
    });

    test('verificarInconsistenciasAlBorrar detecta ventas posteriores afectadas', () async {
      final c1 = await repository.crearOperacion(
        usuarioId: 1,
        tipo: TipoOperacion.compra,
        casa: CasaDolar.blue,
        cantidad: const Dinero(10000),
        precio: const Dinero(150000),
        fecha: DateTime(2026, 11, 1),
      );

      await repository.crearOperacion(
        usuarioId: 1,
        tipo: TipoOperacion.venta,
        casa: CasaDolar.blue,
        cantidad: const Dinero(5000),
        precio: const Dinero(160000),
        fecha: DateTime(2026, 11, 2),
      );

      final inconsistencias = await repository.verificarInconsistenciasAlBorrar(
        id: c1.id!,
        usuarioId: 1,
      );

      expect(inconsistencias.length, equals(1));
    });

    test('eliminar operación solo permite borrar las del propio usuario', () async {
      final opU1 = await repository.crearOperacion(
        usuarioId: 1,
        tipo: TipoOperacion.compra,
        casa: CasaDolar.blue,
        cantidad: const Dinero(10000),
        precio: const Dinero(150000),
      );

      // Usuario 2 intenta borrar la operación de Usuario 1
      await repository.eliminarOperacion(
        id: opU1.id!,
        usuarioId: 2,
      );

      final opsU1 = await repository.obtenerOperacionesUsuario(1);
      expect(opsU1.length, equals(1)); // No se borró

      // Usuario 1 la borra exitosamente
      await repository.eliminarOperacion(
        id: opU1.id!,
        usuarioId: 1,
      );

      final opsU1Despues = await repository.obtenerOperacionesUsuario(1);
      expect(opsU1Despues, isEmpty);
    });
  });
}


import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dolar_app/data/db/app_database.dart';
import 'package:dolar_app/domain/enums.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('inserción y consulta de usuario', () async {
    final id = await db.into(db.usuarios).insert(
          UsuariosCompanion.insert(
            nombre: 'Juan Pérez',
            email: 'juan@test.com',
            passwordHash: 'hash123',
            creadoEn: DateTime.now(),
          ),
        );
    expect(id, equals(1));

    final usuario =
        await (db.select(db.usuarios)..where((u) => u.id.equals(1))).getSingle();
    expect(usuario.nombre, equals('Juan Pérez'));
    expect(usuario.email, equals('juan@test.com'));
  });

  test('email de usuario debe ser único', () async {
    await db.into(db.usuarios).insert(
          UsuariosCompanion.insert(
            nombre: 'Juan 1',
            email: 'repetido@test.com',
            passwordHash: 'h1',
            creadoEn: DateTime.now(),
          ),
        );

    expect(
      () => db.into(db.usuarios).insert(
            UsuariosCompanion.insert(
              nombre: 'Juan 2',
              email: 'repetido@test.com',
              passwordHash: 'h2',
              creadoEn: DateTime.now(),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('foreign key cascade: borrar usuario borra sus operaciones', () async {
    final usuarioId = await db.into(db.usuarios).insert(
          UsuariosCompanion.insert(
            nombre: 'Usuario Operaciones',
            email: 'operaciones@test.com',
            passwordHash: 'hash',
            creadoEn: DateTime.now(),
          ),
        );

    await db.into(db.operaciones).insert(
          OperacionesCompanion.insert(
            usuarioId: usuarioId,
            tipo: TipoOperacion.compra,
            casa: CasaDolar.blue,
            cantidadCentavos: 10000,
            precioCentavos: 150000,
            fecha: DateTime.now(),
          ),
        );

    final opsAntes = await db.select(db.operaciones).get();
    expect(opsAntes.length, equals(1));

    // Borramos el usuario
    await (db.delete(db.usuarios)..where((u) => u.id.equals(usuarioId))).go();

    // Gracias a PRAGMA foreign_keys = ON y onDelete: KeyAction.cascade
    final opsDespues = await db.select(db.operaciones).get();
    expect(opsDespues, isEmpty);
  });

  test('inserción y consulta de cotización de respaldo', () async {
    final ahora = DateTime.now();
    await db.into(db.cotizacionesRespaldo).insert(
          CotizacionesRespaldoCompanion.insert(
            casa: CasaDolar.blue,
            compraCentavos: const Value(145000),
            ventaCentavos: const Value(150000),
            fechaActualizacion: Value(ahora),
            guardadoEn: ahora,
          ),
        );

    final respaldo = await (db.select(db.cotizacionesRespaldo)
          ..where((c) => c.casa.equalsValue(CasaDolar.blue)))
        .getSingle();

    expect(respaldo.compraCentavos, equals(145000));
    expect(respaldo.ventaCentavos, equals(150000));
  });

  test('inserción de histórico y flag esDemo', () async {
    final ahora = DateTime.now();
    await db.into(db.historicoCotizaciones).insert(
          HistoricoCotizacionesCompanion.insert(
            casa: CasaDolar.oficial,
            compraCentavos: const Value(100000),
            ventaCentavos: const Value(105000),
            capturadoEn: ahora,
            esDemo: const Value(true),
          ),
        );

    final hist = await db.select(db.historicoCotizaciones).get();
    expect(hist.length, equals(1));
    expect(hist.first.esDemo, isTrue);
  });
}

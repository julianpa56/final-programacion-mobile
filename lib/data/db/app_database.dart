import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../domain/enums.dart';
import 'daos/ajustes_dao.dart';
import 'daos/cotizaciones_respaldo_dao.dart';
import 'daos/historico_dao.dart';
import 'daos/operaciones_dao.dart';
import 'daos/usuarios_dao.dart';
import 'tablas.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Usuarios,
    Operaciones,
    CotizacionesRespaldo,
    HistoricoCotizaciones,
    Ajustes,
  ],
  daos: [
    UsuariosDao,
    CotizacionesRespaldoDao,
    HistoricoDao,
    AjustesDao,
    OperacionesDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _abrirConexion());

  AppDatabase.paraPruebas(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  static QueryExecutor _abrirConexion() {
    return driftDatabase(name: 'dolar_app_db');
  }
}

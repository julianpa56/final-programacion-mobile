import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tablas.dart';

part 'ajustes_dao.g.dart';

@DriftAccessor(tables: [Ajustes])
class AjustesDao extends DatabaseAccessor<AppDatabase> with _$AjustesDaoMixin {
  AjustesDao(super.db);

  /// Lee un ajuste por su clave.
  Future<String?> obtenerAjuste(String clave) async {
    final fila = await (select(ajustes)..where((a) => a.clave.equals(clave)))
        .getSingleOrNull();
    return fila?.valor;
  }

  /// Guarda o actualiza un ajuste en SQLite.
  Future<void> guardarAjuste(String clave, String valor) async {
    await into(ajustes).insert(
      AjustesCompanion.insert(clave: clave, valor: valor),
      mode: InsertMode.insertOrReplace,
    );
  }
}


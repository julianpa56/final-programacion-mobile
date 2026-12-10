import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tablas.dart';

part 'usuarios_dao.g.dart';

@DriftAccessor(tables: [Usuarios])
class UsuariosDao extends DatabaseAccessor<AppDatabase> with _$UsuariosDaoMixin {
  UsuariosDao(super.db);

  /// Inserta un nuevo usuario con el email normalizado a minúsculas.
  Future<int> crearUsuario({
    required String nombre,
    required String email,
    required String passwordHash,
    DateTime? creadoEn,
  }) {
    final emailNormalizado = email.trim().toLowerCase();
    return into(usuarios).insert(
      UsuariosCompanion.insert(
        nombre: nombre.trim(),
        email: emailNormalizado,
        passwordHash: passwordHash,
        creadoEn: creadoEn ?? DateTime.now(),
      ),
    );
  }

  /// Busca un usuario por su email normalizado.
  Future<UsuarioRow?> buscarPorEmail(String email) {
    final emailNormalizado = email.trim().toLowerCase();
    return (select(usuarios)..where((u) => u.email.equals(emailNormalizado)))
        .getSingleOrNull();
  }

  /// Busca un usuario por su ID.
  Future<UsuarioRow?> buscarPorId(int id) {
    return (select(usuarios)..where((u) => u.id.equals(id))).getSingleOrNull();
  }
}


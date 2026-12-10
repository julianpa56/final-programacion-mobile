// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operaciones_dao.dart';

// ignore_for_file: type=lint
mixin _$OperacionesDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $OperacionesTable get operaciones => attachedDatabase.operaciones;
  OperacionesDaoManager get managers => OperacionesDaoManager(this);
}

class OperacionesDaoManager {
  final _$OperacionesDaoMixin _db;
  OperacionesDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$OperacionesTableTableManager get operaciones =>
      $$OperacionesTableTableManager(_db.attachedDatabase, _db.operaciones);
}

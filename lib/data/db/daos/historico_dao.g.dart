// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'historico_dao.dart';

// ignore_for_file: type=lint
mixin _$HistoricoDaoMixin on DatabaseAccessor<AppDatabase> {
  $HistoricoCotizacionesTable get historicoCotizaciones =>
      attachedDatabase.historicoCotizaciones;
  HistoricoDaoManager get managers => HistoricoDaoManager(this);
}

class HistoricoDaoManager {
  final _$HistoricoDaoMixin _db;
  HistoricoDaoManager(this._db);
  $$HistoricoCotizacionesTableTableManager get historicoCotizaciones =>
      $$HistoricoCotizacionesTableTableManager(
        _db.attachedDatabase,
        _db.historicoCotizaciones,
      );
}

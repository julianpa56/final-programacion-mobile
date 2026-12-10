import 'package:drift/drift.dart';
import '../../domain/enums.dart';

@DataClassName('UsuarioRow')
class Usuarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  DateTimeColumn get creadoEn => dateTime()();
}

@DataClassName('OperacionRow')
@TableIndex(name: 'idx_operaciones_usuario_fecha', columns: {#usuarioId, #fecha})
class Operaciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => textEnum<TipoOperacion>()();
  TextColumn get casa => textEnum<CasaDolar>()();
  IntColumn get cantidadCentavos => integer()();
  IntColumn get precioCentavos => integer()();
  DateTimeColumn get fecha => dateTime()();
}

@DataClassName('CotizacionRespaldoRow')
class CotizacionesRespaldo extends Table {
  TextColumn get casa => textEnum<CasaDolar>()();
  IntColumn get compraCentavos => integer().nullable()();
  IntColumn get ventaCentavos => integer().nullable()();
  DateTimeColumn get fechaActualizacion => dateTime().nullable()();
  DateTimeColumn get guardadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {casa};
}

@DataClassName('HistoricoCotizacionRow')
@TableIndex(name: 'idx_historico_casa_capturado', columns: {#casa, #capturadoEn})
class HistoricoCotizaciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get casa => textEnum<CasaDolar>()();
  IntColumn get compraCentavos => integer().nullable()();
  IntColumn get ventaCentavos => integer().nullable()();
  DateTimeColumn get capturadoEn => dateTime()();
  BoolColumn get esDemo => boolean().withDefault(const Constant(false))();
}

@DataClassName('AjusteRow')
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column> get primaryKey => {clave};
}

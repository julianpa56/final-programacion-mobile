// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsuariosTable extends Usuarios
    with TableInfo<$UsuariosTable, UsuarioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    email,
    passwordHash,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsuarioRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsuarioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsuarioRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class UsuarioRow extends DataClass implements Insertable<UsuarioRow> {
  final int id;
  final String nombre;
  final String email;
  final String passwordHash;
  final DateTime creadoEn;
  const UsuarioRow({
    required this.id,
    required this.nombre,
    required this.email,
    required this.passwordHash,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      email: Value(email),
      passwordHash: Value(passwordHash),
      creadoEn: Value(creadoEn),
    );
  }

  factory UsuarioRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsuarioRow(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  UsuarioRow copyWith({
    int? id,
    String? nombre,
    String? email,
    String? passwordHash,
    DateTime? creadoEn,
  }) => UsuarioRow(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  UsuarioRow copyWithCompanion(UsuariosCompanion data) {
    return UsuarioRow(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsuarioRow(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, email, passwordHash, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsuarioRow &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.creadoEn == this.creadoEn);
}

class UsuariosCompanion extends UpdateCompanion<UsuarioRow> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<DateTime> creadoEn;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required String email,
    required String passwordHash,
    required DateTime creadoEn,
  }) : nombre = Value(nombre),
       email = Value(email),
       passwordHash = Value(passwordHash),
       creadoEn = Value(creadoEn);
  static Insertable<UsuarioRow> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  UsuariosCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<DateTime>? creadoEn,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $OperacionesTable extends Operaciones
    with TableInfo<$OperacionesTable, OperacionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoOperacion, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoOperacion>($OperacionesTable.$convertertipo);
  @override
  late final GeneratedColumnWithTypeConverter<CasaDolar, String> casa =
      GeneratedColumn<String>(
        'casa',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CasaDolar>($OperacionesTable.$convertercasa);
  static const VerificationMeta _cantidadCentavosMeta = const VerificationMeta(
    'cantidadCentavos',
  );
  @override
  late final GeneratedColumn<int> cantidadCentavos = GeneratedColumn<int>(
    'cantidad_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precioCentavosMeta = const VerificationMeta(
    'precioCentavos',
  );
  @override
  late final GeneratedColumn<int> precioCentavos = GeneratedColumn<int>(
    'precio_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    tipo,
    casa,
    cantidadCentavos,
    precioCentavos,
    fecha,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperacionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('cantidad_centavos')) {
      context.handle(
        _cantidadCentavosMeta,
        cantidadCentavos.isAcceptableOrUnknown(
          data['cantidad_centavos']!,
          _cantidadCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cantidadCentavosMeta);
    }
    if (data.containsKey('precio_centavos')) {
      context.handle(
        _precioCentavosMeta,
        precioCentavos.isAcceptableOrUnknown(
          data['precio_centavos']!,
          _precioCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_precioCentavosMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OperacionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperacionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      tipo: $OperacionesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      casa: $OperacionesTable.$convertercasa.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}casa'],
        )!,
      ),
      cantidadCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad_centavos'],
      )!,
      precioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_centavos'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
    );
  }

  @override
  $OperacionesTable createAlias(String alias) {
    return $OperacionesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoOperacion, String, String> $convertertipo =
      const EnumNameConverter<TipoOperacion>(TipoOperacion.values);
  static JsonTypeConverter2<CasaDolar, String, String> $convertercasa =
      const EnumNameConverter<CasaDolar>(CasaDolar.values);
}

class OperacionRow extends DataClass implements Insertable<OperacionRow> {
  final int id;
  final int usuarioId;
  final TipoOperacion tipo;
  final CasaDolar casa;
  final int cantidadCentavos;
  final int precioCentavos;
  final DateTime fecha;
  const OperacionRow({
    required this.id,
    required this.usuarioId,
    required this.tipo,
    required this.casa,
    required this.cantidadCentavos,
    required this.precioCentavos,
    required this.fecha,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    {
      map['tipo'] = Variable<String>(
        $OperacionesTable.$convertertipo.toSql(tipo),
      );
    }
    {
      map['casa'] = Variable<String>(
        $OperacionesTable.$convertercasa.toSql(casa),
      );
    }
    map['cantidad_centavos'] = Variable<int>(cantidadCentavos);
    map['precio_centavos'] = Variable<int>(precioCentavos);
    map['fecha'] = Variable<DateTime>(fecha);
    return map;
  }

  OperacionesCompanion toCompanion(bool nullToAbsent) {
    return OperacionesCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      tipo: Value(tipo),
      casa: Value(casa),
      cantidadCentavos: Value(cantidadCentavos),
      precioCentavos: Value(precioCentavos),
      fecha: Value(fecha),
    );
  }

  factory OperacionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperacionRow(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      tipo: $OperacionesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      casa: $OperacionesTable.$convertercasa.fromJson(
        serializer.fromJson<String>(json['casa']),
      ),
      cantidadCentavos: serializer.fromJson<int>(json['cantidadCentavos']),
      precioCentavos: serializer.fromJson<int>(json['precioCentavos']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'tipo': serializer.toJson<String>(
        $OperacionesTable.$convertertipo.toJson(tipo),
      ),
      'casa': serializer.toJson<String>(
        $OperacionesTable.$convertercasa.toJson(casa),
      ),
      'cantidadCentavos': serializer.toJson<int>(cantidadCentavos),
      'precioCentavos': serializer.toJson<int>(precioCentavos),
      'fecha': serializer.toJson<DateTime>(fecha),
    };
  }

  OperacionRow copyWith({
    int? id,
    int? usuarioId,
    TipoOperacion? tipo,
    CasaDolar? casa,
    int? cantidadCentavos,
    int? precioCentavos,
    DateTime? fecha,
  }) => OperacionRow(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    tipo: tipo ?? this.tipo,
    casa: casa ?? this.casa,
    cantidadCentavos: cantidadCentavos ?? this.cantidadCentavos,
    precioCentavos: precioCentavos ?? this.precioCentavos,
    fecha: fecha ?? this.fecha,
  );
  OperacionRow copyWithCompanion(OperacionesCompanion data) {
    return OperacionRow(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      casa: data.casa.present ? data.casa.value : this.casa,
      cantidadCentavos: data.cantidadCentavos.present
          ? data.cantidadCentavos.value
          : this.cantidadCentavos,
      precioCentavos: data.precioCentavos.present
          ? data.precioCentavos.value
          : this.precioCentavos,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperacionRow(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('tipo: $tipo, ')
          ..write('casa: $casa, ')
          ..write('cantidadCentavos: $cantidadCentavos, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usuarioId,
    tipo,
    casa,
    cantidadCentavos,
    precioCentavos,
    fecha,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperacionRow &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.tipo == this.tipo &&
          other.casa == this.casa &&
          other.cantidadCentavos == this.cantidadCentavos &&
          other.precioCentavos == this.precioCentavos &&
          other.fecha == this.fecha);
}

class OperacionesCompanion extends UpdateCompanion<OperacionRow> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<TipoOperacion> tipo;
  final Value<CasaDolar> casa;
  final Value<int> cantidadCentavos;
  final Value<int> precioCentavos;
  final Value<DateTime> fecha;
  const OperacionesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.casa = const Value.absent(),
    this.cantidadCentavos = const Value.absent(),
    this.precioCentavos = const Value.absent(),
    this.fecha = const Value.absent(),
  });
  OperacionesCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required TipoOperacion tipo,
    required CasaDolar casa,
    required int cantidadCentavos,
    required int precioCentavos,
    required DateTime fecha,
  }) : usuarioId = Value(usuarioId),
       tipo = Value(tipo),
       casa = Value(casa),
       cantidadCentavos = Value(cantidadCentavos),
       precioCentavos = Value(precioCentavos),
       fecha = Value(fecha);
  static Insertable<OperacionRow> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? tipo,
    Expression<String>? casa,
    Expression<int>? cantidadCentavos,
    Expression<int>? precioCentavos,
    Expression<DateTime>? fecha,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (tipo != null) 'tipo': tipo,
      if (casa != null) 'casa': casa,
      if (cantidadCentavos != null) 'cantidad_centavos': cantidadCentavos,
      if (precioCentavos != null) 'precio_centavos': precioCentavos,
      if (fecha != null) 'fecha': fecha,
    });
  }

  OperacionesCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<TipoOperacion>? tipo,
    Value<CasaDolar>? casa,
    Value<int>? cantidadCentavos,
    Value<int>? precioCentavos,
    Value<DateTime>? fecha,
  }) {
    return OperacionesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      tipo: tipo ?? this.tipo,
      casa: casa ?? this.casa,
      cantidadCentavos: cantidadCentavos ?? this.cantidadCentavos,
      precioCentavos: precioCentavos ?? this.precioCentavos,
      fecha: fecha ?? this.fecha,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $OperacionesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (casa.present) {
      map['casa'] = Variable<String>(
        $OperacionesTable.$convertercasa.toSql(casa.value),
      );
    }
    if (cantidadCentavos.present) {
      map['cantidad_centavos'] = Variable<int>(cantidadCentavos.value);
    }
    if (precioCentavos.present) {
      map['precio_centavos'] = Variable<int>(precioCentavos.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperacionesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('tipo: $tipo, ')
          ..write('casa: $casa, ')
          ..write('cantidadCentavos: $cantidadCentavos, ')
          ..write('precioCentavos: $precioCentavos, ')
          ..write('fecha: $fecha')
          ..write(')'))
        .toString();
  }
}

class $CotizacionesRespaldoTable extends CotizacionesRespaldo
    with TableInfo<$CotizacionesRespaldoTable, CotizacionRespaldoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CotizacionesRespaldoTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<CasaDolar, String> casa =
      GeneratedColumn<String>(
        'casa',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CasaDolar>($CotizacionesRespaldoTable.$convertercasa);
  static const VerificationMeta _compraCentavosMeta = const VerificationMeta(
    'compraCentavos',
  );
  @override
  late final GeneratedColumn<int> compraCentavos = GeneratedColumn<int>(
    'compra_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ventaCentavosMeta = const VerificationMeta(
    'ventaCentavos',
  );
  @override
  late final GeneratedColumn<int> ventaCentavos = GeneratedColumn<int>(
    'venta_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaActualizacionMeta =
      const VerificationMeta('fechaActualizacion');
  @override
  late final GeneratedColumn<DateTime> fechaActualizacion =
      GeneratedColumn<DateTime>(
        'fecha_actualizacion',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _guardadoEnMeta = const VerificationMeta(
    'guardadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> guardadoEn = GeneratedColumn<DateTime>(
    'guardado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    casa,
    compraCentavos,
    ventaCentavos,
    fechaActualizacion,
    guardadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cotizaciones_respaldo';
  @override
  VerificationContext validateIntegrity(
    Insertable<CotizacionRespaldoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('compra_centavos')) {
      context.handle(
        _compraCentavosMeta,
        compraCentavos.isAcceptableOrUnknown(
          data['compra_centavos']!,
          _compraCentavosMeta,
        ),
      );
    }
    if (data.containsKey('venta_centavos')) {
      context.handle(
        _ventaCentavosMeta,
        ventaCentavos.isAcceptableOrUnknown(
          data['venta_centavos']!,
          _ventaCentavosMeta,
        ),
      );
    }
    if (data.containsKey('fecha_actualizacion')) {
      context.handle(
        _fechaActualizacionMeta,
        fechaActualizacion.isAcceptableOrUnknown(
          data['fecha_actualizacion']!,
          _fechaActualizacionMeta,
        ),
      );
    }
    if (data.containsKey('guardado_en')) {
      context.handle(
        _guardadoEnMeta,
        guardadoEn.isAcceptableOrUnknown(data['guardado_en']!, _guardadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_guardadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {casa};
  @override
  CotizacionRespaldoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CotizacionRespaldoRow(
      casa: $CotizacionesRespaldoTable.$convertercasa.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}casa'],
        )!,
      ),
      compraCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compra_centavos'],
      ),
      ventaCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}venta_centavos'],
      ),
      fechaActualizacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_actualizacion'],
      ),
      guardadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guardado_en'],
      )!,
    );
  }

  @override
  $CotizacionesRespaldoTable createAlias(String alias) {
    return $CotizacionesRespaldoTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CasaDolar, String, String> $convertercasa =
      const EnumNameConverter<CasaDolar>(CasaDolar.values);
}

class CotizacionRespaldoRow extends DataClass
    implements Insertable<CotizacionRespaldoRow> {
  final CasaDolar casa;
  final int? compraCentavos;
  final int? ventaCentavos;
  final DateTime? fechaActualizacion;
  final DateTime guardadoEn;
  const CotizacionRespaldoRow({
    required this.casa,
    this.compraCentavos,
    this.ventaCentavos,
    this.fechaActualizacion,
    required this.guardadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['casa'] = Variable<String>(
        $CotizacionesRespaldoTable.$convertercasa.toSql(casa),
      );
    }
    if (!nullToAbsent || compraCentavos != null) {
      map['compra_centavos'] = Variable<int>(compraCentavos);
    }
    if (!nullToAbsent || ventaCentavos != null) {
      map['venta_centavos'] = Variable<int>(ventaCentavos);
    }
    if (!nullToAbsent || fechaActualizacion != null) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion);
    }
    map['guardado_en'] = Variable<DateTime>(guardadoEn);
    return map;
  }

  CotizacionesRespaldoCompanion toCompanion(bool nullToAbsent) {
    return CotizacionesRespaldoCompanion(
      casa: Value(casa),
      compraCentavos: compraCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(compraCentavos),
      ventaCentavos: ventaCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(ventaCentavos),
      fechaActualizacion: fechaActualizacion == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaActualizacion),
      guardadoEn: Value(guardadoEn),
    );
  }

  factory CotizacionRespaldoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CotizacionRespaldoRow(
      casa: $CotizacionesRespaldoTable.$convertercasa.fromJson(
        serializer.fromJson<String>(json['casa']),
      ),
      compraCentavos: serializer.fromJson<int?>(json['compraCentavos']),
      ventaCentavos: serializer.fromJson<int?>(json['ventaCentavos']),
      fechaActualizacion: serializer.fromJson<DateTime?>(
        json['fechaActualizacion'],
      ),
      guardadoEn: serializer.fromJson<DateTime>(json['guardadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'casa': serializer.toJson<String>(
        $CotizacionesRespaldoTable.$convertercasa.toJson(casa),
      ),
      'compraCentavos': serializer.toJson<int?>(compraCentavos),
      'ventaCentavos': serializer.toJson<int?>(ventaCentavos),
      'fechaActualizacion': serializer.toJson<DateTime?>(fechaActualizacion),
      'guardadoEn': serializer.toJson<DateTime>(guardadoEn),
    };
  }

  CotizacionRespaldoRow copyWith({
    CasaDolar? casa,
    Value<int?> compraCentavos = const Value.absent(),
    Value<int?> ventaCentavos = const Value.absent(),
    Value<DateTime?> fechaActualizacion = const Value.absent(),
    DateTime? guardadoEn,
  }) => CotizacionRespaldoRow(
    casa: casa ?? this.casa,
    compraCentavos: compraCentavos.present
        ? compraCentavos.value
        : this.compraCentavos,
    ventaCentavos: ventaCentavos.present
        ? ventaCentavos.value
        : this.ventaCentavos,
    fechaActualizacion: fechaActualizacion.present
        ? fechaActualizacion.value
        : this.fechaActualizacion,
    guardadoEn: guardadoEn ?? this.guardadoEn,
  );
  CotizacionRespaldoRow copyWithCompanion(CotizacionesRespaldoCompanion data) {
    return CotizacionRespaldoRow(
      casa: data.casa.present ? data.casa.value : this.casa,
      compraCentavos: data.compraCentavos.present
          ? data.compraCentavos.value
          : this.compraCentavos,
      ventaCentavos: data.ventaCentavos.present
          ? data.ventaCentavos.value
          : this.ventaCentavos,
      fechaActualizacion: data.fechaActualizacion.present
          ? data.fechaActualizacion.value
          : this.fechaActualizacion,
      guardadoEn: data.guardadoEn.present
          ? data.guardadoEn.value
          : this.guardadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CotizacionRespaldoRow(')
          ..write('casa: $casa, ')
          ..write('compraCentavos: $compraCentavos, ')
          ..write('ventaCentavos: $ventaCentavos, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('guardadoEn: $guardadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    casa,
    compraCentavos,
    ventaCentavos,
    fechaActualizacion,
    guardadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CotizacionRespaldoRow &&
          other.casa == this.casa &&
          other.compraCentavos == this.compraCentavos &&
          other.ventaCentavos == this.ventaCentavos &&
          other.fechaActualizacion == this.fechaActualizacion &&
          other.guardadoEn == this.guardadoEn);
}

class CotizacionesRespaldoCompanion
    extends UpdateCompanion<CotizacionRespaldoRow> {
  final Value<CasaDolar> casa;
  final Value<int?> compraCentavos;
  final Value<int?> ventaCentavos;
  final Value<DateTime?> fechaActualizacion;
  final Value<DateTime> guardadoEn;
  final Value<int> rowid;
  const CotizacionesRespaldoCompanion({
    this.casa = const Value.absent(),
    this.compraCentavos = const Value.absent(),
    this.ventaCentavos = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    this.guardadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CotizacionesRespaldoCompanion.insert({
    required CasaDolar casa,
    this.compraCentavos = const Value.absent(),
    this.ventaCentavos = const Value.absent(),
    this.fechaActualizacion = const Value.absent(),
    required DateTime guardadoEn,
    this.rowid = const Value.absent(),
  }) : casa = Value(casa),
       guardadoEn = Value(guardadoEn);
  static Insertable<CotizacionRespaldoRow> custom({
    Expression<String>? casa,
    Expression<int>? compraCentavos,
    Expression<int>? ventaCentavos,
    Expression<DateTime>? fechaActualizacion,
    Expression<DateTime>? guardadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (casa != null) 'casa': casa,
      if (compraCentavos != null) 'compra_centavos': compraCentavos,
      if (ventaCentavos != null) 'venta_centavos': ventaCentavos,
      if (fechaActualizacion != null) 'fecha_actualizacion': fechaActualizacion,
      if (guardadoEn != null) 'guardado_en': guardadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CotizacionesRespaldoCompanion copyWith({
    Value<CasaDolar>? casa,
    Value<int?>? compraCentavos,
    Value<int?>? ventaCentavos,
    Value<DateTime?>? fechaActualizacion,
    Value<DateTime>? guardadoEn,
    Value<int>? rowid,
  }) {
    return CotizacionesRespaldoCompanion(
      casa: casa ?? this.casa,
      compraCentavos: compraCentavos ?? this.compraCentavos,
      ventaCentavos: ventaCentavos ?? this.ventaCentavos,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      guardadoEn: guardadoEn ?? this.guardadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (casa.present) {
      map['casa'] = Variable<String>(
        $CotizacionesRespaldoTable.$convertercasa.toSql(casa.value),
      );
    }
    if (compraCentavos.present) {
      map['compra_centavos'] = Variable<int>(compraCentavos.value);
    }
    if (ventaCentavos.present) {
      map['venta_centavos'] = Variable<int>(ventaCentavos.value);
    }
    if (fechaActualizacion.present) {
      map['fecha_actualizacion'] = Variable<DateTime>(fechaActualizacion.value);
    }
    if (guardadoEn.present) {
      map['guardado_en'] = Variable<DateTime>(guardadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CotizacionesRespaldoCompanion(')
          ..write('casa: $casa, ')
          ..write('compraCentavos: $compraCentavos, ')
          ..write('ventaCentavos: $ventaCentavos, ')
          ..write('fechaActualizacion: $fechaActualizacion, ')
          ..write('guardadoEn: $guardadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoricoCotizacionesTable extends HistoricoCotizaciones
    with TableInfo<$HistoricoCotizacionesTable, HistoricoCotizacionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoricoCotizacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CasaDolar, String> casa =
      GeneratedColumn<String>(
        'casa',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CasaDolar>($HistoricoCotizacionesTable.$convertercasa);
  static const VerificationMeta _compraCentavosMeta = const VerificationMeta(
    'compraCentavos',
  );
  @override
  late final GeneratedColumn<int> compraCentavos = GeneratedColumn<int>(
    'compra_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ventaCentavosMeta = const VerificationMeta(
    'ventaCentavos',
  );
  @override
  late final GeneratedColumn<int> ventaCentavos = GeneratedColumn<int>(
    'venta_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capturadoEnMeta = const VerificationMeta(
    'capturadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> capturadoEn = GeneratedColumn<DateTime>(
    'capturado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _esDemoMeta = const VerificationMeta('esDemo');
  @override
  late final GeneratedColumn<bool> esDemo = GeneratedColumn<bool>(
    'es_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    casa,
    compraCentavos,
    ventaCentavos,
    capturadoEn,
    esDemo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historico_cotizaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoricoCotizacionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('compra_centavos')) {
      context.handle(
        _compraCentavosMeta,
        compraCentavos.isAcceptableOrUnknown(
          data['compra_centavos']!,
          _compraCentavosMeta,
        ),
      );
    }
    if (data.containsKey('venta_centavos')) {
      context.handle(
        _ventaCentavosMeta,
        ventaCentavos.isAcceptableOrUnknown(
          data['venta_centavos']!,
          _ventaCentavosMeta,
        ),
      );
    }
    if (data.containsKey('capturado_en')) {
      context.handle(
        _capturadoEnMeta,
        capturadoEn.isAcceptableOrUnknown(
          data['capturado_en']!,
          _capturadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_capturadoEnMeta);
    }
    if (data.containsKey('es_demo')) {
      context.handle(
        _esDemoMeta,
        esDemo.isAcceptableOrUnknown(data['es_demo']!, _esDemoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoricoCotizacionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoricoCotizacionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      casa: $HistoricoCotizacionesTable.$convertercasa.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}casa'],
        )!,
      ),
      compraCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compra_centavos'],
      ),
      ventaCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}venta_centavos'],
      ),
      capturadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}capturado_en'],
      )!,
      esDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_demo'],
      )!,
    );
  }

  @override
  $HistoricoCotizacionesTable createAlias(String alias) {
    return $HistoricoCotizacionesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CasaDolar, String, String> $convertercasa =
      const EnumNameConverter<CasaDolar>(CasaDolar.values);
}

class HistoricoCotizacionRow extends DataClass
    implements Insertable<HistoricoCotizacionRow> {
  final int id;
  final CasaDolar casa;
  final int? compraCentavos;
  final int? ventaCentavos;
  final DateTime capturadoEn;
  final bool esDemo;
  const HistoricoCotizacionRow({
    required this.id,
    required this.casa,
    this.compraCentavos,
    this.ventaCentavos,
    required this.capturadoEn,
    required this.esDemo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['casa'] = Variable<String>(
        $HistoricoCotizacionesTable.$convertercasa.toSql(casa),
      );
    }
    if (!nullToAbsent || compraCentavos != null) {
      map['compra_centavos'] = Variable<int>(compraCentavos);
    }
    if (!nullToAbsent || ventaCentavos != null) {
      map['venta_centavos'] = Variable<int>(ventaCentavos);
    }
    map['capturado_en'] = Variable<DateTime>(capturadoEn);
    map['es_demo'] = Variable<bool>(esDemo);
    return map;
  }

  HistoricoCotizacionesCompanion toCompanion(bool nullToAbsent) {
    return HistoricoCotizacionesCompanion(
      id: Value(id),
      casa: Value(casa),
      compraCentavos: compraCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(compraCentavos),
      ventaCentavos: ventaCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(ventaCentavos),
      capturadoEn: Value(capturadoEn),
      esDemo: Value(esDemo),
    );
  }

  factory HistoricoCotizacionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoricoCotizacionRow(
      id: serializer.fromJson<int>(json['id']),
      casa: $HistoricoCotizacionesTable.$convertercasa.fromJson(
        serializer.fromJson<String>(json['casa']),
      ),
      compraCentavos: serializer.fromJson<int?>(json['compraCentavos']),
      ventaCentavos: serializer.fromJson<int?>(json['ventaCentavos']),
      capturadoEn: serializer.fromJson<DateTime>(json['capturadoEn']),
      esDemo: serializer.fromJson<bool>(json['esDemo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'casa': serializer.toJson<String>(
        $HistoricoCotizacionesTable.$convertercasa.toJson(casa),
      ),
      'compraCentavos': serializer.toJson<int?>(compraCentavos),
      'ventaCentavos': serializer.toJson<int?>(ventaCentavos),
      'capturadoEn': serializer.toJson<DateTime>(capturadoEn),
      'esDemo': serializer.toJson<bool>(esDemo),
    };
  }

  HistoricoCotizacionRow copyWith({
    int? id,
    CasaDolar? casa,
    Value<int?> compraCentavos = const Value.absent(),
    Value<int?> ventaCentavos = const Value.absent(),
    DateTime? capturadoEn,
    bool? esDemo,
  }) => HistoricoCotizacionRow(
    id: id ?? this.id,
    casa: casa ?? this.casa,
    compraCentavos: compraCentavos.present
        ? compraCentavos.value
        : this.compraCentavos,
    ventaCentavos: ventaCentavos.present
        ? ventaCentavos.value
        : this.ventaCentavos,
    capturadoEn: capturadoEn ?? this.capturadoEn,
    esDemo: esDemo ?? this.esDemo,
  );
  HistoricoCotizacionRow copyWithCompanion(
    HistoricoCotizacionesCompanion data,
  ) {
    return HistoricoCotizacionRow(
      id: data.id.present ? data.id.value : this.id,
      casa: data.casa.present ? data.casa.value : this.casa,
      compraCentavos: data.compraCentavos.present
          ? data.compraCentavos.value
          : this.compraCentavos,
      ventaCentavos: data.ventaCentavos.present
          ? data.ventaCentavos.value
          : this.ventaCentavos,
      capturadoEn: data.capturadoEn.present
          ? data.capturadoEn.value
          : this.capturadoEn,
      esDemo: data.esDemo.present ? data.esDemo.value : this.esDemo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoCotizacionRow(')
          ..write('id: $id, ')
          ..write('casa: $casa, ')
          ..write('compraCentavos: $compraCentavos, ')
          ..write('ventaCentavos: $ventaCentavos, ')
          ..write('capturadoEn: $capturadoEn, ')
          ..write('esDemo: $esDemo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, casa, compraCentavos, ventaCentavos, capturadoEn, esDemo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoricoCotizacionRow &&
          other.id == this.id &&
          other.casa == this.casa &&
          other.compraCentavos == this.compraCentavos &&
          other.ventaCentavos == this.ventaCentavos &&
          other.capturadoEn == this.capturadoEn &&
          other.esDemo == this.esDemo);
}

class HistoricoCotizacionesCompanion
    extends UpdateCompanion<HistoricoCotizacionRow> {
  final Value<int> id;
  final Value<CasaDolar> casa;
  final Value<int?> compraCentavos;
  final Value<int?> ventaCentavos;
  final Value<DateTime> capturadoEn;
  final Value<bool> esDemo;
  const HistoricoCotizacionesCompanion({
    this.id = const Value.absent(),
    this.casa = const Value.absent(),
    this.compraCentavos = const Value.absent(),
    this.ventaCentavos = const Value.absent(),
    this.capturadoEn = const Value.absent(),
    this.esDemo = const Value.absent(),
  });
  HistoricoCotizacionesCompanion.insert({
    this.id = const Value.absent(),
    required CasaDolar casa,
    this.compraCentavos = const Value.absent(),
    this.ventaCentavos = const Value.absent(),
    required DateTime capturadoEn,
    this.esDemo = const Value.absent(),
  }) : casa = Value(casa),
       capturadoEn = Value(capturadoEn);
  static Insertable<HistoricoCotizacionRow> custom({
    Expression<int>? id,
    Expression<String>? casa,
    Expression<int>? compraCentavos,
    Expression<int>? ventaCentavos,
    Expression<DateTime>? capturadoEn,
    Expression<bool>? esDemo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (casa != null) 'casa': casa,
      if (compraCentavos != null) 'compra_centavos': compraCentavos,
      if (ventaCentavos != null) 'venta_centavos': ventaCentavos,
      if (capturadoEn != null) 'capturado_en': capturadoEn,
      if (esDemo != null) 'es_demo': esDemo,
    });
  }

  HistoricoCotizacionesCompanion copyWith({
    Value<int>? id,
    Value<CasaDolar>? casa,
    Value<int?>? compraCentavos,
    Value<int?>? ventaCentavos,
    Value<DateTime>? capturadoEn,
    Value<bool>? esDemo,
  }) {
    return HistoricoCotizacionesCompanion(
      id: id ?? this.id,
      casa: casa ?? this.casa,
      compraCentavos: compraCentavos ?? this.compraCentavos,
      ventaCentavos: ventaCentavos ?? this.ventaCentavos,
      capturadoEn: capturadoEn ?? this.capturadoEn,
      esDemo: esDemo ?? this.esDemo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (casa.present) {
      map['casa'] = Variable<String>(
        $HistoricoCotizacionesTable.$convertercasa.toSql(casa.value),
      );
    }
    if (compraCentavos.present) {
      map['compra_centavos'] = Variable<int>(compraCentavos.value);
    }
    if (ventaCentavos.present) {
      map['venta_centavos'] = Variable<int>(ventaCentavos.value);
    }
    if (capturadoEn.present) {
      map['capturado_en'] = Variable<DateTime>(capturadoEn.value);
    }
    if (esDemo.present) {
      map['es_demo'] = Variable<bool>(esDemo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoricoCotizacionesCompanion(')
          ..write('id: $id, ')
          ..write('casa: $casa, ')
          ..write('compraCentavos: $compraCentavos, ')
          ..write('ventaCentavos: $ventaCentavos, ')
          ..write('capturadoEn: $capturadoEn, ')
          ..write('esDemo: $esDemo')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, AjusteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<AjusteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  AjusteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AjusteRow(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class AjusteRow extends DataClass implements Insertable<AjusteRow> {
  final String clave;
  final String valor;
  const AjusteRow({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory AjusteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AjusteRow(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  AjusteRow copyWith({String? clave, String? valor}) =>
      AjusteRow(clave: clave ?? this.clave, valor: valor ?? this.valor);
  AjusteRow copyWithCompanion(AjustesCompanion data) {
    return AjusteRow(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AjusteRow(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AjusteRow &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<AjusteRow> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<AjusteRow> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $OperacionesTable operaciones = $OperacionesTable(this);
  late final $CotizacionesRespaldoTable cotizacionesRespaldo =
      $CotizacionesRespaldoTable(this);
  late final $HistoricoCotizacionesTable historicoCotizaciones =
      $HistoricoCotizacionesTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final Index idxOperacionesUsuarioFecha = Index(
    'idx_operaciones_usuario_fecha',
    'CREATE INDEX idx_operaciones_usuario_fecha ON operaciones (usuario_id, fecha)',
  );
  late final Index idxHistoricoCasaCapturado = Index(
    'idx_historico_casa_capturado',
    'CREATE INDEX idx_historico_casa_capturado ON historico_cotizaciones (casa, capturado_en)',
  );
  late final UsuariosDao usuariosDao = UsuariosDao(this as AppDatabase);
  late final CotizacionesRespaldoDao cotizacionesRespaldoDao =
      CotizacionesRespaldoDao(this as AppDatabase);
  late final HistoricoDao historicoDao = HistoricoDao(this as AppDatabase);
  late final AjustesDao ajustesDao = AjustesDao(this as AppDatabase);
  late final OperacionesDao operacionesDao = OperacionesDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usuarios,
    operaciones,
    cotizacionesRespaldo,
    historicoCotizaciones,
    ajustes,
    idxOperacionesUsuarioFecha,
    idxHistoricoCasaCapturado,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuarios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('operaciones', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsuariosTableCreateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  required String nombre,
  required String email,
  required String passwordHash,
  required DateTime creadoEn,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<String> email,
  Value<String> passwordHash,
  Value<DateTime> creadoEn,
});

final class $$UsuariosTableReferences
    extends BaseReferences<_$AppDatabase, $UsuariosTable, UsuarioRow> {
  $$UsuariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OperacionesTable, List<OperacionRow>>
  _operacionesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.operaciones,
    aliasName: 'usuarios__id__operaciones__usuario_id',
  );

  $$OperacionesTableProcessedTableManager get operacionesRefs {
    final manager = $$OperacionesTableTableManager(
      $_db,
      $_db.operaciones,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_operacionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsuariosTableFilterComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> operacionesRefs(
    Expression<bool> Function($$OperacionesTableFilterComposer f) f,
  ) {
    final $$OperacionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operaciones,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperacionesTableFilterComposer(
            $db: $db,
            $table: $db.operaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  Expression<T> operacionesRefs<T extends Object>(
    Expression<T> Function($$OperacionesTableAnnotationComposer a) f,
  ) {
    final $$OperacionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operaciones,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperacionesTableAnnotationComposer(
            $db: $db,
            $table: $db.operaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsuariosTable,
          UsuarioRow,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (UsuarioRow, $$UsuariosTableReferences),
          UsuarioRow,
          PrefetchHooks Function({bool operacionesRefs})
        > {
  $$UsuariosTableTableManager(_$AppDatabase db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                nombre: nombre,
                email: email,
                passwordHash: passwordHash,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required String email,
                required String passwordHash,
                required DateTime creadoEn,
              }) => UsuariosCompanion.insert(
                id: id,
                nombre: nombre,
                email: email,
                passwordHash: passwordHash,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, UsuarioRow>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operacionesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (operacionesRefs) db.operaciones],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (operacionesRefs)
                    await $_getPrefetchedDataByColumns<
                      UsuarioRow,
                      $UsuariosTable,
                      OperacionRow,
                      $OperacionesTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsuariosTableReferences
                          ._operacionesRefsTable(db),
                      managerFromTypedResult: (p0) => $$UsuariosTableReferences(
                        db,
                        table,
                        p0,
                      ).operacionesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'usuario_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsuariosTable,
      UsuarioRow,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (UsuarioRow, $$UsuariosTableReferences),
      UsuarioRow,
      PrefetchHooks Function({bool operacionesRefs})
    >;
typedef $$OperacionesTableCreateCompanionBuilder =
    OperacionesCompanion Function({
      Value<int> id,
      required int usuarioId,
      required TipoOperacion tipo,
      required CasaDolar casa,
      required int cantidadCentavos,
      required int precioCentavos,
      required DateTime fecha,
    });
typedef $$OperacionesTableUpdateCompanionBuilder =
    OperacionesCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<TipoOperacion> tipo,
      Value<CasaDolar> casa,
      Value<int> cantidadCentavos,
      Value<int> precioCentavos,
      Value<DateTime> fecha,
    });

final class $$OperacionesTableReferences
    extends BaseReferences<_$AppDatabase, $OperacionesTable, OperacionRow> {
  $$OperacionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('operaciones__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OperacionesTableFilterComposer
    extends Composer<_$AppDatabase, $OperacionesTable> {
  $$OperacionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoOperacion, TipoOperacion, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CasaDolar, CasaDolar, String> get casa =>
      $composableBuilder(
        column: $table.casa,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get cantidadCentavos => $composableBuilder(
    column: $table.cantidadCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $OperacionesTable> {
  $$OperacionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get casa => $composableBuilder(
    column: $table.casa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidadCentavos => $composableBuilder(
    column: $table.cantidadCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OperacionesTable> {
  $$OperacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoOperacion, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CasaDolar, String> get casa =>
      $composableBuilder(column: $table.casa, builder: (column) => column);

  GeneratedColumn<int> get cantidadCentavos => $composableBuilder(
    column: $table.cantidadCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get precioCentavos => $composableBuilder(
    column: $table.precioCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OperacionesTable,
          OperacionRow,
          $$OperacionesTableFilterComposer,
          $$OperacionesTableOrderingComposer,
          $$OperacionesTableAnnotationComposer,
          $$OperacionesTableCreateCompanionBuilder,
          $$OperacionesTableUpdateCompanionBuilder,
          (OperacionRow, $$OperacionesTableReferences),
          OperacionRow,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$OperacionesTableTableManager(_$AppDatabase db, $OperacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OperacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OperacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OperacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<TipoOperacion> tipo = const Value.absent(),
                Value<CasaDolar> casa = const Value.absent(),
                Value<int> cantidadCentavos = const Value.absent(),
                Value<int> precioCentavos = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
              }) => OperacionesCompanion(
                id: id,
                usuarioId: usuarioId,
                tipo: tipo,
                casa: casa,
                cantidadCentavos: cantidadCentavos,
                precioCentavos: precioCentavos,
                fecha: fecha,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required TipoOperacion tipo,
                required CasaDolar casa,
                required int cantidadCentavos,
                required int precioCentavos,
                required DateTime fecha,
              }) => OperacionesCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                tipo: tipo,
                casa: casa,
                cantidadCentavos: cantidadCentavos,
                precioCentavos: precioCentavos,
                fecha: fecha,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OperacionesTable, OperacionRow>(table),
                  $$OperacionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$OperacionesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$OperacionesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OperacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OperacionesTable,
      OperacionRow,
      $$OperacionesTableFilterComposer,
      $$OperacionesTableOrderingComposer,
      $$OperacionesTableAnnotationComposer,
      $$OperacionesTableCreateCompanionBuilder,
      $$OperacionesTableUpdateCompanionBuilder,
      (OperacionRow, $$OperacionesTableReferences),
      OperacionRow,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$CotizacionesRespaldoTableCreateCompanionBuilder =
    CotizacionesRespaldoCompanion Function({
      required CasaDolar casa,
      Value<int?> compraCentavos,
      Value<int?> ventaCentavos,
      Value<DateTime?> fechaActualizacion,
      required DateTime guardadoEn,
      Value<int> rowid,
    });
typedef $$CotizacionesRespaldoTableUpdateCompanionBuilder =
    CotizacionesRespaldoCompanion Function({
      Value<CasaDolar> casa,
      Value<int?> compraCentavos,
      Value<int?> ventaCentavos,
      Value<DateTime?> fechaActualizacion,
      Value<DateTime> guardadoEn,
      Value<int> rowid,
    });

class $$CotizacionesRespaldoTableFilterComposer
    extends Composer<_$AppDatabase, $CotizacionesRespaldoTable> {
  $$CotizacionesRespaldoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<CasaDolar, CasaDolar, String> get casa =>
      $composableBuilder(
        column: $table.casa,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaActualizacion => $composableBuilder(
    column: $table.fechaActualizacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CotizacionesRespaldoTableOrderingComposer
    extends Composer<_$AppDatabase, $CotizacionesRespaldoTable> {
  $$CotizacionesRespaldoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get casa => $composableBuilder(
    column: $table.casa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaActualizacion => $composableBuilder(
    column: $table.fechaActualizacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CotizacionesRespaldoTableAnnotationComposer
    extends Composer<_$AppDatabase, $CotizacionesRespaldoTable> {
  $$CotizacionesRespaldoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<CasaDolar, String> get casa =>
      $composableBuilder(column: $table.casa, builder: (column) => column);

  GeneratedColumn<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaActualizacion => $composableBuilder(
    column: $table.fechaActualizacion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => column,
  );
}

class $$CotizacionesRespaldoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CotizacionesRespaldoTable,
          CotizacionRespaldoRow,
          $$CotizacionesRespaldoTableFilterComposer,
          $$CotizacionesRespaldoTableOrderingComposer,
          $$CotizacionesRespaldoTableAnnotationComposer,
          $$CotizacionesRespaldoTableCreateCompanionBuilder,
          $$CotizacionesRespaldoTableUpdateCompanionBuilder,
          (
            CotizacionRespaldoRow,
            BaseReferences<
              _$AppDatabase,
              $CotizacionesRespaldoTable,
              CotizacionRespaldoRow
            >,
          ),
          CotizacionRespaldoRow,
          PrefetchHooks Function()
        > {
  $$CotizacionesRespaldoTableTableManager(
    _$AppDatabase db,
    $CotizacionesRespaldoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CotizacionesRespaldoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CotizacionesRespaldoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CotizacionesRespaldoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<CasaDolar> casa = const Value.absent(),
                Value<int?> compraCentavos = const Value.absent(),
                Value<int?> ventaCentavos = const Value.absent(),
                Value<DateTime?> fechaActualizacion = const Value.absent(),
                Value<DateTime> guardadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CotizacionesRespaldoCompanion(
                casa: casa,
                compraCentavos: compraCentavos,
                ventaCentavos: ventaCentavos,
                fechaActualizacion: fechaActualizacion,
                guardadoEn: guardadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required CasaDolar casa,
                Value<int?> compraCentavos = const Value.absent(),
                Value<int?> ventaCentavos = const Value.absent(),
                Value<DateTime?> fechaActualizacion = const Value.absent(),
                required DateTime guardadoEn,
                Value<int> rowid = const Value.absent(),
              }) => CotizacionesRespaldoCompanion.insert(
                casa: casa,
                compraCentavos: compraCentavos,
                ventaCentavos: ventaCentavos,
                fechaActualizacion: fechaActualizacion,
                guardadoEn: guardadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CotizacionesRespaldoTable,
                    CotizacionRespaldoRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CotizacionesRespaldoTable,
                    CotizacionRespaldoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CotizacionesRespaldoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CotizacionesRespaldoTable,
      CotizacionRespaldoRow,
      $$CotizacionesRespaldoTableFilterComposer,
      $$CotizacionesRespaldoTableOrderingComposer,
      $$CotizacionesRespaldoTableAnnotationComposer,
      $$CotizacionesRespaldoTableCreateCompanionBuilder,
      $$CotizacionesRespaldoTableUpdateCompanionBuilder,
      (
        CotizacionRespaldoRow,
        BaseReferences<
          _$AppDatabase,
          $CotizacionesRespaldoTable,
          CotizacionRespaldoRow
        >,
      ),
      CotizacionRespaldoRow,
      PrefetchHooks Function()
    >;
typedef $$HistoricoCotizacionesTableCreateCompanionBuilder =
    HistoricoCotizacionesCompanion Function({
      Value<int> id,
      required CasaDolar casa,
      Value<int?> compraCentavos,
      Value<int?> ventaCentavos,
      required DateTime capturadoEn,
      Value<bool> esDemo,
    });
typedef $$HistoricoCotizacionesTableUpdateCompanionBuilder =
    HistoricoCotizacionesCompanion Function({
      Value<int> id,
      Value<CasaDolar> casa,
      Value<int?> compraCentavos,
      Value<int?> ventaCentavos,
      Value<DateTime> capturadoEn,
      Value<bool> esDemo,
    });

class $$HistoricoCotizacionesTableFilterComposer
    extends Composer<_$AppDatabase, $HistoricoCotizacionesTable> {
  $$HistoricoCotizacionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CasaDolar, CasaDolar, String> get casa =>
      $composableBuilder(
        column: $table.casa,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get capturadoEn => $composableBuilder(
    column: $table.capturadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esDemo => $composableBuilder(
    column: $table.esDemo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoricoCotizacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoricoCotizacionesTable> {
  $$HistoricoCotizacionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get casa => $composableBuilder(
    column: $table.casa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get capturadoEn => $composableBuilder(
    column: $table.capturadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esDemo => $composableBuilder(
    column: $table.esDemo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoricoCotizacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoricoCotizacionesTable> {
  $$HistoricoCotizacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CasaDolar, String> get casa =>
      $composableBuilder(column: $table.casa, builder: (column) => column);

  GeneratedColumn<int> get compraCentavos => $composableBuilder(
    column: $table.compraCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ventaCentavos => $composableBuilder(
    column: $table.ventaCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get capturadoEn => $composableBuilder(
    column: $table.capturadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esDemo =>
      $composableBuilder(column: $table.esDemo, builder: (column) => column);
}

class $$HistoricoCotizacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoricoCotizacionesTable,
          HistoricoCotizacionRow,
          $$HistoricoCotizacionesTableFilterComposer,
          $$HistoricoCotizacionesTableOrderingComposer,
          $$HistoricoCotizacionesTableAnnotationComposer,
          $$HistoricoCotizacionesTableCreateCompanionBuilder,
          $$HistoricoCotizacionesTableUpdateCompanionBuilder,
          (
            HistoricoCotizacionRow,
            BaseReferences<
              _$AppDatabase,
              $HistoricoCotizacionesTable,
              HistoricoCotizacionRow
            >,
          ),
          HistoricoCotizacionRow,
          PrefetchHooks Function()
        > {
  $$HistoricoCotizacionesTableTableManager(
    _$AppDatabase db,
    $HistoricoCotizacionesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoricoCotizacionesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HistoricoCotizacionesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HistoricoCotizacionesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<CasaDolar> casa = const Value.absent(),
                Value<int?> compraCentavos = const Value.absent(),
                Value<int?> ventaCentavos = const Value.absent(),
                Value<DateTime> capturadoEn = const Value.absent(),
                Value<bool> esDemo = const Value.absent(),
              }) => HistoricoCotizacionesCompanion(
                id: id,
                casa: casa,
                compraCentavos: compraCentavos,
                ventaCentavos: ventaCentavos,
                capturadoEn: capturadoEn,
                esDemo: esDemo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required CasaDolar casa,
                Value<int?> compraCentavos = const Value.absent(),
                Value<int?> ventaCentavos = const Value.absent(),
                required DateTime capturadoEn,
                Value<bool> esDemo = const Value.absent(),
              }) => HistoricoCotizacionesCompanion.insert(
                id: id,
                casa: casa,
                compraCentavos: compraCentavos,
                ventaCentavos: ventaCentavos,
                capturadoEn: capturadoEn,
                esDemo: esDemo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HistoricoCotizacionesTable,
                    HistoricoCotizacionRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoricoCotizacionesTable,
                    HistoricoCotizacionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoricoCotizacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoricoCotizacionesTable,
      HistoricoCotizacionRow,
      $$HistoricoCotizacionesTableFilterComposer,
      $$HistoricoCotizacionesTableOrderingComposer,
      $$HistoricoCotizacionesTableAnnotationComposer,
      $$HistoricoCotizacionesTableCreateCompanionBuilder,
      $$HistoricoCotizacionesTableUpdateCompanionBuilder,
      (
        HistoricoCotizacionRow,
        BaseReferences<
          _$AppDatabase,
          $HistoricoCotizacionesTable,
          HistoricoCotizacionRow
        >,
      ),
      HistoricoCotizacionRow,
      PrefetchHooks Function()
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AjustesTable,
          AjusteRow,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (AjusteRow, BaseReferences<_$AppDatabase, $AjustesTable, AjusteRow>),
          AjusteRow,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$AppDatabase db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, AjusteRow>(table),
                  BaseReferences<_$AppDatabase, $AjustesTable, AjusteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AjustesTable,
      AjusteRow,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (AjusteRow, BaseReferences<_$AppDatabase, $AjustesTable, AjusteRow>),
      AjusteRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$OperacionesTableTableManager get operaciones =>
      $$OperacionesTableTableManager(_db, _db.operaciones);
  $$CotizacionesRespaldoTableTableManager get cotizacionesRespaldo =>
      $$CotizacionesRespaldoTableTableManager(_db, _db.cotizacionesRespaldo);
  $$HistoricoCotizacionesTableTableManager get historicoCotizaciones =>
      $$HistoricoCotizacionesTableTableManager(_db, _db.historicoCotizaciones);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
}

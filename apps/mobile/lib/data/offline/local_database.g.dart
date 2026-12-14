// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta('username');
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _washerIdMeta = const VerificationMeta('washerId');
  @override
  late final GeneratedColumn<String> washerId = GeneratedColumn<String>(
    'washer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signedInMeta = const VerificationMeta('signedIn');
  @override
  late final GeneratedColumn<bool> signedIn = GeneratedColumn<bool>(
    'signed_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("signed_in" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, username, role, washerId, expiresAt, signedIn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(Insertable<Account> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(_usernameMeta, username.isAcceptableOrUnknown(data['username']!, _usernameMeta));
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(_roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('washer_id')) {
      context.handle(_washerIdMeta, washerId.isAcceptableOrUnknown(data['washer_id']!, _washerIdMeta));
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta, expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('signed_in')) {
      context.handle(_signedInMeta, signedIn.isAcceptableOrUnknown(data['signed_in']!, _signedInMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      username: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}username'])!,
      role: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      washerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}washer_id']),
      expiresAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}expires_at']),
      signedIn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}signed_in'])!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String ownerId;
  final String username;
  final String role;
  final String? washerId;
  final int? expiresAt;
  final bool signedIn;
  const Account({
    required this.ownerId,
    required this.username,
    required this.role,
    this.washerId,
    this.expiresAt,
    required this.signedIn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['username'] = Variable<String>(username);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || washerId != null) {
      map['washer_id'] = Variable<String>(washerId);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<int>(expiresAt);
    }
    map['signed_in'] = Variable<bool>(signedIn);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      ownerId: Value(ownerId),
      username: Value(username),
      role: Value(role),
      washerId: washerId == null && nullToAbsent ? const Value.absent() : Value(washerId),
      expiresAt: expiresAt == null && nullToAbsent ? const Value.absent() : Value(expiresAt),
      signedIn: Value(signedIn),
    );
  }

  factory Account.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      username: serializer.fromJson<String>(json['username']),
      role: serializer.fromJson<String>(json['role']),
      washerId: serializer.fromJson<String?>(json['washerId']),
      expiresAt: serializer.fromJson<int?>(json['expiresAt']),
      signedIn: serializer.fromJson<bool>(json['signedIn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'username': serializer.toJson<String>(username),
      'role': serializer.toJson<String>(role),
      'washerId': serializer.toJson<String?>(washerId),
      'expiresAt': serializer.toJson<int?>(expiresAt),
      'signedIn': serializer.toJson<bool>(signedIn),
    };
  }

  Account copyWith({
    String? ownerId,
    String? username,
    String? role,
    Value<String?> washerId = const Value.absent(),
    Value<int?> expiresAt = const Value.absent(),
    bool? signedIn,
  }) => Account(
    ownerId: ownerId ?? this.ownerId,
    username: username ?? this.username,
    role: role ?? this.role,
    washerId: washerId.present ? washerId.value : this.washerId,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    signedIn: signedIn ?? this.signedIn,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      username: data.username.present ? data.username.value : this.username,
      role: data.role.present ? data.role.value : this.role,
      washerId: data.washerId.present ? data.washerId.value : this.washerId,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      signedIn: data.signedIn.present ? data.signedIn.value : this.signedIn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('ownerId: $ownerId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('washerId: $washerId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signedIn: $signedIn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, username, role, washerId, expiresAt, signedIn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.ownerId == this.ownerId &&
          other.username == this.username &&
          other.role == this.role &&
          other.washerId == this.washerId &&
          other.expiresAt == this.expiresAt &&
          other.signedIn == this.signedIn);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> ownerId;
  final Value<String> username;
  final Value<String> role;
  final Value<String?> washerId;
  final Value<int?> expiresAt;
  final Value<bool> signedIn;
  final Value<int> rowid;
  const AccountsCompanion({
    this.ownerId = const Value.absent(),
    this.username = const Value.absent(),
    this.role = const Value.absent(),
    this.washerId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.signedIn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String ownerId,
    required String username,
    required String role,
    this.washerId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.signedIn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       username = Value(username),
       role = Value(role);
  static Insertable<Account> custom({
    Expression<String>? ownerId,
    Expression<String>? username,
    Expression<String>? role,
    Expression<String>? washerId,
    Expression<int>? expiresAt,
    Expression<bool>? signedIn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (username != null) 'username': username,
      if (role != null) 'role': role,
      if (washerId != null) 'washer_id': washerId,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (signedIn != null) 'signed_in': signedIn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? username,
    Value<String>? role,
    Value<String?>? washerId,
    Value<int?>? expiresAt,
    Value<bool>? signedIn,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      ownerId: ownerId ?? this.ownerId,
      username: username ?? this.username,
      role: role ?? this.role,
      washerId: washerId ?? this.washerId,
      expiresAt: expiresAt ?? this.expiresAt,
      signedIn: signedIn ?? this.signedIn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (washerId.present) {
      map['washer_id'] = Variable<String>(washerId.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (signedIn.present) {
      map['signed_in'] = Variable<bool>(signedIn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('washerId: $washerId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('signedIn: $signedIn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConfirmedRequestsTable extends ConfirmedRequests with TableInfo<$ConfirmedRequestsTable, ConfirmedRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfirmedRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, requestId, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'confirmed_requests';
  @override
  VerificationContext validateIntegrity(Insertable<ConfirmedRequest> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, requestId};
  @override
  ConfirmedRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfirmedRequest(
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
    );
  }

  @override
  $ConfirmedRequestsTable createAlias(String alias) {
    return $ConfirmedRequestsTable(attachedDatabase, alias);
  }
}

class ConfirmedRequest extends DataClass implements Insertable<ConfirmedRequest> {
  final String ownerId;
  final String requestId;
  final String body;
  const ConfirmedRequest({required this.ownerId, required this.requestId, required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['request_id'] = Variable<String>(requestId);
    map['body'] = Variable<String>(body);
    return map;
  }

  ConfirmedRequestsCompanion toCompanion(bool nullToAbsent) {
    return ConfirmedRequestsCompanion(ownerId: Value(ownerId), requestId: Value(requestId), body: Value(body));
  }

  factory ConfirmedRequest.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfirmedRequest(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'requestId': serializer.toJson<String>(requestId),
      'body': serializer.toJson<String>(body),
    };
  }

  ConfirmedRequest copyWith({String? ownerId, String? requestId, String? body}) => ConfirmedRequest(
    ownerId: ownerId ?? this.ownerId,
    requestId: requestId ?? this.requestId,
    body: body ?? this.body,
  );
  ConfirmedRequest copyWithCompanion(ConfirmedRequestsCompanion data) {
    return ConfirmedRequest(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedRequest(')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, requestId, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfirmedRequest &&
          other.ownerId == this.ownerId &&
          other.requestId == this.requestId &&
          other.body == this.body);
}

class ConfirmedRequestsCompanion extends UpdateCompanion<ConfirmedRequest> {
  final Value<String> ownerId;
  final Value<String> requestId;
  final Value<String> body;
  final Value<int> rowid;
  const ConfirmedRequestsCompanion({
    this.ownerId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfirmedRequestsCompanion.insert({
    required String ownerId,
    required String requestId,
    required String body,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       requestId = Value(requestId),
       body = Value(body);
  static Insertable<ConfirmedRequest> custom({
    Expression<String>? ownerId,
    Expression<String>? requestId,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (requestId != null) 'request_id': requestId,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfirmedRequestsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? requestId,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return ConfirmedRequestsCompanion(
      ownerId: ownerId ?? this.ownerId,
      requestId: requestId ?? this.requestId,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfirmedRequestsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectionsTable extends Projections with TableInfo<$ProjectionsTable, Projection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, requestId, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projections';
  @override
  VerificationContext validateIntegrity(Insertable<Projection> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, requestId};
  @override
  Projection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Projection(
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
    );
  }

  @override
  $ProjectionsTable createAlias(String alias) {
    return $ProjectionsTable(attachedDatabase, alias);
  }
}

class Projection extends DataClass implements Insertable<Projection> {
  final String ownerId;
  final String requestId;
  final String body;
  const Projection({required this.ownerId, required this.requestId, required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['request_id'] = Variable<String>(requestId);
    map['body'] = Variable<String>(body);
    return map;
  }

  ProjectionsCompanion toCompanion(bool nullToAbsent) {
    return ProjectionsCompanion(ownerId: Value(ownerId), requestId: Value(requestId), body: Value(body));
  }

  factory Projection.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Projection(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'requestId': serializer.toJson<String>(requestId),
      'body': serializer.toJson<String>(body),
    };
  }

  Projection copyWith({String? ownerId, String? requestId, String? body}) =>
      Projection(ownerId: ownerId ?? this.ownerId, requestId: requestId ?? this.requestId, body: body ?? this.body);
  Projection copyWithCompanion(ProjectionsCompanion data) {
    return Projection(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Projection(')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, requestId, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Projection &&
          other.ownerId == this.ownerId &&
          other.requestId == this.requestId &&
          other.body == this.body);
}

class ProjectionsCompanion extends UpdateCompanion<Projection> {
  final Value<String> ownerId;
  final Value<String> requestId;
  final Value<String> body;
  final Value<int> rowid;
  const ProjectionsCompanion({
    this.ownerId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectionsCompanion.insert({
    required String ownerId,
    required String requestId,
    required String body,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       requestId = Value(requestId),
       body = Value(body);
  static Insertable<Projection> custom({
    Expression<String>? ownerId,
    Expression<String>? requestId,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (requestId != null) 'request_id': requestId,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectionsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? requestId,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return ProjectionsCompanion(
      ownerId: ownerId ?? this.ownerId,
      requestId: requestId ?? this.requestId,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectionsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QueuedChangesTable extends QueuedChanges with TableInfo<$QueuedChangesTable, QueuedChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _changeKeyMeta = const VerificationMeta('changeKey');
  @override
  late final GeneratedColumn<String> changeKey = GeneratedColumn<String>(
    'change_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedVersionMeta = const VerificationMeta('expectedVersion');
  @override
  late final GeneratedColumn<int> expectedVersion = GeneratedColumn<int>(
    'expected_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousKeyMeta = const VerificationMeta('previousKey');
  @override
  late final GeneratedColumn<String> previousKey = GeneratedColumn<String>(
    'previous_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
    'next_attempt_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    changeKey,
    ownerId,
    requestId,
    kind,
    expectedVersion,
    reason,
    latitude,
    longitude,
    previousKey,
    recordedAt,
    attempts,
    nextAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_changes';
  @override
  VerificationContext validateIntegrity(Insertable<QueuedChange> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('change_key')) {
      context.handle(_changeKeyMeta, changeKey.isAcceptableOrUnknown(data['change_key']!, _changeKeyMeta));
    } else if (isInserting) {
      context.missing(_changeKeyMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('expected_version')) {
      context.handle(
        _expectedVersionMeta,
        expectedVersion.isAcceptableOrUnknown(data['expected_version']!, _expectedVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_expectedVersionMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta, latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta, longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('previous_key')) {
      context.handle(_previousKeyMeta, previousKey.isAcceptableOrUnknown(data['previous_key']!, _previousKeyMeta));
    }
    if (data.containsKey('recorded_at')) {
      context.handle(_recordedAtMeta, recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(data['next_attempt_at']!, _nextAttemptAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextAttemptAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  QueuedChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedChange(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      changeKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}change_key'])!,
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      expectedVersion: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}expected_version'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      latitude: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      previousKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}previous_key']),
      recordedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}recorded_at'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}next_attempt_at'])!,
    );
  }

  @override
  $QueuedChangesTable createAlias(String alias) {
    return $QueuedChangesTable(attachedDatabase, alias);
  }
}

class QueuedChange extends DataClass implements Insertable<QueuedChange> {
  final int seq;
  final String changeKey;
  final String ownerId;
  final String requestId;
  final String kind;
  final int expectedVersion;
  final String reason;
  final double? latitude;
  final double? longitude;
  final String? previousKey;
  final int recordedAt;
  final int attempts;
  final int nextAttemptAt;
  const QueuedChange({
    required this.seq,
    required this.changeKey,
    required this.ownerId,
    required this.requestId,
    required this.kind,
    required this.expectedVersion,
    required this.reason,
    this.latitude,
    this.longitude,
    this.previousKey,
    required this.recordedAt,
    required this.attempts,
    required this.nextAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['change_key'] = Variable<String>(changeKey);
    map['owner_id'] = Variable<String>(ownerId);
    map['request_id'] = Variable<String>(requestId);
    map['kind'] = Variable<String>(kind);
    map['expected_version'] = Variable<int>(expectedVersion);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || previousKey != null) {
      map['previous_key'] = Variable<String>(previousKey);
    }
    map['recorded_at'] = Variable<int>(recordedAt);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    return map;
  }

  QueuedChangesCompanion toCompanion(bool nullToAbsent) {
    return QueuedChangesCompanion(
      seq: Value(seq),
      changeKey: Value(changeKey),
      ownerId: Value(ownerId),
      requestId: Value(requestId),
      kind: Value(kind),
      expectedVersion: Value(expectedVersion),
      reason: Value(reason),
      latitude: latitude == null && nullToAbsent ? const Value.absent() : Value(latitude),
      longitude: longitude == null && nullToAbsent ? const Value.absent() : Value(longitude),
      previousKey: previousKey == null && nullToAbsent ? const Value.absent() : Value(previousKey),
      recordedAt: Value(recordedAt),
      attempts: Value(attempts),
      nextAttemptAt: Value(nextAttemptAt),
    );
  }

  factory QueuedChange.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedChange(
      seq: serializer.fromJson<int>(json['seq']),
      changeKey: serializer.fromJson<String>(json['changeKey']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      kind: serializer.fromJson<String>(json['kind']),
      expectedVersion: serializer.fromJson<int>(json['expectedVersion']),
      reason: serializer.fromJson<String>(json['reason']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      previousKey: serializer.fromJson<String?>(json['previousKey']),
      recordedAt: serializer.fromJson<int>(json['recordedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<int>(json['nextAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'changeKey': serializer.toJson<String>(changeKey),
      'ownerId': serializer.toJson<String>(ownerId),
      'requestId': serializer.toJson<String>(requestId),
      'kind': serializer.toJson<String>(kind),
      'expectedVersion': serializer.toJson<int>(expectedVersion),
      'reason': serializer.toJson<String>(reason),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'previousKey': serializer.toJson<String?>(previousKey),
      'recordedAt': serializer.toJson<int>(recordedAt),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<int>(nextAttemptAt),
    };
  }

  QueuedChange copyWith({
    int? seq,
    String? changeKey,
    String? ownerId,
    String? requestId,
    String? kind,
    int? expectedVersion,
    String? reason,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> previousKey = const Value.absent(),
    int? recordedAt,
    int? attempts,
    int? nextAttemptAt,
  }) => QueuedChange(
    seq: seq ?? this.seq,
    changeKey: changeKey ?? this.changeKey,
    ownerId: ownerId ?? this.ownerId,
    requestId: requestId ?? this.requestId,
    kind: kind ?? this.kind,
    expectedVersion: expectedVersion ?? this.expectedVersion,
    reason: reason ?? this.reason,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    previousKey: previousKey.present ? previousKey.value : this.previousKey,
    recordedAt: recordedAt ?? this.recordedAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
  );
  QueuedChange copyWithCompanion(QueuedChangesCompanion data) {
    return QueuedChange(
      seq: data.seq.present ? data.seq.value : this.seq,
      changeKey: data.changeKey.present ? data.changeKey.value : this.changeKey,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      kind: data.kind.present ? data.kind.value : this.kind,
      expectedVersion: data.expectedVersion.present ? data.expectedVersion.value : this.expectedVersion,
      reason: data.reason.present ? data.reason.value : this.reason,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      previousKey: data.previousKey.present ? data.previousKey.value : this.previousKey,
      recordedAt: data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedChange(')
          ..write('seq: $seq, ')
          ..write('changeKey: $changeKey, ')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('kind: $kind, ')
          ..write('expectedVersion: $expectedVersion, ')
          ..write('reason: $reason, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('previousKey: $previousKey, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    changeKey,
    ownerId,
    requestId,
    kind,
    expectedVersion,
    reason,
    latitude,
    longitude,
    previousKey,
    recordedAt,
    attempts,
    nextAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedChange &&
          other.seq == this.seq &&
          other.changeKey == this.changeKey &&
          other.ownerId == this.ownerId &&
          other.requestId == this.requestId &&
          other.kind == this.kind &&
          other.expectedVersion == this.expectedVersion &&
          other.reason == this.reason &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.previousKey == this.previousKey &&
          other.recordedAt == this.recordedAt &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt);
}

class QueuedChangesCompanion extends UpdateCompanion<QueuedChange> {
  final Value<int> seq;
  final Value<String> changeKey;
  final Value<String> ownerId;
  final Value<String> requestId;
  final Value<String> kind;
  final Value<int> expectedVersion;
  final Value<String> reason;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> previousKey;
  final Value<int> recordedAt;
  final Value<int> attempts;
  final Value<int> nextAttemptAt;
  const QueuedChangesCompanion({
    this.seq = const Value.absent(),
    this.changeKey = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.kind = const Value.absent(),
    this.expectedVersion = const Value.absent(),
    this.reason = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.previousKey = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
  });
  QueuedChangesCompanion.insert({
    this.seq = const Value.absent(),
    required String changeKey,
    required String ownerId,
    required String requestId,
    required String kind,
    required int expectedVersion,
    this.reason = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.previousKey = const Value.absent(),
    required int recordedAt,
    this.attempts = const Value.absent(),
    required int nextAttemptAt,
  }) : changeKey = Value(changeKey),
       ownerId = Value(ownerId),
       requestId = Value(requestId),
       kind = Value(kind),
       expectedVersion = Value(expectedVersion),
       recordedAt = Value(recordedAt),
       nextAttemptAt = Value(nextAttemptAt);
  static Insertable<QueuedChange> custom({
    Expression<int>? seq,
    Expression<String>? changeKey,
    Expression<String>? ownerId,
    Expression<String>? requestId,
    Expression<String>? kind,
    Expression<int>? expectedVersion,
    Expression<String>? reason,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? previousKey,
    Expression<int>? recordedAt,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (changeKey != null) 'change_key': changeKey,
      if (ownerId != null) 'owner_id': ownerId,
      if (requestId != null) 'request_id': requestId,
      if (kind != null) 'kind': kind,
      if (expectedVersion != null) 'expected_version': expectedVersion,
      if (reason != null) 'reason': reason,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (previousKey != null) 'previous_key': previousKey,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
    });
  }

  QueuedChangesCompanion copyWith({
    Value<int>? seq,
    Value<String>? changeKey,
    Value<String>? ownerId,
    Value<String>? requestId,
    Value<String>? kind,
    Value<int>? expectedVersion,
    Value<String>? reason,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? previousKey,
    Value<int>? recordedAt,
    Value<int>? attempts,
    Value<int>? nextAttemptAt,
  }) {
    return QueuedChangesCompanion(
      seq: seq ?? this.seq,
      changeKey: changeKey ?? this.changeKey,
      ownerId: ownerId ?? this.ownerId,
      requestId: requestId ?? this.requestId,
      kind: kind ?? this.kind,
      expectedVersion: expectedVersion ?? this.expectedVersion,
      reason: reason ?? this.reason,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      previousKey: previousKey ?? this.previousKey,
      recordedAt: recordedAt ?? this.recordedAt,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (changeKey.present) {
      map['change_key'] = Variable<String>(changeKey.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (expectedVersion.present) {
      map['expected_version'] = Variable<int>(expectedVersion.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (previousKey.present) {
      map['previous_key'] = Variable<String>(previousKey.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedChangesCompanion(')
          ..write('seq: $seq, ')
          ..write('changeKey: $changeKey, ')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('kind: $kind, ')
          ..write('expectedVersion: $expectedVersion, ')
          ..write('reason: $reason, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('previousKey: $previousKey, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }
}

class $RejectedChangesTable extends RejectedChanges with TableInfo<$RejectedChangesTable, RejectedChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RejectedChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _changeKeyMeta = const VerificationMeta('changeKey');
  @override
  late final GeneratedColumn<String> changeKey = GeneratedColumn<String>(
    'change_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestIdMeta = const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
    'request_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedVersionMeta = const VerificationMeta('expectedVersion');
  @override
  late final GeneratedColumn<int> expectedVersion = GeneratedColumn<int>(
    'expected_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _previousKeyMeta = const VerificationMeta('previousKey');
  @override
  late final GeneratedColumn<String> previousKey = GeneratedColumn<String>(
    'previous_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rejectedAtMeta = const VerificationMeta('rejectedAt');
  @override
  late final GeneratedColumn<int> rejectedAt = GeneratedColumn<int>(
    'rejected_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    changeKey,
    ownerId,
    requestId,
    kind,
    expectedVersion,
    reason,
    previousKey,
    error,
    rejectedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rejected_changes';
  @override
  VerificationContext validateIntegrity(Insertable<RejectedChange> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('change_key')) {
      context.handle(_changeKeyMeta, changeKey.isAcceptableOrUnknown(data['change_key']!, _changeKeyMeta));
    } else if (isInserting) {
      context.missing(_changeKeyMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta, requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('expected_version')) {
      context.handle(
        _expectedVersionMeta,
        expectedVersion.isAcceptableOrUnknown(data['expected_version']!, _expectedVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_expectedVersionMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('previous_key')) {
      context.handle(_previousKeyMeta, previousKey.isAcceptableOrUnknown(data['previous_key']!, _previousKeyMeta));
    }
    if (data.containsKey('error')) {
      context.handle(_errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    } else if (isInserting) {
      context.missing(_errorMeta);
    }
    if (data.containsKey('rejected_at')) {
      context.handle(_rejectedAtMeta, rejectedAt.isAcceptableOrUnknown(data['rejected_at']!, _rejectedAtMeta));
    } else if (isInserting) {
      context.missing(_rejectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {changeKey};
  @override
  RejectedChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RejectedChange(
      changeKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}change_key'])!,
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      requestId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      expectedVersion: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}expected_version'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      previousKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}previous_key']),
      error: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}error'])!,
      rejectedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}rejected_at'])!,
    );
  }

  @override
  $RejectedChangesTable createAlias(String alias) {
    return $RejectedChangesTable(attachedDatabase, alias);
  }
}

class RejectedChange extends DataClass implements Insertable<RejectedChange> {
  final String changeKey;
  final String ownerId;
  final String requestId;
  final String kind;
  final int expectedVersion;
  final String reason;
  final String? previousKey;
  final String error;
  final int rejectedAt;
  const RejectedChange({
    required this.changeKey,
    required this.ownerId,
    required this.requestId,
    required this.kind,
    required this.expectedVersion,
    required this.reason,
    this.previousKey,
    required this.error,
    required this.rejectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['change_key'] = Variable<String>(changeKey);
    map['owner_id'] = Variable<String>(ownerId);
    map['request_id'] = Variable<String>(requestId);
    map['kind'] = Variable<String>(kind);
    map['expected_version'] = Variable<int>(expectedVersion);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || previousKey != null) {
      map['previous_key'] = Variable<String>(previousKey);
    }
    map['error'] = Variable<String>(error);
    map['rejected_at'] = Variable<int>(rejectedAt);
    return map;
  }

  RejectedChangesCompanion toCompanion(bool nullToAbsent) {
    return RejectedChangesCompanion(
      changeKey: Value(changeKey),
      ownerId: Value(ownerId),
      requestId: Value(requestId),
      kind: Value(kind),
      expectedVersion: Value(expectedVersion),
      reason: Value(reason),
      previousKey: previousKey == null && nullToAbsent ? const Value.absent() : Value(previousKey),
      error: Value(error),
      rejectedAt: Value(rejectedAt),
    );
  }

  factory RejectedChange.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RejectedChange(
      changeKey: serializer.fromJson<String>(json['changeKey']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      requestId: serializer.fromJson<String>(json['requestId']),
      kind: serializer.fromJson<String>(json['kind']),
      expectedVersion: serializer.fromJson<int>(json['expectedVersion']),
      reason: serializer.fromJson<String>(json['reason']),
      previousKey: serializer.fromJson<String?>(json['previousKey']),
      error: serializer.fromJson<String>(json['error']),
      rejectedAt: serializer.fromJson<int>(json['rejectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'changeKey': serializer.toJson<String>(changeKey),
      'ownerId': serializer.toJson<String>(ownerId),
      'requestId': serializer.toJson<String>(requestId),
      'kind': serializer.toJson<String>(kind),
      'expectedVersion': serializer.toJson<int>(expectedVersion),
      'reason': serializer.toJson<String>(reason),
      'previousKey': serializer.toJson<String?>(previousKey),
      'error': serializer.toJson<String>(error),
      'rejectedAt': serializer.toJson<int>(rejectedAt),
    };
  }

  RejectedChange copyWith({
    String? changeKey,
    String? ownerId,
    String? requestId,
    String? kind,
    int? expectedVersion,
    String? reason,
    Value<String?> previousKey = const Value.absent(),
    String? error,
    int? rejectedAt,
  }) => RejectedChange(
    changeKey: changeKey ?? this.changeKey,
    ownerId: ownerId ?? this.ownerId,
    requestId: requestId ?? this.requestId,
    kind: kind ?? this.kind,
    expectedVersion: expectedVersion ?? this.expectedVersion,
    reason: reason ?? this.reason,
    previousKey: previousKey.present ? previousKey.value : this.previousKey,
    error: error ?? this.error,
    rejectedAt: rejectedAt ?? this.rejectedAt,
  );
  RejectedChange copyWithCompanion(RejectedChangesCompanion data) {
    return RejectedChange(
      changeKey: data.changeKey.present ? data.changeKey.value : this.changeKey,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      kind: data.kind.present ? data.kind.value : this.kind,
      expectedVersion: data.expectedVersion.present ? data.expectedVersion.value : this.expectedVersion,
      reason: data.reason.present ? data.reason.value : this.reason,
      previousKey: data.previousKey.present ? data.previousKey.value : this.previousKey,
      error: data.error.present ? data.error.value : this.error,
      rejectedAt: data.rejectedAt.present ? data.rejectedAt.value : this.rejectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RejectedChange(')
          ..write('changeKey: $changeKey, ')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('kind: $kind, ')
          ..write('expectedVersion: $expectedVersion, ')
          ..write('reason: $reason, ')
          ..write('previousKey: $previousKey, ')
          ..write('error: $error, ')
          ..write('rejectedAt: $rejectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(changeKey, ownerId, requestId, kind, expectedVersion, reason, previousKey, error, rejectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RejectedChange &&
          other.changeKey == this.changeKey &&
          other.ownerId == this.ownerId &&
          other.requestId == this.requestId &&
          other.kind == this.kind &&
          other.expectedVersion == this.expectedVersion &&
          other.reason == this.reason &&
          other.previousKey == this.previousKey &&
          other.error == this.error &&
          other.rejectedAt == this.rejectedAt);
}

class RejectedChangesCompanion extends UpdateCompanion<RejectedChange> {
  final Value<String> changeKey;
  final Value<String> ownerId;
  final Value<String> requestId;
  final Value<String> kind;
  final Value<int> expectedVersion;
  final Value<String> reason;
  final Value<String?> previousKey;
  final Value<String> error;
  final Value<int> rejectedAt;
  final Value<int> rowid;
  const RejectedChangesCompanion({
    this.changeKey = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.requestId = const Value.absent(),
    this.kind = const Value.absent(),
    this.expectedVersion = const Value.absent(),
    this.reason = const Value.absent(),
    this.previousKey = const Value.absent(),
    this.error = const Value.absent(),
    this.rejectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RejectedChangesCompanion.insert({
    required String changeKey,
    required String ownerId,
    required String requestId,
    required String kind,
    required int expectedVersion,
    this.reason = const Value.absent(),
    this.previousKey = const Value.absent(),
    required String error,
    required int rejectedAt,
    this.rowid = const Value.absent(),
  }) : changeKey = Value(changeKey),
       ownerId = Value(ownerId),
       requestId = Value(requestId),
       kind = Value(kind),
       expectedVersion = Value(expectedVersion),
       error = Value(error),
       rejectedAt = Value(rejectedAt);
  static Insertable<RejectedChange> custom({
    Expression<String>? changeKey,
    Expression<String>? ownerId,
    Expression<String>? requestId,
    Expression<String>? kind,
    Expression<int>? expectedVersion,
    Expression<String>? reason,
    Expression<String>? previousKey,
    Expression<String>? error,
    Expression<int>? rejectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (changeKey != null) 'change_key': changeKey,
      if (ownerId != null) 'owner_id': ownerId,
      if (requestId != null) 'request_id': requestId,
      if (kind != null) 'kind': kind,
      if (expectedVersion != null) 'expected_version': expectedVersion,
      if (reason != null) 'reason': reason,
      if (previousKey != null) 'previous_key': previousKey,
      if (error != null) 'error': error,
      if (rejectedAt != null) 'rejected_at': rejectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RejectedChangesCompanion copyWith({
    Value<String>? changeKey,
    Value<String>? ownerId,
    Value<String>? requestId,
    Value<String>? kind,
    Value<int>? expectedVersion,
    Value<String>? reason,
    Value<String?>? previousKey,
    Value<String>? error,
    Value<int>? rejectedAt,
    Value<int>? rowid,
  }) {
    return RejectedChangesCompanion(
      changeKey: changeKey ?? this.changeKey,
      ownerId: ownerId ?? this.ownerId,
      requestId: requestId ?? this.requestId,
      kind: kind ?? this.kind,
      expectedVersion: expectedVersion ?? this.expectedVersion,
      reason: reason ?? this.reason,
      previousKey: previousKey ?? this.previousKey,
      error: error ?? this.error,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (changeKey.present) {
      map['change_key'] = Variable<String>(changeKey.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (expectedVersion.present) {
      map['expected_version'] = Variable<int>(expectedVersion.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (previousKey.present) {
      map['previous_key'] = Variable<String>(previousKey.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rejectedAt.present) {
      map['rejected_at'] = Variable<int>(rejectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RejectedChangesCompanion(')
          ..write('changeKey: $changeKey, ')
          ..write('ownerId: $ownerId, ')
          ..write('requestId: $requestId, ')
          ..write('kind: $kind, ')
          ..write('expectedVersion: $expectedVersion, ')
          ..write('reason: $reason, ')
          ..write('previousKey: $previousKey, ')
          ..write('error: $error, ')
          ..write('rejectedAt: $rejectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwnerStatesTable extends OwnerStates with TableInfo<$OwnerStatesTable, OwnerState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnerStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<int> refreshedAt = GeneratedColumn<int>(
    'refreshed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("stale" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, refreshedAt, stale];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owner_states';
  @override
  VerificationContext validateIntegrity(Insertable<OwnerState> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta, ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    }
    if (data.containsKey('stale')) {
      context.handle(_staleMeta, stale.isAcceptableOrUnknown(data['stale']!, _staleMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId};
  @override
  OwnerState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnerState(
      ownerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}refreshed_at']),
      stale: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}stale'])!,
    );
  }

  @override
  $OwnerStatesTable createAlias(String alias) {
    return $OwnerStatesTable(attachedDatabase, alias);
  }
}

class OwnerState extends DataClass implements Insertable<OwnerState> {
  final String ownerId;
  final int? refreshedAt;
  final bool stale;
  const OwnerState({required this.ownerId, this.refreshedAt, required this.stale});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || refreshedAt != null) {
      map['refreshed_at'] = Variable<int>(refreshedAt);
    }
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  OwnerStatesCompanion toCompanion(bool nullToAbsent) {
    return OwnerStatesCompanion(
      ownerId: Value(ownerId),
      refreshedAt: refreshedAt == null && nullToAbsent ? const Value.absent() : Value(refreshedAt),
      stale: Value(stale),
    );
  }

  factory OwnerState.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnerState(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      refreshedAt: serializer.fromJson<int?>(json['refreshedAt']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'refreshedAt': serializer.toJson<int?>(refreshedAt),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  OwnerState copyWith({String? ownerId, Value<int?> refreshedAt = const Value.absent(), bool? stale}) => OwnerState(
    ownerId: ownerId ?? this.ownerId,
    refreshedAt: refreshedAt.present ? refreshedAt.value : this.refreshedAt,
    stale: stale ?? this.stale,
  );
  OwnerState copyWithCompanion(OwnerStatesCompanion data) {
    return OwnerState(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnerState(')
          ..write('ownerId: $ownerId, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, refreshedAt, stale);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnerState &&
          other.ownerId == this.ownerId &&
          other.refreshedAt == this.refreshedAt &&
          other.stale == this.stale);
}

class OwnerStatesCompanion extends UpdateCompanion<OwnerState> {
  final Value<String> ownerId;
  final Value<int?> refreshedAt;
  final Value<bool> stale;
  final Value<int> rowid;
  const OwnerStatesCompanion({
    this.ownerId = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnerStatesCompanion.insert({
    required String ownerId,
    this.refreshedAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId);
  static Insertable<OwnerState> custom({
    Expression<String>? ownerId,
    Expression<int>? refreshedAt,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnerStatesCompanion copyWith({
    Value<String>? ownerId,
    Value<int?>? refreshedAt,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return OwnerStatesCompanion(
      ownerId: ownerId ?? this.ownerId,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      stale: stale ?? this.stale,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<int>(refreshedAt.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnerStatesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $ConfirmedRequestsTable confirmedRequests = $ConfirmedRequestsTable(this);
  late final $ProjectionsTable projections = $ProjectionsTable(this);
  late final $QueuedChangesTable queuedChanges = $QueuedChangesTable(this);
  late final $RejectedChangesTable rejectedChanges = $RejectedChangesTable(this);
  late final $OwnerStatesTable ownerStates = $OwnerStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    confirmedRequests,
    projections,
    queuedChanges,
    rejectedChanges,
    ownerStates,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String ownerId,
  required String username,
  required String role,
  Value<String?> washerId,
  Value<int?> expiresAt,
  Value<bool> signedIn,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> ownerId,
  Value<String> username,
  Value<String> role,
  Value<String?> washerId,
  Value<int?> expiresAt,
  Value<bool> signedIn,
  Value<int> rowid,
});

class $$AccountsTableFilterComposer extends Composer<_$LocalDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get washerId =>
      $composableBuilder(column: $table.washerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get signedIn =>
      $composableBuilder(column: $table.signedIn, builder: (column) => ColumnFilters(column));
}

class $$AccountsTableOrderingComposer extends Composer<_$LocalDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get washerId =>
      $composableBuilder(column: $table.washerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get signedIn =>
      $composableBuilder(column: $table.signedIn, builder: (column) => ColumnOrderings(column));
}

class $$AccountsTableAnnotationComposer extends Composer<_$LocalDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get username => $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get role => $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get washerId => $composableBuilder(column: $table.washerId, builder: (column) => column);

  GeneratedColumn<int> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<bool> get signedIn => $composableBuilder(column: $table.signedIn, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$LocalDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$LocalDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> washerId = const Value.absent(),
                Value<int?> expiresAt = const Value.absent(),
                Value<bool> signedIn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                ownerId: ownerId,
                username: username,
                role: role,
                washerId: washerId,
                expiresAt: expiresAt,
                signedIn: signedIn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String username,
                required String role,
                Value<String?> washerId = const Value.absent(),
                Value<int?> expiresAt = const Value.absent(),
                Value<bool> signedIn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                ownerId: ownerId,
                username: username,
                role: role,
                washerId: washerId,
                expiresAt: expiresAt,
                signedIn: signedIn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  BaseReferences<_$LocalDatabase, $AccountsTable, Account>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$LocalDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$ConfirmedRequestsTableCreateCompanionBuilder = ConfirmedRequestsCompanion Function({
  required String ownerId,
  required String requestId,
  required String body,
  Value<int> rowid,
});
typedef $$ConfirmedRequestsTableUpdateCompanionBuilder = ConfirmedRequestsCompanion Function({
  Value<String> ownerId,
  Value<String> requestId,
  Value<String> body,
  Value<int> rowid,
});

class $$ConfirmedRequestsTableFilterComposer extends Composer<_$LocalDatabase, $ConfirmedRequestsTable> {
  $$ConfirmedRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));
}

class $$ConfirmedRequestsTableOrderingComposer extends Composer<_$LocalDatabase, $ConfirmedRequestsTable> {
  $$ConfirmedRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));
}

class $$ConfirmedRequestsTableAnnotationComposer extends Composer<_$LocalDatabase, $ConfirmedRequestsTable> {
  $$ConfirmedRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$ConfirmedRequestsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ConfirmedRequestsTable,
          ConfirmedRequest,
          $$ConfirmedRequestsTableFilterComposer,
          $$ConfirmedRequestsTableOrderingComposer,
          $$ConfirmedRequestsTableAnnotationComposer,
          $$ConfirmedRequestsTableCreateCompanionBuilder,
          $$ConfirmedRequestsTableUpdateCompanionBuilder,
          (ConfirmedRequest, BaseReferences<_$LocalDatabase, $ConfirmedRequestsTable, ConfirmedRequest>),
          ConfirmedRequest,
          PrefetchHooks Function()
        > {
  $$ConfirmedRequestsTableTableManager(_$LocalDatabase db, $ConfirmedRequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ConfirmedRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ConfirmedRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ConfirmedRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ownerId = const Value.absent(),
            Value<String> requestId = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ConfirmedRequestsCompanion(ownerId: ownerId, requestId: requestId, body: body, rowid: rowid),
          createCompanionCallback: ({
            required String ownerId,
            required String requestId,
            required String body,
            Value<int> rowid = const Value.absent(),
          }) => ConfirmedRequestsCompanion.insert(ownerId: ownerId, requestId: requestId, body: body, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConfirmedRequestsTable, ConfirmedRequest>(table),
                  BaseReferences<_$LocalDatabase, $ConfirmedRequestsTable, ConfirmedRequest>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfirmedRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ConfirmedRequestsTable,
      ConfirmedRequest,
      $$ConfirmedRequestsTableFilterComposer,
      $$ConfirmedRequestsTableOrderingComposer,
      $$ConfirmedRequestsTableAnnotationComposer,
      $$ConfirmedRequestsTableCreateCompanionBuilder,
      $$ConfirmedRequestsTableUpdateCompanionBuilder,
      (ConfirmedRequest, BaseReferences<_$LocalDatabase, $ConfirmedRequestsTable, ConfirmedRequest>),
      ConfirmedRequest,
      PrefetchHooks Function()
    >;
typedef $$ProjectionsTableCreateCompanionBuilder = ProjectionsCompanion Function({
  required String ownerId,
  required String requestId,
  required String body,
  Value<int> rowid,
});
typedef $$ProjectionsTableUpdateCompanionBuilder = ProjectionsCompanion Function({
  Value<String> ownerId,
  Value<String> requestId,
  Value<String> body,
  Value<int> rowid,
});

class $$ProjectionsTableFilterComposer extends Composer<_$LocalDatabase, $ProjectionsTable> {
  $$ProjectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));
}

class $$ProjectionsTableOrderingComposer extends Composer<_$LocalDatabase, $ProjectionsTable> {
  $$ProjectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));
}

class $$ProjectionsTableAnnotationComposer extends Composer<_$LocalDatabase, $ProjectionsTable> {
  $$ProjectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$ProjectionsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ProjectionsTable,
          Projection,
          $$ProjectionsTableFilterComposer,
          $$ProjectionsTableOrderingComposer,
          $$ProjectionsTableAnnotationComposer,
          $$ProjectionsTableCreateCompanionBuilder,
          $$ProjectionsTableUpdateCompanionBuilder,
          (Projection, BaseReferences<_$LocalDatabase, $ProjectionsTable, Projection>),
          Projection,
          PrefetchHooks Function()
        > {
  $$ProjectionsTableTableManager(_$LocalDatabase db, $ProjectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ProjectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ProjectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ProjectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ownerId = const Value.absent(),
            Value<String> requestId = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ProjectionsCompanion(ownerId: ownerId, requestId: requestId, body: body, rowid: rowid),
          createCompanionCallback: ({
            required String ownerId,
            required String requestId,
            required String body,
            Value<int> rowid = const Value.absent(),
          }) => ProjectionsCompanion.insert(ownerId: ownerId, requestId: requestId, body: body, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectionsTable, Projection>(table),
                  BaseReferences<_$LocalDatabase, $ProjectionsTable, Projection>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ProjectionsTable,
      Projection,
      $$ProjectionsTableFilterComposer,
      $$ProjectionsTableOrderingComposer,
      $$ProjectionsTableAnnotationComposer,
      $$ProjectionsTableCreateCompanionBuilder,
      $$ProjectionsTableUpdateCompanionBuilder,
      (Projection, BaseReferences<_$LocalDatabase, $ProjectionsTable, Projection>),
      Projection,
      PrefetchHooks Function()
    >;
typedef $$QueuedChangesTableCreateCompanionBuilder = QueuedChangesCompanion Function({
  Value<int> seq,
  required String changeKey,
  required String ownerId,
  required String requestId,
  required String kind,
  required int expectedVersion,
  Value<String> reason,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> previousKey,
  required int recordedAt,
  Value<int> attempts,
  required int nextAttemptAt,
});
typedef $$QueuedChangesTableUpdateCompanionBuilder = QueuedChangesCompanion Function({
  Value<int> seq,
  Value<String> changeKey,
  Value<String> ownerId,
  Value<String> requestId,
  Value<String> kind,
  Value<int> expectedVersion,
  Value<String> reason,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> previousKey,
  Value<int> recordedAt,
  Value<int> attempts,
  Value<int> nextAttemptAt,
});

class $$QueuedChangesTableFilterComposer extends Composer<_$LocalDatabase, $QueuedChangesTable> {
  $$QueuedChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get changeKey =>
      $composableBuilder(column: $table.changeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));
}

class $$QueuedChangesTableOrderingComposer extends Composer<_$LocalDatabase, $QueuedChangesTable> {
  $$QueuedChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get changeKey =>
      $composableBuilder(column: $table.changeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));
}

class $$QueuedChangesTableAnnotationComposer extends Composer<_$LocalDatabase, $QueuedChangesTable> {
  $$QueuedChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get changeKey => $composableBuilder(column: $table.changeKey, builder: (column) => column);

  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<double> get latitude => $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude => $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => column);

  GeneratedColumn<int> get recordedAt => $composableBuilder(column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);
}

class $$QueuedChangesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $QueuedChangesTable,
          QueuedChange,
          $$QueuedChangesTableFilterComposer,
          $$QueuedChangesTableOrderingComposer,
          $$QueuedChangesTableAnnotationComposer,
          $$QueuedChangesTableCreateCompanionBuilder,
          $$QueuedChangesTableUpdateCompanionBuilder,
          (QueuedChange, BaseReferences<_$LocalDatabase, $QueuedChangesTable, QueuedChange>),
          QueuedChange,
          PrefetchHooks Function()
        > {
  $$QueuedChangesTableTableManager(_$LocalDatabase db, $QueuedChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$QueuedChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$QueuedChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$QueuedChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> changeKey = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> expectedVersion = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> previousKey = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> nextAttemptAt = const Value.absent(),
              }) => QueuedChangesCompanion(
                seq: seq,
                changeKey: changeKey,
                ownerId: ownerId,
                requestId: requestId,
                kind: kind,
                expectedVersion: expectedVersion,
                reason: reason,
                latitude: latitude,
                longitude: longitude,
                previousKey: previousKey,
                recordedAt: recordedAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String changeKey,
                required String ownerId,
                required String requestId,
                required String kind,
                required int expectedVersion,
                Value<String> reason = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> previousKey = const Value.absent(),
                required int recordedAt,
                Value<int> attempts = const Value.absent(),
                required int nextAttemptAt,
              }) => QueuedChangesCompanion.insert(
                seq: seq,
                changeKey: changeKey,
                ownerId: ownerId,
                requestId: requestId,
                kind: kind,
                expectedVersion: expectedVersion,
                reason: reason,
                latitude: latitude,
                longitude: longitude,
                previousKey: previousKey,
                recordedAt: recordedAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QueuedChangesTable, QueuedChange>(table),
                  BaseReferences<_$LocalDatabase, $QueuedChangesTable, QueuedChange>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $QueuedChangesTable,
      QueuedChange,
      $$QueuedChangesTableFilterComposer,
      $$QueuedChangesTableOrderingComposer,
      $$QueuedChangesTableAnnotationComposer,
      $$QueuedChangesTableCreateCompanionBuilder,
      $$QueuedChangesTableUpdateCompanionBuilder,
      (QueuedChange, BaseReferences<_$LocalDatabase, $QueuedChangesTable, QueuedChange>),
      QueuedChange,
      PrefetchHooks Function()
    >;
typedef $$RejectedChangesTableCreateCompanionBuilder = RejectedChangesCompanion Function({
  required String changeKey,
  required String ownerId,
  required String requestId,
  required String kind,
  required int expectedVersion,
  Value<String> reason,
  Value<String?> previousKey,
  required String error,
  required int rejectedAt,
  Value<int> rowid,
});
typedef $$RejectedChangesTableUpdateCompanionBuilder = RejectedChangesCompanion Function({
  Value<String> changeKey,
  Value<String> ownerId,
  Value<String> requestId,
  Value<String> kind,
  Value<int> expectedVersion,
  Value<String> reason,
  Value<String?> previousKey,
  Value<String> error,
  Value<int> rejectedAt,
  Value<int> rowid,
});

class $$RejectedChangesTableFilterComposer extends Composer<_$LocalDatabase, $RejectedChangesTable> {
  $$RejectedChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get changeKey =>
      $composableBuilder(column: $table.changeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rejectedAt =>
      $composableBuilder(column: $table.rejectedAt, builder: (column) => ColumnFilters(column));
}

class $$RejectedChangesTableOrderingComposer extends Composer<_$LocalDatabase, $RejectedChangesTable> {
  $$RejectedChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get changeKey =>
      $composableBuilder(column: $table.changeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requestId =>
      $composableBuilder(column: $table.requestId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rejectedAt =>
      $composableBuilder(column: $table.rejectedAt, builder: (column) => ColumnOrderings(column));
}

class $$RejectedChangesTableAnnotationComposer extends Composer<_$LocalDatabase, $RejectedChangesTable> {
  $$RejectedChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get changeKey => $composableBuilder(column: $table.changeKey, builder: (column) => column);

  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get requestId => $composableBuilder(column: $table.requestId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get expectedVersion =>
      $composableBuilder(column: $table.expectedVersion, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get previousKey =>
      $composableBuilder(column: $table.previousKey, builder: (column) => column);

  GeneratedColumn<String> get error => $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get rejectedAt => $composableBuilder(column: $table.rejectedAt, builder: (column) => column);
}

class $$RejectedChangesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RejectedChangesTable,
          RejectedChange,
          $$RejectedChangesTableFilterComposer,
          $$RejectedChangesTableOrderingComposer,
          $$RejectedChangesTableAnnotationComposer,
          $$RejectedChangesTableCreateCompanionBuilder,
          $$RejectedChangesTableUpdateCompanionBuilder,
          (RejectedChange, BaseReferences<_$LocalDatabase, $RejectedChangesTable, RejectedChange>),
          RejectedChange,
          PrefetchHooks Function()
        > {
  $$RejectedChangesTableTableManager(_$LocalDatabase db, $RejectedChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RejectedChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RejectedChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RejectedChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> changeKey = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> requestId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> expectedVersion = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> previousKey = const Value.absent(),
                Value<String> error = const Value.absent(),
                Value<int> rejectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RejectedChangesCompanion(
                changeKey: changeKey,
                ownerId: ownerId,
                requestId: requestId,
                kind: kind,
                expectedVersion: expectedVersion,
                reason: reason,
                previousKey: previousKey,
                error: error,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String changeKey,
                required String ownerId,
                required String requestId,
                required String kind,
                required int expectedVersion,
                Value<String> reason = const Value.absent(),
                Value<String?> previousKey = const Value.absent(),
                required String error,
                required int rejectedAt,
                Value<int> rowid = const Value.absent(),
              }) => RejectedChangesCompanion.insert(
                changeKey: changeKey,
                ownerId: ownerId,
                requestId: requestId,
                kind: kind,
                expectedVersion: expectedVersion,
                reason: reason,
                previousKey: previousKey,
                error: error,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RejectedChangesTable, RejectedChange>(table),
                  BaseReferences<_$LocalDatabase, $RejectedChangesTable, RejectedChange>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RejectedChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RejectedChangesTable,
      RejectedChange,
      $$RejectedChangesTableFilterComposer,
      $$RejectedChangesTableOrderingComposer,
      $$RejectedChangesTableAnnotationComposer,
      $$RejectedChangesTableCreateCompanionBuilder,
      $$RejectedChangesTableUpdateCompanionBuilder,
      (RejectedChange, BaseReferences<_$LocalDatabase, $RejectedChangesTable, RejectedChange>),
      RejectedChange,
      PrefetchHooks Function()
    >;
typedef $$OwnerStatesTableCreateCompanionBuilder = OwnerStatesCompanion Function({
  required String ownerId,
  Value<int?> refreshedAt,
  Value<bool> stale,
  Value<int> rowid,
});
typedef $$OwnerStatesTableUpdateCompanionBuilder = OwnerStatesCompanion Function({
  Value<String> ownerId,
  Value<int?> refreshedAt,
  Value<bool> stale,
  Value<int> rowid,
});

class $$OwnerStatesTableFilterComposer extends Composer<_$LocalDatabase, $OwnerStatesTable> {
  $$OwnerStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get stale => $composableBuilder(column: $table.stale, builder: (column) => ColumnFilters(column));
}

class $$OwnerStatesTableOrderingComposer extends Composer<_$LocalDatabase, $OwnerStatesTable> {
  $$OwnerStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => ColumnOrderings(column));
}

class $$OwnerStatesTableAnnotationComposer extends Composer<_$LocalDatabase, $OwnerStatesTable> {
  $$OwnerStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerId => $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<int> get refreshedAt => $composableBuilder(column: $table.refreshedAt, builder: (column) => column);

  GeneratedColumn<bool> get stale => $composableBuilder(column: $table.stale, builder: (column) => column);
}

class $$OwnerStatesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OwnerStatesTable,
          OwnerState,
          $$OwnerStatesTableFilterComposer,
          $$OwnerStatesTableOrderingComposer,
          $$OwnerStatesTableAnnotationComposer,
          $$OwnerStatesTableCreateCompanionBuilder,
          $$OwnerStatesTableUpdateCompanionBuilder,
          (OwnerState, BaseReferences<_$LocalDatabase, $OwnerStatesTable, OwnerState>),
          OwnerState,
          PrefetchHooks Function()
        > {
  $$OwnerStatesTableTableManager(_$LocalDatabase db, $OwnerStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OwnerStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OwnerStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OwnerStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ownerId = const Value.absent(),
            Value<int?> refreshedAt = const Value.absent(),
            Value<bool> stale = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => OwnerStatesCompanion(ownerId: ownerId, refreshedAt: refreshedAt, stale: stale, rowid: rowid),
          createCompanionCallback: ({
            required String ownerId,
            Value<int?> refreshedAt = const Value.absent(),
            Value<bool> stale = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => OwnerStatesCompanion.insert(ownerId: ownerId, refreshedAt: refreshedAt, stale: stale, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnerStatesTable, OwnerState>(table),
                  BaseReferences<_$LocalDatabase, $OwnerStatesTable, OwnerState>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OwnerStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OwnerStatesTable,
      OwnerState,
      $$OwnerStatesTableFilterComposer,
      $$OwnerStatesTableOrderingComposer,
      $$OwnerStatesTableAnnotationComposer,
      $$OwnerStatesTableCreateCompanionBuilder,
      $$OwnerStatesTableUpdateCompanionBuilder,
      (OwnerState, BaseReferences<_$LocalDatabase, $OwnerStatesTable, OwnerState>),
      OwnerState,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts => $$AccountsTableTableManager(_db, _db.accounts);
  $$ConfirmedRequestsTableTableManager get confirmedRequests =>
      $$ConfirmedRequestsTableTableManager(_db, _db.confirmedRequests);
  $$ProjectionsTableTableManager get projections => $$ProjectionsTableTableManager(_db, _db.projections);
  $$QueuedChangesTableTableManager get queuedChanges => $$QueuedChangesTableTableManager(_db, _db.queuedChanges);
  $$RejectedChangesTableTableManager get rejectedChanges =>
      $$RejectedChangesTableTableManager(_db, _db.rejectedChanges);
  $$OwnerStatesTableTableManager get ownerStates => $$OwnerStatesTableTableManager(_db, _db.ownerStates);
}

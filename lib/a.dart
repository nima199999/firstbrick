/*
class $AddressTable extends Address with TableInfo<$AddressTable, AddressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AddressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
      'uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _personUuidMeta =
  const VerificationMeta('personUuid');
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
      'person_uuid', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL');
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
      'tag', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressMeta =
  const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
  const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
  const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _syncStatusMeta =
  const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(SyncStatus.pending));
  @override
  List<GeneratedColumn> get $columns =>
      [uuid, personUuid, tag, address, createdAt, updatedAt, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'address';
  @override
  VerificationContext validateIntegrity(Insertable<AddressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
          _uuidMeta, uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta));
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
          _personUuidMeta,
          personUuid.isAcceptableOrUnknown(
              data['person_uuid']!, _personUuidMeta));
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
          _tagMeta, tag.isAcceptableOrUnknown(data['tag']!, _tagMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  AddressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AddressData(
      uuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}uuid'])!,
      personUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}person_uuid'])!,
      tag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
    );
  }

  @override
  $AddressTable createAlias(String alias) {
    return $AddressTable(attachedDatabase, alias);
  }
}

class AddressData extends DataClass implements Insertable<AddressData> {
  final String uuid;
  final String personUuid;
  final String? tag;
  final String? address;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const AddressData(
      {required this.uuid,
        required this.personUuid,
        this.tag,
        this.address,
        this.createdAt,
        this.updatedAt,
        required this.syncStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['person_uuid'] = Variable<String>(personUuid);
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  AddressCompanion toCompanion(bool nullToAbsent) {
    return AddressCompanion(
      uuid: Value(uuid),
      personUuid: Value(personUuid),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory AddressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AddressData(
      uuid: serializer.fromJson<String>(json['uuid']),
      personUuid: serializer.fromJson<String>(json['personUuid']),
      tag: serializer.fromJson<String?>(json['tag']),
      address: serializer.fromJson<String?>(json['address']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'personUuid': serializer.toJson<String>(personUuid),
      'tag': serializer.toJson<String?>(tag),
      'address': serializer.toJson<String?>(address),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  AddressData copyWith(
      {String? uuid,
        String? personUuid,
        Value<String?> tag = const Value.absent(),
        Value<String?> address = const Value.absent(),
        Value<DateTime?> createdAt = const Value.absent(),
        Value<DateTime?> updatedAt = const Value.absent(),
        String? syncStatus}) =>
      AddressData(
        uuid: uuid ?? this.uuid,
        personUuid: personUuid ?? this.personUuid,
        tag: tag.present ? tag.value : this.tag,
        address: address.present ? address.value : this.address,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      );
  AddressData copyWithCompanion(AddressCompanion data) {
    return AddressData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      personUuid:
      data.personUuid.present ? data.personUuid.value : this.personUuid,
      tag: data.tag.present ? data.tag.value : this.tag,
      address: data.address.present ? data.address.value : this.address,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus:
      data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AddressData(')
      ..write('uuid: $uuid, ')
      ..write('personUuid: $personUuid, ')
      ..write('tag: $tag, ')
      ..write('address: $address, ')
      ..write('createdAt: $createdAt, ')
      ..write('updatedAt: $updatedAt, ')
      ..write('syncStatus: $syncStatus')
      ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      uuid, personUuid, tag, address, createdAt, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is AddressData &&
              other.uuid == this.uuid &&
              other.personUuid == this.personUuid &&
              other.tag == this.tag &&
              other.address == this.address &&
              other.createdAt == this.createdAt &&
              other.updatedAt == this.updatedAt &&
              other.syncStatus == this.syncStatus);
}

class AddressCompanion extends UpdateCompanion<AddressData> {
  final Value<String> uuid;
  final Value<String> personUuid;
  final Value<String?> tag;
  final Value<String?> address;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const AddressCompanion({
    this.uuid = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.tag = const Value.absent(),
    this.address = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AddressCompanion.insert({
    required String uuid,
    required String personUuid,
    this.tag = const Value.absent(),
    this.address = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : uuid = Value(uuid),
        personUuid = Value(personUuid);
  static Insertable<AddressData> custom({
    Expression<String>? uuid,
    Expression<String>? personUuid,
    Expression<String>? tag,
    Expression<String>? address,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (personUuid != null) 'person_uuid': personUuid,
      if (tag != null) 'tag': tag,
      if (address != null) 'address': address,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AddressCompanion copyWith(
      {Value<String>? uuid,
        Value<String>? personUuid,
        Value<String?>? tag,
        Value<String?>? address,
        Value<DateTime?>? createdAt,
        Value<DateTime?>? updatedAt,
        Value<String>? syncStatus,
        Value<int>? rowid}) {
    return AddressCompanion(
      uuid: uuid ?? this.uuid,
      personUuid: personUuid ?? this.personUuid,
      tag: tag ?? this.tag,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AddressCompanion(')
      ..write('uuid: $uuid, ')
      ..write('personUuid: $personUuid, ')
      ..write('tag: $tag, ')
      ..write('address: $address, ')
      ..write('createdAt: $createdAt, ')
      ..write('updatedAt: $updatedAt, ')
      ..write('syncStatus: $syncStatus, ')
      ..write('rowid: $rowid')
      ..write(')'))
        .toString();
  }
}



  WareHouseStock get wareHouseStock=>attachedDatabase.wareHouseStock;

 */
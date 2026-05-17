// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_database.dart';

// ignore_for_file: type=lint
class $WalletLedgerTable extends WalletLedger
    with TableInfo<$WalletLedgerTable, WalletLedgerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletLedgerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _refNoMeta = const VerificationMeta('refNo');
  @override
  late final GeneratedColumn<String> refNo = GeneratedColumn<String>(
    'ref_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mobileNoMeta = const VerificationMeta(
    'mobileNo',
  );
  @override
  late final GeneratedColumn<String> mobileNo = GeneratedColumn<String>(
    'mobile_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderRecipientMeta = const VerificationMeta(
    'senderRecipient',
  );
  @override
  late final GeneratedColumn<String> senderRecipient = GeneratedColumn<String>(
    'sender_recipient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mopMeta = const VerificationMeta('mop');
  @override
  late final GeneratedColumn<String> mop = GeneratedColumn<String>(
    'mop',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    refNo,
    mobileNo,
    senderRecipient,
    type,
    amount,
    fee,
    mop,
    status,
    notes,
    updatedAt,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletLedgerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('ref_no')) {
      context.handle(
        _refNoMeta,
        refNo.isAcceptableOrUnknown(data['ref_no']!, _refNoMeta),
      );
    }
    if (data.containsKey('mobile_no')) {
      context.handle(
        _mobileNoMeta,
        mobileNo.isAcceptableOrUnknown(data['mobile_no']!, _mobileNoMeta),
      );
    }
    if (data.containsKey('sender_recipient')) {
      context.handle(
        _senderRecipientMeta,
        senderRecipient.isAcceptableOrUnknown(
          data['sender_recipient']!,
          _senderRecipientMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_senderRecipientMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    } else if (isInserting) {
      context.missing(_feeMeta);
    }
    if (data.containsKey('mop')) {
      context.handle(
        _mopMeta,
        mop.isAcceptableOrUnknown(data['mop']!, _mopMeta),
      );
    } else if (isInserting) {
      context.missing(_mopMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletLedgerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletLedgerData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      date:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}date'],
          )!,
      refNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_no'],
      ),
      mobileNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile_no'],
      ),
      senderRecipient:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sender_recipient'],
          )!,
      type:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}type'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}amount'],
          )!,
      fee:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}fee'],
          )!,
      mop:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}mop'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      isArchived:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_archived'],
          )!,
    );
  }

  @override
  $WalletLedgerTable createAlias(String alias) {
    return $WalletLedgerTable(attachedDatabase, alias);
  }
}

class WalletLedgerData extends DataClass
    implements Insertable<WalletLedgerData> {
  final int id;
  final DateTime date;
  final String? refNo;
  final String? mobileNo;
  final String senderRecipient;
  final String type;
  final double amount;
  final double fee;
  final String mop;
  final String status;
  final String? notes;
  final DateTime? updatedAt;
  final bool isArchived;
  const WalletLedgerData({
    required this.id,
    required this.date,
    this.refNo,
    this.mobileNo,
    required this.senderRecipient,
    required this.type,
    required this.amount,
    required this.fee,
    required this.mop,
    required this.status,
    this.notes,
    this.updatedAt,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || refNo != null) {
      map['ref_no'] = Variable<String>(refNo);
    }
    if (!nullToAbsent || mobileNo != null) {
      map['mobile_no'] = Variable<String>(mobileNo);
    }
    map['sender_recipient'] = Variable<String>(senderRecipient);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['fee'] = Variable<double>(fee);
    map['mop'] = Variable<String>(mop);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  WalletLedgerCompanion toCompanion(bool nullToAbsent) {
    return WalletLedgerCompanion(
      id: Value(id),
      date: Value(date),
      refNo:
          refNo == null && nullToAbsent ? const Value.absent() : Value(refNo),
      mobileNo:
          mobileNo == null && nullToAbsent
              ? const Value.absent()
              : Value(mobileNo),
      senderRecipient: Value(senderRecipient),
      type: Value(type),
      amount: Value(amount),
      fee: Value(fee),
      mop: Value(mop),
      status: Value(status),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
      isArchived: Value(isArchived),
    );
  }

  factory WalletLedgerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletLedgerData(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      refNo: serializer.fromJson<String?>(json['refNo']),
      mobileNo: serializer.fromJson<String?>(json['mobileNo']),
      senderRecipient: serializer.fromJson<String>(json['senderRecipient']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      fee: serializer.fromJson<double>(json['fee']),
      mop: serializer.fromJson<String>(json['mop']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'refNo': serializer.toJson<String?>(refNo),
      'mobileNo': serializer.toJson<String?>(mobileNo),
      'senderRecipient': serializer.toJson<String>(senderRecipient),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'fee': serializer.toJson<double>(fee),
      'mop': serializer.toJson<String>(mop),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  WalletLedgerData copyWith({
    int? id,
    DateTime? date,
    Value<String?> refNo = const Value.absent(),
    Value<String?> mobileNo = const Value.absent(),
    String? senderRecipient,
    String? type,
    double? amount,
    double? fee,
    String? mop,
    String? status,
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    bool? isArchived,
  }) => WalletLedgerData(
    id: id ?? this.id,
    date: date ?? this.date,
    refNo: refNo.present ? refNo.value : this.refNo,
    mobileNo: mobileNo.present ? mobileNo.value : this.mobileNo,
    senderRecipient: senderRecipient ?? this.senderRecipient,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    fee: fee ?? this.fee,
    mop: mop ?? this.mop,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    isArchived: isArchived ?? this.isArchived,
  );
  WalletLedgerData copyWithCompanion(WalletLedgerCompanion data) {
    return WalletLedgerData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      refNo: data.refNo.present ? data.refNo.value : this.refNo,
      mobileNo: data.mobileNo.present ? data.mobileNo.value : this.mobileNo,
      senderRecipient:
          data.senderRecipient.present
              ? data.senderRecipient.value
              : this.senderRecipient,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      fee: data.fee.present ? data.fee.value : this.fee,
      mop: data.mop.present ? data.mop.value : this.mop,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletLedgerData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('refNo: $refNo, ')
          ..write('mobileNo: $mobileNo, ')
          ..write('senderRecipient: $senderRecipient, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('fee: $fee, ')
          ..write('mop: $mop, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    refNo,
    mobileNo,
    senderRecipient,
    type,
    amount,
    fee,
    mop,
    status,
    notes,
    updatedAt,
    isArchived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletLedgerData &&
          other.id == this.id &&
          other.date == this.date &&
          other.refNo == this.refNo &&
          other.mobileNo == this.mobileNo &&
          other.senderRecipient == this.senderRecipient &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.fee == this.fee &&
          other.mop == this.mop &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.isArchived == this.isArchived);
}

class WalletLedgerCompanion extends UpdateCompanion<WalletLedgerData> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String?> refNo;
  final Value<String?> mobileNo;
  final Value<String> senderRecipient;
  final Value<String> type;
  final Value<double> amount;
  final Value<double> fee;
  final Value<String> mop;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime?> updatedAt;
  final Value<bool> isArchived;
  const WalletLedgerCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.refNo = const Value.absent(),
    this.mobileNo = const Value.absent(),
    this.senderRecipient = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.fee = const Value.absent(),
    this.mop = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isArchived = const Value.absent(),
  });
  WalletLedgerCompanion.insert({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.refNo = const Value.absent(),
    this.mobileNo = const Value.absent(),
    required String senderRecipient,
    required String type,
    required double amount,
    required double fee,
    required String mop,
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isArchived = const Value.absent(),
  }) : senderRecipient = Value(senderRecipient),
       type = Value(type),
       amount = Value(amount),
       fee = Value(fee),
       mop = Value(mop);
  static Insertable<WalletLedgerData> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? refNo,
    Expression<String>? mobileNo,
    Expression<String>? senderRecipient,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<double>? fee,
    Expression<String>? mop,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isArchived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (refNo != null) 'ref_no': refNo,
      if (mobileNo != null) 'mobile_no': mobileNo,
      if (senderRecipient != null) 'sender_recipient': senderRecipient,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (fee != null) 'fee': fee,
      if (mop != null) 'mop': mop,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isArchived != null) 'is_archived': isArchived,
    });
  }

  WalletLedgerCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String?>? refNo,
    Value<String?>? mobileNo,
    Value<String>? senderRecipient,
    Value<String>? type,
    Value<double>? amount,
    Value<double>? fee,
    Value<String>? mop,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime?>? updatedAt,
    Value<bool>? isArchived,
  }) {
    return WalletLedgerCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      refNo: refNo ?? this.refNo,
      mobileNo: mobileNo ?? this.mobileNo,
      senderRecipient: senderRecipient ?? this.senderRecipient,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      fee: fee ?? this.fee,
      mop: mop ?? this.mop,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (refNo.present) {
      map['ref_no'] = Variable<String>(refNo.value);
    }
    if (mobileNo.present) {
      map['mobile_no'] = Variable<String>(mobileNo.value);
    }
    if (senderRecipient.present) {
      map['sender_recipient'] = Variable<String>(senderRecipient.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (mop.present) {
      map['mop'] = Variable<String>(mop.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletLedgerCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('refNo: $refNo, ')
          ..write('mobileNo: $mobileNo, ')
          ..write('senderRecipient: $senderRecipient, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('fee: $fee, ')
          ..write('mop: $mop, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }
}

class $FeeMatrixTable extends FeeMatrix
    with TableInfo<$FeeMatrixTable, FeeMatrixData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeeMatrixTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _minAmountMeta = const VerificationMeta(
    'minAmount',
  );
  @override
  late final GeneratedColumn<double> minAmount = GeneratedColumn<double>(
    'min_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxAmountMeta = const VerificationMeta(
    'maxAmount',
  );
  @override
  late final GeneratedColumn<double> maxAmount = GeneratedColumn<double>(
    'max_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionTypeMeta = const VerificationMeta(
    'transactionType',
  );
  @override
  late final GeneratedColumn<String> transactionType = GeneratedColumn<String>(
    'transaction_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Cash In-Out'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    minAmount,
    maxAmount,
    fee,
    transactionType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fee_matrix';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeeMatrixData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('min_amount')) {
      context.handle(
        _minAmountMeta,
        minAmount.isAcceptableOrUnknown(data['min_amount']!, _minAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_minAmountMeta);
    }
    if (data.containsKey('max_amount')) {
      context.handle(
        _maxAmountMeta,
        maxAmount.isAcceptableOrUnknown(data['max_amount']!, _maxAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_maxAmountMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    } else if (isInserting) {
      context.missing(_feeMeta);
    }
    if (data.containsKey('transaction_type')) {
      context.handle(
        _transactionTypeMeta,
        transactionType.isAcceptableOrUnknown(
          data['transaction_type']!,
          _transactionTypeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeeMatrixData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeeMatrixData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      minAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}min_amount'],
          )!,
      maxAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}max_amount'],
          )!,
      fee:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}fee'],
          )!,
      transactionType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}transaction_type'],
          )!,
    );
  }

  @override
  $FeeMatrixTable createAlias(String alias) {
    return $FeeMatrixTable(attachedDatabase, alias);
  }
}

class FeeMatrixData extends DataClass implements Insertable<FeeMatrixData> {
  final int id;
  final double minAmount;
  final double maxAmount;
  final double fee;
  final String transactionType;
  const FeeMatrixData({
    required this.id,
    required this.minAmount,
    required this.maxAmount,
    required this.fee,
    required this.transactionType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['min_amount'] = Variable<double>(minAmount);
    map['max_amount'] = Variable<double>(maxAmount);
    map['fee'] = Variable<double>(fee);
    map['transaction_type'] = Variable<String>(transactionType);
    return map;
  }

  FeeMatrixCompanion toCompanion(bool nullToAbsent) {
    return FeeMatrixCompanion(
      id: Value(id),
      minAmount: Value(minAmount),
      maxAmount: Value(maxAmount),
      fee: Value(fee),
      transactionType: Value(transactionType),
    );
  }

  factory FeeMatrixData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeeMatrixData(
      id: serializer.fromJson<int>(json['id']),
      minAmount: serializer.fromJson<double>(json['minAmount']),
      maxAmount: serializer.fromJson<double>(json['maxAmount']),
      fee: serializer.fromJson<double>(json['fee']),
      transactionType: serializer.fromJson<String>(json['transactionType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'minAmount': serializer.toJson<double>(minAmount),
      'maxAmount': serializer.toJson<double>(maxAmount),
      'fee': serializer.toJson<double>(fee),
      'transactionType': serializer.toJson<String>(transactionType),
    };
  }

  FeeMatrixData copyWith({
    int? id,
    double? minAmount,
    double? maxAmount,
    double? fee,
    String? transactionType,
  }) => FeeMatrixData(
    id: id ?? this.id,
    minAmount: minAmount ?? this.minAmount,
    maxAmount: maxAmount ?? this.maxAmount,
    fee: fee ?? this.fee,
    transactionType: transactionType ?? this.transactionType,
  );
  FeeMatrixData copyWithCompanion(FeeMatrixCompanion data) {
    return FeeMatrixData(
      id: data.id.present ? data.id.value : this.id,
      minAmount: data.minAmount.present ? data.minAmount.value : this.minAmount,
      maxAmount: data.maxAmount.present ? data.maxAmount.value : this.maxAmount,
      fee: data.fee.present ? data.fee.value : this.fee,
      transactionType:
          data.transactionType.present
              ? data.transactionType.value
              : this.transactionType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeeMatrixData(')
          ..write('id: $id, ')
          ..write('minAmount: $minAmount, ')
          ..write('maxAmount: $maxAmount, ')
          ..write('fee: $fee, ')
          ..write('transactionType: $transactionType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, minAmount, maxAmount, fee, transactionType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeeMatrixData &&
          other.id == this.id &&
          other.minAmount == this.minAmount &&
          other.maxAmount == this.maxAmount &&
          other.fee == this.fee &&
          other.transactionType == this.transactionType);
}

class FeeMatrixCompanion extends UpdateCompanion<FeeMatrixData> {
  final Value<int> id;
  final Value<double> minAmount;
  final Value<double> maxAmount;
  final Value<double> fee;
  final Value<String> transactionType;
  const FeeMatrixCompanion({
    this.id = const Value.absent(),
    this.minAmount = const Value.absent(),
    this.maxAmount = const Value.absent(),
    this.fee = const Value.absent(),
    this.transactionType = const Value.absent(),
  });
  FeeMatrixCompanion.insert({
    this.id = const Value.absent(),
    required double minAmount,
    required double maxAmount,
    required double fee,
    this.transactionType = const Value.absent(),
  }) : minAmount = Value(minAmount),
       maxAmount = Value(maxAmount),
       fee = Value(fee);
  static Insertable<FeeMatrixData> custom({
    Expression<int>? id,
    Expression<double>? minAmount,
    Expression<double>? maxAmount,
    Expression<double>? fee,
    Expression<String>? transactionType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (minAmount != null) 'min_amount': minAmount,
      if (maxAmount != null) 'max_amount': maxAmount,
      if (fee != null) 'fee': fee,
      if (transactionType != null) 'transaction_type': transactionType,
    });
  }

  FeeMatrixCompanion copyWith({
    Value<int>? id,
    Value<double>? minAmount,
    Value<double>? maxAmount,
    Value<double>? fee,
    Value<String>? transactionType,
  }) {
    return FeeMatrixCompanion(
      id: id ?? this.id,
      minAmount: minAmount ?? this.minAmount,
      maxAmount: maxAmount ?? this.maxAmount,
      fee: fee ?? this.fee,
      transactionType: transactionType ?? this.transactionType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (minAmount.present) {
      map['min_amount'] = Variable<double>(minAmount.value);
    }
    if (maxAmount.present) {
      map['max_amount'] = Variable<double>(maxAmount.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(transactionType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeeMatrixCompanion(')
          ..write('id: $id, ')
          ..write('minAmount: $minAmount, ')
          ..write('maxAmount: $maxAmount, ')
          ..write('fee: $fee, ')
          ..write('transactionType: $transactionType')
          ..write(')'))
        .toString();
  }
}

class $WalletSettingsTable extends WalletSettings
    with TableInfo<$WalletSettingsTable, WalletSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  WalletSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletSetting(
      key:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}key'],
          )!,
      value:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}value'],
          )!,
    );
  }

  @override
  $WalletSettingsTable createAlias(String alias) {
    return $WalletSettingsTable(attachedDatabase, alias);
  }
}

class WalletSetting extends DataClass implements Insertable<WalletSetting> {
  final String key;
  final String value;
  const WalletSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  WalletSettingsCompanion toCompanion(bool nullToAbsent) {
    return WalletSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory WalletSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  WalletSetting copyWith({String? key, String? value}) =>
      WalletSetting(key: key ?? this.key, value: value ?? this.value);
  WalletSetting copyWithCompanion(WalletSettingsCompanion data) {
    return WalletSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class WalletSettingsCompanion extends UpdateCompanion<WalletSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const WalletSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<WalletSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return WalletSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WalletAccountsTable extends WalletAccounts
    with TableInfo<$WalletAccountsTable, WalletAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletAccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultCashMeta = const VerificationMeta(
    'isDefaultCash',
  );
  @override
  late final GeneratedColumn<bool> isDefaultCash = GeneratedColumn<bool>(
    'is_default_cash',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default_cash" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    balance,
    icon,
    isDefaultCash,
    isArchived,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('is_default_cash')) {
      context.handle(
        _isDefaultCashMeta,
        isDefaultCash.isAcceptableOrUnknown(
          data['is_default_cash']!,
          _isDefaultCashMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletAccount(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      balance:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}balance'],
          )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      isDefaultCash:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_default_cash'],
          )!,
      isArchived:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_archived'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $WalletAccountsTable createAlias(String alias) {
    return $WalletAccountsTable(attachedDatabase, alias);
  }
}

class WalletAccount extends DataClass implements Insertable<WalletAccount> {
  final int id;
  final String name;
  final double balance;
  final String? icon;
  final bool isDefaultCash;
  final bool isArchived;
  final DateTime updatedAt;
  const WalletAccount({
    required this.id,
    required this.name,
    required this.balance,
    this.icon,
    required this.isDefaultCash,
    required this.isArchived,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['balance'] = Variable<double>(balance);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['is_default_cash'] = Variable<bool>(isDefaultCash);
    map['is_archived'] = Variable<bool>(isArchived);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WalletAccountsCompanion toCompanion(bool nullToAbsent) {
    return WalletAccountsCompanion(
      id: Value(id),
      name: Value(name),
      balance: Value(balance),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      isDefaultCash: Value(isDefaultCash),
      isArchived: Value(isArchived),
      updatedAt: Value(updatedAt),
    );
  }

  factory WalletAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletAccount(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      balance: serializer.fromJson<double>(json['balance']),
      icon: serializer.fromJson<String?>(json['icon']),
      isDefaultCash: serializer.fromJson<bool>(json['isDefaultCash']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'balance': serializer.toJson<double>(balance),
      'icon': serializer.toJson<String?>(icon),
      'isDefaultCash': serializer.toJson<bool>(isDefaultCash),
      'isArchived': serializer.toJson<bool>(isArchived),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WalletAccount copyWith({
    int? id,
    String? name,
    double? balance,
    Value<String?> icon = const Value.absent(),
    bool? isDefaultCash,
    bool? isArchived,
    DateTime? updatedAt,
  }) => WalletAccount(
    id: id ?? this.id,
    name: name ?? this.name,
    balance: balance ?? this.balance,
    icon: icon.present ? icon.value : this.icon,
    isDefaultCash: isDefaultCash ?? this.isDefaultCash,
    isArchived: isArchived ?? this.isArchived,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WalletAccount copyWithCompanion(WalletAccountsCompanion data) {
    return WalletAccount(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      balance: data.balance.present ? data.balance.value : this.balance,
      icon: data.icon.present ? data.icon.value : this.icon,
      isDefaultCash:
          data.isDefaultCash.present
              ? data.isDefaultCash.value
              : this.isDefaultCash,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletAccount(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('icon: $icon, ')
          ..write('isDefaultCash: $isDefaultCash, ')
          ..write('isArchived: $isArchived, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    balance,
    icon,
    isDefaultCash,
    isArchived,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletAccount &&
          other.id == this.id &&
          other.name == this.name &&
          other.balance == this.balance &&
          other.icon == this.icon &&
          other.isDefaultCash == this.isDefaultCash &&
          other.isArchived == this.isArchived &&
          other.updatedAt == this.updatedAt);
}

class WalletAccountsCompanion extends UpdateCompanion<WalletAccount> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> balance;
  final Value<String?> icon;
  final Value<bool> isDefaultCash;
  final Value<bool> isArchived;
  final Value<DateTime> updatedAt;
  const WalletAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.balance = const Value.absent(),
    this.icon = const Value.absent(),
    this.isDefaultCash = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WalletAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.balance = const Value.absent(),
    this.icon = const Value.absent(),
    this.isDefaultCash = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<WalletAccount> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? balance,
    Expression<String>? icon,
    Expression<bool>? isDefaultCash,
    Expression<bool>? isArchived,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (balance != null) 'balance': balance,
      if (icon != null) 'icon': icon,
      if (isDefaultCash != null) 'is_default_cash': isDefaultCash,
      if (isArchived != null) 'is_archived': isArchived,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WalletAccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? balance,
    Value<String?>? icon,
    Value<bool>? isDefaultCash,
    Value<bool>? isArchived,
    Value<DateTime>? updatedAt,
  }) {
    return WalletAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      icon: icon ?? this.icon,
      isDefaultCash: isDefaultCash ?? this.isDefaultCash,
      isArchived: isArchived ?? this.isArchived,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isDefaultCash.present) {
      map['is_default_cash'] = Variable<bool>(isDefaultCash.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('icon: $icon, ')
          ..write('isDefaultCash: $isDefaultCash, ')
          ..write('isArchived: $isArchived, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$WalletDatabase extends GeneratedDatabase {
  _$WalletDatabase(QueryExecutor e) : super(e);
  $WalletDatabaseManager get managers => $WalletDatabaseManager(this);
  late final $WalletLedgerTable walletLedger = $WalletLedgerTable(this);
  late final $FeeMatrixTable feeMatrix = $FeeMatrixTable(this);
  late final $WalletSettingsTable walletSettings = $WalletSettingsTable(this);
  late final $WalletAccountsTable walletAccounts = $WalletAccountsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    walletLedger,
    feeMatrix,
    walletSettings,
    walletAccounts,
  ];
}

typedef $$WalletLedgerTableCreateCompanionBuilder =
    WalletLedgerCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String?> refNo,
      Value<String?> mobileNo,
      required String senderRecipient,
      required String type,
      required double amount,
      required double fee,
      required String mop,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime?> updatedAt,
      Value<bool> isArchived,
    });
typedef $$WalletLedgerTableUpdateCompanionBuilder =
    WalletLedgerCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String?> refNo,
      Value<String?> mobileNo,
      Value<String> senderRecipient,
      Value<String> type,
      Value<double> amount,
      Value<double> fee,
      Value<String> mop,
      Value<String> status,
      Value<String?> notes,
      Value<DateTime?> updatedAt,
      Value<bool> isArchived,
    });

class $$WalletLedgerTableFilterComposer
    extends Composer<_$WalletDatabase, $WalletLedgerTable> {
  $$WalletLedgerTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mobileNo => $composableBuilder(
    column: $table.mobileNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderRecipient => $composableBuilder(
    column: $table.senderRecipient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mop => $composableBuilder(
    column: $table.mop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WalletLedgerTableOrderingComposer
    extends Composer<_$WalletDatabase, $WalletLedgerTable> {
  $$WalletLedgerTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refNo => $composableBuilder(
    column: $table.refNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobileNo => $composableBuilder(
    column: $table.mobileNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderRecipient => $composableBuilder(
    column: $table.senderRecipient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mop => $composableBuilder(
    column: $table.mop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WalletLedgerTableAnnotationComposer
    extends Composer<_$WalletDatabase, $WalletLedgerTable> {
  $$WalletLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get refNo =>
      $composableBuilder(column: $table.refNo, builder: (column) => column);

  GeneratedColumn<String> get mobileNo =>
      $composableBuilder(column: $table.mobileNo, builder: (column) => column);

  GeneratedColumn<String> get senderRecipient => $composableBuilder(
    column: $table.senderRecipient,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get mop =>
      $composableBuilder(column: $table.mop, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );
}

class $$WalletLedgerTableTableManager
    extends
        RootTableManager<
          _$WalletDatabase,
          $WalletLedgerTable,
          WalletLedgerData,
          $$WalletLedgerTableFilterComposer,
          $$WalletLedgerTableOrderingComposer,
          $$WalletLedgerTableAnnotationComposer,
          $$WalletLedgerTableCreateCompanionBuilder,
          $$WalletLedgerTableUpdateCompanionBuilder,
          (
            WalletLedgerData,
            BaseReferences<
              _$WalletDatabase,
              $WalletLedgerTable,
              WalletLedgerData
            >,
          ),
          WalletLedgerData,
          PrefetchHooks Function()
        > {
  $$WalletLedgerTableTableManager(_$WalletDatabase db, $WalletLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$WalletLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$WalletLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$WalletLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> refNo = const Value.absent(),
                Value<String?> mobileNo = const Value.absent(),
                Value<String> senderRecipient = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double> fee = const Value.absent(),
                Value<String> mop = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
              }) => WalletLedgerCompanion(
                id: id,
                date: date,
                refNo: refNo,
                mobileNo: mobileNo,
                senderRecipient: senderRecipient,
                type: type,
                amount: amount,
                fee: fee,
                mop: mop,
                status: status,
                notes: notes,
                updatedAt: updatedAt,
                isArchived: isArchived,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> refNo = const Value.absent(),
                Value<String?> mobileNo = const Value.absent(),
                required String senderRecipient,
                required String type,
                required double amount,
                required double fee,
                required String mop,
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
              }) => WalletLedgerCompanion.insert(
                id: id,
                date: date,
                refNo: refNo,
                mobileNo: mobileNo,
                senderRecipient: senderRecipient,
                type: type,
                amount: amount,
                fee: fee,
                mop: mop,
                status: status,
                notes: notes,
                updatedAt: updatedAt,
                isArchived: isArchived,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WalletLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$WalletDatabase,
      $WalletLedgerTable,
      WalletLedgerData,
      $$WalletLedgerTableFilterComposer,
      $$WalletLedgerTableOrderingComposer,
      $$WalletLedgerTableAnnotationComposer,
      $$WalletLedgerTableCreateCompanionBuilder,
      $$WalletLedgerTableUpdateCompanionBuilder,
      (
        WalletLedgerData,
        BaseReferences<_$WalletDatabase, $WalletLedgerTable, WalletLedgerData>,
      ),
      WalletLedgerData,
      PrefetchHooks Function()
    >;
typedef $$FeeMatrixTableCreateCompanionBuilder =
    FeeMatrixCompanion Function({
      Value<int> id,
      required double minAmount,
      required double maxAmount,
      required double fee,
      Value<String> transactionType,
    });
typedef $$FeeMatrixTableUpdateCompanionBuilder =
    FeeMatrixCompanion Function({
      Value<int> id,
      Value<double> minAmount,
      Value<double> maxAmount,
      Value<double> fee,
      Value<String> transactionType,
    });

class $$FeeMatrixTableFilterComposer
    extends Composer<_$WalletDatabase, $FeeMatrixTable> {
  $$FeeMatrixTableFilterComposer({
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

  ColumnFilters<double> get minAmount => $composableBuilder(
    column: $table.minAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxAmount => $composableBuilder(
    column: $table.maxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeeMatrixTableOrderingComposer
    extends Composer<_$WalletDatabase, $FeeMatrixTable> {
  $$FeeMatrixTableOrderingComposer({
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

  ColumnOrderings<double> get minAmount => $composableBuilder(
    column: $table.minAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxAmount => $composableBuilder(
    column: $table.maxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeeMatrixTableAnnotationComposer
    extends Composer<_$WalletDatabase, $FeeMatrixTable> {
  $$FeeMatrixTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get minAmount =>
      $composableBuilder(column: $table.minAmount, builder: (column) => column);

  GeneratedColumn<double> get maxAmount =>
      $composableBuilder(column: $table.maxAmount, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => column,
  );
}

class $$FeeMatrixTableTableManager
    extends
        RootTableManager<
          _$WalletDatabase,
          $FeeMatrixTable,
          FeeMatrixData,
          $$FeeMatrixTableFilterComposer,
          $$FeeMatrixTableOrderingComposer,
          $$FeeMatrixTableAnnotationComposer,
          $$FeeMatrixTableCreateCompanionBuilder,
          $$FeeMatrixTableUpdateCompanionBuilder,
          (
            FeeMatrixData,
            BaseReferences<_$WalletDatabase, $FeeMatrixTable, FeeMatrixData>,
          ),
          FeeMatrixData,
          PrefetchHooks Function()
        > {
  $$FeeMatrixTableTableManager(_$WalletDatabase db, $FeeMatrixTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$FeeMatrixTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$FeeMatrixTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$FeeMatrixTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> minAmount = const Value.absent(),
                Value<double> maxAmount = const Value.absent(),
                Value<double> fee = const Value.absent(),
                Value<String> transactionType = const Value.absent(),
              }) => FeeMatrixCompanion(
                id: id,
                minAmount: minAmount,
                maxAmount: maxAmount,
                fee: fee,
                transactionType: transactionType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double minAmount,
                required double maxAmount,
                required double fee,
                Value<String> transactionType = const Value.absent(),
              }) => FeeMatrixCompanion.insert(
                id: id,
                minAmount: minAmount,
                maxAmount: maxAmount,
                fee: fee,
                transactionType: transactionType,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeeMatrixTableProcessedTableManager =
    ProcessedTableManager<
      _$WalletDatabase,
      $FeeMatrixTable,
      FeeMatrixData,
      $$FeeMatrixTableFilterComposer,
      $$FeeMatrixTableOrderingComposer,
      $$FeeMatrixTableAnnotationComposer,
      $$FeeMatrixTableCreateCompanionBuilder,
      $$FeeMatrixTableUpdateCompanionBuilder,
      (
        FeeMatrixData,
        BaseReferences<_$WalletDatabase, $FeeMatrixTable, FeeMatrixData>,
      ),
      FeeMatrixData,
      PrefetchHooks Function()
    >;
typedef $$WalletSettingsTableCreateCompanionBuilder =
    WalletSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$WalletSettingsTableUpdateCompanionBuilder =
    WalletSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$WalletSettingsTableFilterComposer
    extends Composer<_$WalletDatabase, $WalletSettingsTable> {
  $$WalletSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WalletSettingsTableOrderingComposer
    extends Composer<_$WalletDatabase, $WalletSettingsTable> {
  $$WalletSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WalletSettingsTableAnnotationComposer
    extends Composer<_$WalletDatabase, $WalletSettingsTable> {
  $$WalletSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$WalletSettingsTableTableManager
    extends
        RootTableManager<
          _$WalletDatabase,
          $WalletSettingsTable,
          WalletSetting,
          $$WalletSettingsTableFilterComposer,
          $$WalletSettingsTableOrderingComposer,
          $$WalletSettingsTableAnnotationComposer,
          $$WalletSettingsTableCreateCompanionBuilder,
          $$WalletSettingsTableUpdateCompanionBuilder,
          (
            WalletSetting,
            BaseReferences<
              _$WalletDatabase,
              $WalletSettingsTable,
              WalletSetting
            >,
          ),
          WalletSetting,
          PrefetchHooks Function()
        > {
  $$WalletSettingsTableTableManager(
    _$WalletDatabase db,
    $WalletSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$WalletSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$WalletSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$WalletSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  WalletSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => WalletSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WalletSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$WalletDatabase,
      $WalletSettingsTable,
      WalletSetting,
      $$WalletSettingsTableFilterComposer,
      $$WalletSettingsTableOrderingComposer,
      $$WalletSettingsTableAnnotationComposer,
      $$WalletSettingsTableCreateCompanionBuilder,
      $$WalletSettingsTableUpdateCompanionBuilder,
      (
        WalletSetting,
        BaseReferences<_$WalletDatabase, $WalletSettingsTable, WalletSetting>,
      ),
      WalletSetting,
      PrefetchHooks Function()
    >;
typedef $$WalletAccountsTableCreateCompanionBuilder =
    WalletAccountsCompanion Function({
      Value<int> id,
      required String name,
      Value<double> balance,
      Value<String?> icon,
      Value<bool> isDefaultCash,
      Value<bool> isArchived,
      Value<DateTime> updatedAt,
    });
typedef $$WalletAccountsTableUpdateCompanionBuilder =
    WalletAccountsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> balance,
      Value<String?> icon,
      Value<bool> isDefaultCash,
      Value<bool> isArchived,
      Value<DateTime> updatedAt,
    });

class $$WalletAccountsTableFilterComposer
    extends Composer<_$WalletDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefaultCash => $composableBuilder(
    column: $table.isDefaultCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WalletAccountsTableOrderingComposer
    extends Composer<_$WalletDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefaultCash => $composableBuilder(
    column: $table.isDefaultCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WalletAccountsTableAnnotationComposer
    extends Composer<_$WalletDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isDefaultCash => $composableBuilder(
    column: $table.isDefaultCash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WalletAccountsTableTableManager
    extends
        RootTableManager<
          _$WalletDatabase,
          $WalletAccountsTable,
          WalletAccount,
          $$WalletAccountsTableFilterComposer,
          $$WalletAccountsTableOrderingComposer,
          $$WalletAccountsTableAnnotationComposer,
          $$WalletAccountsTableCreateCompanionBuilder,
          $$WalletAccountsTableUpdateCompanionBuilder,
          (
            WalletAccount,
            BaseReferences<
              _$WalletDatabase,
              $WalletAccountsTable,
              WalletAccount
            >,
          ),
          WalletAccount,
          PrefetchHooks Function()
        > {
  $$WalletAccountsTableTableManager(
    _$WalletDatabase db,
    $WalletAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$WalletAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$WalletAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$WalletAccountsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> balance = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> isDefaultCash = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WalletAccountsCompanion(
                id: id,
                name: name,
                balance: balance,
                icon: icon,
                isDefaultCash: isDefaultCash,
                isArchived: isArchived,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<double> balance = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> isDefaultCash = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WalletAccountsCompanion.insert(
                id: id,
                name: name,
                balance: balance,
                icon: icon,
                isDefaultCash: isDefaultCash,
                isArchived: isArchived,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WalletAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$WalletDatabase,
      $WalletAccountsTable,
      WalletAccount,
      $$WalletAccountsTableFilterComposer,
      $$WalletAccountsTableOrderingComposer,
      $$WalletAccountsTableAnnotationComposer,
      $$WalletAccountsTableCreateCompanionBuilder,
      $$WalletAccountsTableUpdateCompanionBuilder,
      (
        WalletAccount,
        BaseReferences<_$WalletDatabase, $WalletAccountsTable, WalletAccount>,
      ),
      WalletAccount,
      PrefetchHooks Function()
    >;

class $WalletDatabaseManager {
  final _$WalletDatabase _db;
  $WalletDatabaseManager(this._db);
  $$WalletLedgerTableTableManager get walletLedger =>
      $$WalletLedgerTableTableManager(_db, _db.walletLedger);
  $$FeeMatrixTableTableManager get feeMatrix =>
      $$FeeMatrixTableTableManager(_db, _db.feeMatrix);
  $$WalletSettingsTableTableManager get walletSettings =>
      $$WalletSettingsTableTableManager(_db, _db.walletSettings);
  $$WalletAccountsTableTableManager get walletAccounts =>
      $$WalletAccountsTableTableManager(_db, _db.walletAccounts);
}

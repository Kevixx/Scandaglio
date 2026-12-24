// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scandaglio_database.dart';

// ignore_for_file: type=lint
class $WorkspacesTableTable extends WorkspacesTable
    with TableInfo<$WorkspacesTableTable, WorkspacesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkspacesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vatRateMeta = const VerificationMeta(
    'vatRate',
  );
  @override
  late final GeneratedColumn<String> vatRate = GeneratedColumn<String>(
    'vat_rate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetFoodCostMeta = const VerificationMeta(
    'targetFoodCost',
  );
  @override
  late final GeneratedColumn<String> targetFoodCost = GeneratedColumn<String>(
    'target_food_cost',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultQFactorMeta = const VerificationMeta(
    'defaultQFactor',
  );
  @override
  late final GeneratedColumn<String> defaultQFactor = GeneratedColumn<String>(
    'default_q_factor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costingMethodMeta = const VerificationMeta(
    'costingMethod',
  );
  @override
  late final GeneratedColumn<String> costingMethod = GeneratedColumn<String>(
    'costing_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    currency,
    vatRate,
    targetFoodCost,
    defaultQFactor,
    costingMethod,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workspaces';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkspacesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('vat_rate')) {
      context.handle(
        _vatRateMeta,
        vatRate.isAcceptableOrUnknown(data['vat_rate']!, _vatRateMeta),
      );
    } else if (isInserting) {
      context.missing(_vatRateMeta);
    }
    if (data.containsKey('target_food_cost')) {
      context.handle(
        _targetFoodCostMeta,
        targetFoodCost.isAcceptableOrUnknown(
          data['target_food_cost']!,
          _targetFoodCostMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetFoodCostMeta);
    }
    if (data.containsKey('default_q_factor')) {
      context.handle(
        _defaultQFactorMeta,
        defaultQFactor.isAcceptableOrUnknown(
          data['default_q_factor']!,
          _defaultQFactorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultQFactorMeta);
    }
    if (data.containsKey('costing_method')) {
      context.handle(
        _costingMethodMeta,
        costingMethod.isAcceptableOrUnknown(
          data['costing_method']!,
          _costingMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costingMethodMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkspacesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkspacesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      vatRate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vat_rate'],
      )!,
      targetFoodCost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_food_cost'],
      )!,
      defaultQFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_q_factor'],
      )!,
      costingMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}costing_method'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $WorkspacesTableTable createAlias(String alias) {
    return $WorkspacesTableTable(attachedDatabase, alias);
  }
}

class WorkspacesTableData extends DataClass
    implements Insertable<WorkspacesTableData> {
  final String id;
  final String name;
  final String currency;
  final String vatRate;
  final String targetFoodCost;
  final String defaultQFactor;
  final String costingMethod;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const WorkspacesTableData({
    required this.id,
    required this.name,
    required this.currency,
    required this.vatRate,
    required this.targetFoodCost,
    required this.defaultQFactor,
    required this.costingMethod,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['currency'] = Variable<String>(currency);
    map['vat_rate'] = Variable<String>(vatRate);
    map['target_food_cost'] = Variable<String>(targetFoodCost);
    map['default_q_factor'] = Variable<String>(defaultQFactor);
    map['costing_method'] = Variable<String>(costingMethod);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  WorkspacesTableCompanion toCompanion(bool nullToAbsent) {
    return WorkspacesTableCompanion(
      id: Value(id),
      name: Value(name),
      currency: Value(currency),
      vatRate: Value(vatRate),
      targetFoodCost: Value(targetFoodCost),
      defaultQFactor: Value(defaultQFactor),
      costingMethod: Value(costingMethod),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WorkspacesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkspacesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      currency: serializer.fromJson<String>(json['currency']),
      vatRate: serializer.fromJson<String>(json['vatRate']),
      targetFoodCost: serializer.fromJson<String>(json['targetFoodCost']),
      defaultQFactor: serializer.fromJson<String>(json['defaultQFactor']),
      costingMethod: serializer.fromJson<String>(json['costingMethod']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'currency': serializer.toJson<String>(currency),
      'vatRate': serializer.toJson<String>(vatRate),
      'targetFoodCost': serializer.toJson<String>(targetFoodCost),
      'defaultQFactor': serializer.toJson<String>(defaultQFactor),
      'costingMethod': serializer.toJson<String>(costingMethod),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  WorkspacesTableData copyWith({
    String? id,
    String? name,
    String? currency,
    String? vatRate,
    String? targetFoodCost,
    String? defaultQFactor,
    String? costingMethod,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => WorkspacesTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    vatRate: vatRate ?? this.vatRate,
    targetFoodCost: targetFoodCost ?? this.targetFoodCost,
    defaultQFactor: defaultQFactor ?? this.defaultQFactor,
    costingMethod: costingMethod ?? this.costingMethod,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  WorkspacesTableData copyWithCompanion(WorkspacesTableCompanion data) {
    return WorkspacesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      currency: data.currency.present ? data.currency.value : this.currency,
      vatRate: data.vatRate.present ? data.vatRate.value : this.vatRate,
      targetFoodCost: data.targetFoodCost.present
          ? data.targetFoodCost.value
          : this.targetFoodCost,
      defaultQFactor: data.defaultQFactor.present
          ? data.defaultQFactor.value
          : this.defaultQFactor,
      costingMethod: data.costingMethod.present
          ? data.costingMethod.value
          : this.costingMethod,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkspacesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('vatRate: $vatRate, ')
          ..write('targetFoodCost: $targetFoodCost, ')
          ..write('defaultQFactor: $defaultQFactor, ')
          ..write('costingMethod: $costingMethod, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    currency,
    vatRate,
    targetFoodCost,
    defaultQFactor,
    costingMethod,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkspacesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.currency == this.currency &&
          other.vatRate == this.vatRate &&
          other.targetFoodCost == this.targetFoodCost &&
          other.defaultQFactor == this.defaultQFactor &&
          other.costingMethod == this.costingMethod &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WorkspacesTableCompanion extends UpdateCompanion<WorkspacesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> currency;
  final Value<String> vatRate;
  final Value<String> targetFoodCost;
  final Value<String> defaultQFactor;
  final Value<String> costingMethod;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const WorkspacesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.currency = const Value.absent(),
    this.vatRate = const Value.absent(),
    this.targetFoodCost = const Value.absent(),
    this.defaultQFactor = const Value.absent(),
    this.costingMethod = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkspacesTableCompanion.insert({
    required String id,
    required String name,
    required String currency,
    required String vatRate,
    required String targetFoodCost,
    required String defaultQFactor,
    required String costingMethod,
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       currency = Value(currency),
       vatRate = Value(vatRate),
       targetFoodCost = Value(targetFoodCost),
       defaultQFactor = Value(defaultQFactor),
       costingMethod = Value(costingMethod),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WorkspacesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? currency,
    Expression<String>? vatRate,
    Expression<String>? targetFoodCost,
    Expression<String>? defaultQFactor,
    Expression<String>? costingMethod,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
      if (vatRate != null) 'vat_rate': vatRate,
      if (targetFoodCost != null) 'target_food_cost': targetFoodCost,
      if (defaultQFactor != null) 'default_q_factor': defaultQFactor,
      if (costingMethod != null) 'costing_method': costingMethod,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkspacesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? currency,
    Value<String>? vatRate,
    Value<String>? targetFoodCost,
    Value<String>? defaultQFactor,
    Value<String>? costingMethod,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return WorkspacesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      vatRate: vatRate ?? this.vatRate,
      targetFoodCost: targetFoodCost ?? this.targetFoodCost,
      defaultQFactor: defaultQFactor ?? this.defaultQFactor,
      costingMethod: costingMethod ?? this.costingMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (vatRate.present) {
      map['vat_rate'] = Variable<String>(vatRate.value);
    }
    if (targetFoodCost.present) {
      map['target_food_cost'] = Variable<String>(targetFoodCost.value);
    }
    if (defaultQFactor.present) {
      map['default_q_factor'] = Variable<String>(defaultQFactor.value);
    }
    if (costingMethod.present) {
      map['costing_method'] = Variable<String>(costingMethod.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkspacesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('vatRate: $vatRate, ')
          ..write('targetFoodCost: $targetFoodCost, ')
          ..write('defaultQFactor: $defaultQFactor, ')
          ..write('costingMethod: $costingMethod, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IngredientsTableTable extends IngredientsTable
    with TableInfo<$IngredientsTableTable, IngredientsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngredientsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workspaces (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dimensionMeta = const VerificationMeta(
    'dimension',
  );
  @override
  late final GeneratedColumn<String> dimension = GeneratedColumn<String>(
    'dimension',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yieldFractionMeta = const VerificationMeta(
    'yieldFraction',
  );
  @override
  late final GeneratedColumn<String> yieldFraction = GeneratedColumn<String>(
    'yield_fraction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultUnitCostAmountMeta =
      const VerificationMeta('defaultUnitCostAmount');
  @override
  late final GeneratedColumn<String> defaultUnitCostAmount =
      GeneratedColumn<String>(
        'default_unit_cost_amount',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultUnitCostCurrencyMeta =
      const VerificationMeta('defaultUnitCostCurrency');
  @override
  late final GeneratedColumn<String> defaultUnitCostCurrency =
      GeneratedColumn<String>(
        'default_unit_cost_currency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _densityGPerMlMeta = const VerificationMeta(
    'densityGPerMl',
  );
  @override
  late final GeneratedColumn<String> densityGPerMl = GeneratedColumn<String>(
    'density_g_per_ml',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gramsPerPieceMeta = const VerificationMeta(
    'gramsPerPiece',
  );
  @override
  late final GeneratedColumn<String> gramsPerPiece = GeneratedColumn<String>(
    'grams_per_piece',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    name,
    category,
    dimension,
    yieldFraction,
    defaultUnitCostAmount,
    defaultUnitCostCurrency,
    densityGPerMl,
    gramsPerPiece,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<IngredientsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('dimension')) {
      context.handle(
        _dimensionMeta,
        dimension.isAcceptableOrUnknown(data['dimension']!, _dimensionMeta),
      );
    } else if (isInserting) {
      context.missing(_dimensionMeta);
    }
    if (data.containsKey('yield_fraction')) {
      context.handle(
        _yieldFractionMeta,
        yieldFraction.isAcceptableOrUnknown(
          data['yield_fraction']!,
          _yieldFractionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_yieldFractionMeta);
    }
    if (data.containsKey('default_unit_cost_amount')) {
      context.handle(
        _defaultUnitCostAmountMeta,
        defaultUnitCostAmount.isAcceptableOrUnknown(
          data['default_unit_cost_amount']!,
          _defaultUnitCostAmountMeta,
        ),
      );
    }
    if (data.containsKey('default_unit_cost_currency')) {
      context.handle(
        _defaultUnitCostCurrencyMeta,
        defaultUnitCostCurrency.isAcceptableOrUnknown(
          data['default_unit_cost_currency']!,
          _defaultUnitCostCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('density_g_per_ml')) {
      context.handle(
        _densityGPerMlMeta,
        densityGPerMl.isAcceptableOrUnknown(
          data['density_g_per_ml']!,
          _densityGPerMlMeta,
        ),
      );
    }
    if (data.containsKey('grams_per_piece')) {
      context.handle(
        _gramsPerPieceMeta,
        gramsPerPiece.isAcceptableOrUnknown(
          data['grams_per_piece']!,
          _gramsPerPieceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IngredientsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IngredientsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      dimension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimension'],
      )!,
      yieldFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yield_fraction'],
      )!,
      defaultUnitCostAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_unit_cost_amount'],
      ),
      defaultUnitCostCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_unit_cost_currency'],
      ),
      densityGPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}density_g_per_ml'],
      ),
      gramsPerPiece: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grams_per_piece'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $IngredientsTableTable createAlias(String alias) {
    return $IngredientsTableTable(attachedDatabase, alias);
  }
}

class IngredientsTableData extends DataClass
    implements Insertable<IngredientsTableData> {
  final String id;
  final String workspaceId;
  final String name;
  final String category;
  final String dimension;
  final String yieldFraction;
  final String? defaultUnitCostAmount;
  final String? defaultUnitCostCurrency;
  final String? densityGPerMl;
  final String? gramsPerPiece;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const IngredientsTableData({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.category,
    required this.dimension,
    required this.yieldFraction,
    this.defaultUnitCostAmount,
    this.defaultUnitCostCurrency,
    this.densityGPerMl,
    this.gramsPerPiece,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['dimension'] = Variable<String>(dimension);
    map['yield_fraction'] = Variable<String>(yieldFraction);
    if (!nullToAbsent || defaultUnitCostAmount != null) {
      map['default_unit_cost_amount'] = Variable<String>(defaultUnitCostAmount);
    }
    if (!nullToAbsent || defaultUnitCostCurrency != null) {
      map['default_unit_cost_currency'] = Variable<String>(
        defaultUnitCostCurrency,
      );
    }
    if (!nullToAbsent || densityGPerMl != null) {
      map['density_g_per_ml'] = Variable<String>(densityGPerMl);
    }
    if (!nullToAbsent || gramsPerPiece != null) {
      map['grams_per_piece'] = Variable<String>(gramsPerPiece);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  IngredientsTableCompanion toCompanion(bool nullToAbsent) {
    return IngredientsTableCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      name: Value(name),
      category: Value(category),
      dimension: Value(dimension),
      yieldFraction: Value(yieldFraction),
      defaultUnitCostAmount: defaultUnitCostAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultUnitCostAmount),
      defaultUnitCostCurrency: defaultUnitCostCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultUnitCostCurrency),
      densityGPerMl: densityGPerMl == null && nullToAbsent
          ? const Value.absent()
          : Value(densityGPerMl),
      gramsPerPiece: gramsPerPiece == null && nullToAbsent
          ? const Value.absent()
          : Value(gramsPerPiece),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory IngredientsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IngredientsTableData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      dimension: serializer.fromJson<String>(json['dimension']),
      yieldFraction: serializer.fromJson<String>(json['yieldFraction']),
      defaultUnitCostAmount: serializer.fromJson<String?>(
        json['defaultUnitCostAmount'],
      ),
      defaultUnitCostCurrency: serializer.fromJson<String?>(
        json['defaultUnitCostCurrency'],
      ),
      densityGPerMl: serializer.fromJson<String?>(json['densityGPerMl']),
      gramsPerPiece: serializer.fromJson<String?>(json['gramsPerPiece']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'dimension': serializer.toJson<String>(dimension),
      'yieldFraction': serializer.toJson<String>(yieldFraction),
      'defaultUnitCostAmount': serializer.toJson<String?>(
        defaultUnitCostAmount,
      ),
      'defaultUnitCostCurrency': serializer.toJson<String?>(
        defaultUnitCostCurrency,
      ),
      'densityGPerMl': serializer.toJson<String?>(densityGPerMl),
      'gramsPerPiece': serializer.toJson<String?>(gramsPerPiece),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  IngredientsTableData copyWith({
    String? id,
    String? workspaceId,
    String? name,
    String? category,
    String? dimension,
    String? yieldFraction,
    Value<String?> defaultUnitCostAmount = const Value.absent(),
    Value<String?> defaultUnitCostCurrency = const Value.absent(),
    Value<String?> densityGPerMl = const Value.absent(),
    Value<String?> gramsPerPiece = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => IngredientsTableData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    name: name ?? this.name,
    category: category ?? this.category,
    dimension: dimension ?? this.dimension,
    yieldFraction: yieldFraction ?? this.yieldFraction,
    defaultUnitCostAmount: defaultUnitCostAmount.present
        ? defaultUnitCostAmount.value
        : this.defaultUnitCostAmount,
    defaultUnitCostCurrency: defaultUnitCostCurrency.present
        ? defaultUnitCostCurrency.value
        : this.defaultUnitCostCurrency,
    densityGPerMl: densityGPerMl.present
        ? densityGPerMl.value
        : this.densityGPerMl,
    gramsPerPiece: gramsPerPiece.present
        ? gramsPerPiece.value
        : this.gramsPerPiece,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  IngredientsTableData copyWithCompanion(IngredientsTableCompanion data) {
    return IngredientsTableData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      dimension: data.dimension.present ? data.dimension.value : this.dimension,
      yieldFraction: data.yieldFraction.present
          ? data.yieldFraction.value
          : this.yieldFraction,
      defaultUnitCostAmount: data.defaultUnitCostAmount.present
          ? data.defaultUnitCostAmount.value
          : this.defaultUnitCostAmount,
      defaultUnitCostCurrency: data.defaultUnitCostCurrency.present
          ? data.defaultUnitCostCurrency.value
          : this.defaultUnitCostCurrency,
      densityGPerMl: data.densityGPerMl.present
          ? data.densityGPerMl.value
          : this.densityGPerMl,
      gramsPerPiece: data.gramsPerPiece.present
          ? data.gramsPerPiece.value
          : this.gramsPerPiece,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IngredientsTableData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('dimension: $dimension, ')
          ..write('yieldFraction: $yieldFraction, ')
          ..write('defaultUnitCostAmount: $defaultUnitCostAmount, ')
          ..write('defaultUnitCostCurrency: $defaultUnitCostCurrency, ')
          ..write('densityGPerMl: $densityGPerMl, ')
          ..write('gramsPerPiece: $gramsPerPiece, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    name,
    category,
    dimension,
    yieldFraction,
    defaultUnitCostAmount,
    defaultUnitCostCurrency,
    densityGPerMl,
    gramsPerPiece,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IngredientsTableData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.name == this.name &&
          other.category == this.category &&
          other.dimension == this.dimension &&
          other.yieldFraction == this.yieldFraction &&
          other.defaultUnitCostAmount == this.defaultUnitCostAmount &&
          other.defaultUnitCostCurrency == this.defaultUnitCostCurrency &&
          other.densityGPerMl == this.densityGPerMl &&
          other.gramsPerPiece == this.gramsPerPiece &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class IngredientsTableCompanion extends UpdateCompanion<IngredientsTableData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> name;
  final Value<String> category;
  final Value<String> dimension;
  final Value<String> yieldFraction;
  final Value<String?> defaultUnitCostAmount;
  final Value<String?> defaultUnitCostCurrency;
  final Value<String?> densityGPerMl;
  final Value<String?> gramsPerPiece;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const IngredientsTableCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.dimension = const Value.absent(),
    this.yieldFraction = const Value.absent(),
    this.defaultUnitCostAmount = const Value.absent(),
    this.defaultUnitCostCurrency = const Value.absent(),
    this.densityGPerMl = const Value.absent(),
    this.gramsPerPiece = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IngredientsTableCompanion.insert({
    required String id,
    required String workspaceId,
    required String name,
    this.category = const Value.absent(),
    required String dimension,
    required String yieldFraction,
    this.defaultUnitCostAmount = const Value.absent(),
    this.defaultUnitCostCurrency = const Value.absent(),
    this.densityGPerMl = const Value.absent(),
    this.gramsPerPiece = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       name = Value(name),
       dimension = Value(dimension),
       yieldFraction = Value(yieldFraction),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<IngredientsTableData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? dimension,
    Expression<String>? yieldFraction,
    Expression<String>? defaultUnitCostAmount,
    Expression<String>? defaultUnitCostCurrency,
    Expression<String>? densityGPerMl,
    Expression<String>? gramsPerPiece,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (dimension != null) 'dimension': dimension,
      if (yieldFraction != null) 'yield_fraction': yieldFraction,
      if (defaultUnitCostAmount != null)
        'default_unit_cost_amount': defaultUnitCostAmount,
      if (defaultUnitCostCurrency != null)
        'default_unit_cost_currency': defaultUnitCostCurrency,
      if (densityGPerMl != null) 'density_g_per_ml': densityGPerMl,
      if (gramsPerPiece != null) 'grams_per_piece': gramsPerPiece,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IngredientsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? name,
    Value<String>? category,
    Value<String>? dimension,
    Value<String>? yieldFraction,
    Value<String?>? defaultUnitCostAmount,
    Value<String?>? defaultUnitCostCurrency,
    Value<String?>? densityGPerMl,
    Value<String?>? gramsPerPiece,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return IngredientsTableCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      category: category ?? this.category,
      dimension: dimension ?? this.dimension,
      yieldFraction: yieldFraction ?? this.yieldFraction,
      defaultUnitCostAmount:
          defaultUnitCostAmount ?? this.defaultUnitCostAmount,
      defaultUnitCostCurrency:
          defaultUnitCostCurrency ?? this.defaultUnitCostCurrency,
      densityGPerMl: densityGPerMl ?? this.densityGPerMl,
      gramsPerPiece: gramsPerPiece ?? this.gramsPerPiece,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (dimension.present) {
      map['dimension'] = Variable<String>(dimension.value);
    }
    if (yieldFraction.present) {
      map['yield_fraction'] = Variable<String>(yieldFraction.value);
    }
    if (defaultUnitCostAmount.present) {
      map['default_unit_cost_amount'] = Variable<String>(
        defaultUnitCostAmount.value,
      );
    }
    if (defaultUnitCostCurrency.present) {
      map['default_unit_cost_currency'] = Variable<String>(
        defaultUnitCostCurrency.value,
      );
    }
    if (densityGPerMl.present) {
      map['density_g_per_ml'] = Variable<String>(densityGPerMl.value);
    }
    if (gramsPerPiece.present) {
      map['grams_per_piece'] = Variable<String>(gramsPerPiece.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngredientsTableCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('dimension: $dimension, ')
          ..write('yieldFraction: $yieldFraction, ')
          ..write('defaultUnitCostAmount: $defaultUnitCostAmount, ')
          ..write('defaultUnitCostCurrency: $defaultUnitCostCurrency, ')
          ..write('densityGPerMl: $densityGPerMl, ')
          ..write('gramsPerPiece: $gramsPerPiece, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTableTable extends PurchasesTable
    with TableInfo<$PurchasesTableTable, PurchasesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workspaces (id)',
    ),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<String> purchasedAt = GeneratedColumn<String>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  @override
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
    'supplier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    purchasedAt,
    currency,
    supplier,
    note,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchasesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchasedAtMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchasesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchasesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchased_at'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PurchasesTableTable createAlias(String alias) {
    return $PurchasesTableTable(attachedDatabase, alias);
  }
}

class PurchasesTableData extends DataClass
    implements Insertable<PurchasesTableData> {
  final String id;
  final String workspaceId;
  final String purchasedAt;
  final String currency;
  final String supplier;
  final String note;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const PurchasesTableData({
    required this.id,
    required this.workspaceId,
    required this.purchasedAt,
    required this.currency,
    required this.supplier,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['purchased_at'] = Variable<String>(purchasedAt);
    map['currency'] = Variable<String>(currency);
    map['supplier'] = Variable<String>(supplier);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  PurchasesTableCompanion toCompanion(bool nullToAbsent) {
    return PurchasesTableCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      purchasedAt: Value(purchasedAt),
      currency: Value(currency),
      supplier: Value(supplier),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PurchasesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchasesTableData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      purchasedAt: serializer.fromJson<String>(json['purchasedAt']),
      currency: serializer.fromJson<String>(json['currency']),
      supplier: serializer.fromJson<String>(json['supplier']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'purchasedAt': serializer.toJson<String>(purchasedAt),
      'currency': serializer.toJson<String>(currency),
      'supplier': serializer.toJson<String>(supplier),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  PurchasesTableData copyWith({
    String? id,
    String? workspaceId,
    String? purchasedAt,
    String? currency,
    String? supplier,
    String? note,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => PurchasesTableData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    purchasedAt: purchasedAt ?? this.purchasedAt,
    currency: currency ?? this.currency,
    supplier: supplier ?? this.supplier,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PurchasesTableData copyWithCompanion(PurchasesTableCompanion data) {
    return PurchasesTableData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      currency: data.currency.present ? data.currency.value : this.currency,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesTableData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('currency: $currency, ')
          ..write('supplier: $supplier, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    purchasedAt,
    currency,
    supplier,
    note,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchasesTableData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.purchasedAt == this.purchasedAt &&
          other.currency == this.currency &&
          other.supplier == this.supplier &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PurchasesTableCompanion extends UpdateCompanion<PurchasesTableData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> purchasedAt;
  final Value<String> currency;
  final Value<String> supplier;
  final Value<String> note;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const PurchasesTableCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.currency = const Value.absent(),
    this.supplier = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesTableCompanion.insert({
    required String id,
    required String workspaceId,
    required String purchasedAt,
    required String currency,
    this.supplier = const Value.absent(),
    this.note = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       purchasedAt = Value(purchasedAt),
       currency = Value(currency),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PurchasesTableData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? purchasedAt,
    Expression<String>? currency,
    Expression<String>? supplier,
    Expression<String>? note,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (currency != null) 'currency': currency,
      if (supplier != null) 'supplier': supplier,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? purchasedAt,
    Value<String>? currency,
    Value<String>? supplier,
    Value<String>? note,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PurchasesTableCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      currency: currency ?? this.currency,
      supplier: supplier ?? this.supplier,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<String>(purchasedAt.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesTableCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('currency: $currency, ')
          ..write('supplier: $supplier, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchaseLinesTableTable extends PurchaseLinesTable
    with TableInfo<$PurchaseLinesTableTable, PurchaseLinesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseLinesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workspaces (id)',
    ),
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchases (id)',
    ),
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packCountMeta = const VerificationMeta(
    'packCount',
  );
  @override
  late final GeneratedColumn<String> packCount = GeneratedColumn<String>(
    'pack_count',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packSizeAmountMeta = const VerificationMeta(
    'packSizeAmount',
  );
  @override
  late final GeneratedColumn<String> packSizeAmount = GeneratedColumn<String>(
    'pack_size_amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packSizeUnitMeta = const VerificationMeta(
    'packSizeUnit',
  );
  @override
  late final GeneratedColumn<String> packSizeUnit = GeneratedColumn<String>(
    'pack_size_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPriceAmountMeta = const VerificationMeta(
    'totalPriceAmount',
  );
  @override
  late final GeneratedColumn<String> totalPriceAmount = GeneratedColumn<String>(
    'total_price_amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    purchaseId,
    ingredientId,
    position,
    packCount,
    packSizeAmount,
    packSizeUnit,
    totalPriceAmount,
    currency,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseLinesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('pack_count')) {
      context.handle(
        _packCountMeta,
        packCount.isAcceptableOrUnknown(data['pack_count']!, _packCountMeta),
      );
    } else if (isInserting) {
      context.missing(_packCountMeta);
    }
    if (data.containsKey('pack_size_amount')) {
      context.handle(
        _packSizeAmountMeta,
        packSizeAmount.isAcceptableOrUnknown(
          data['pack_size_amount']!,
          _packSizeAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packSizeAmountMeta);
    }
    if (data.containsKey('pack_size_unit')) {
      context.handle(
        _packSizeUnitMeta,
        packSizeUnit.isAcceptableOrUnknown(
          data['pack_size_unit']!,
          _packSizeUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packSizeUnitMeta);
    }
    if (data.containsKey('total_price_amount')) {
      context.handle(
        _totalPriceAmountMeta,
        totalPriceAmount.isAcceptableOrUnknown(
          data['total_price_amount']!,
          _totalPriceAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalPriceAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseLinesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseLinesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      )!,
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredient_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      packCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_count'],
      )!,
      packSizeAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_size_amount'],
      )!,
      packSizeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_size_unit'],
      )!,
      totalPriceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}total_price_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PurchaseLinesTableTable createAlias(String alias) {
    return $PurchaseLinesTableTable(attachedDatabase, alias);
  }
}

class PurchaseLinesTableData extends DataClass
    implements Insertable<PurchaseLinesTableData> {
  final String id;
  final String workspaceId;
  final String purchaseId;
  final String ingredientId;
  final int position;
  final String packCount;
  final String packSizeAmount;
  final String packSizeUnit;
  final String totalPriceAmount;
  final String currency;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const PurchaseLinesTableData({
    required this.id,
    required this.workspaceId,
    required this.purchaseId,
    required this.ingredientId,
    required this.position,
    required this.packCount,
    required this.packSizeAmount,
    required this.packSizeUnit,
    required this.totalPriceAmount,
    required this.currency,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['purchase_id'] = Variable<String>(purchaseId);
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['position'] = Variable<int>(position);
    map['pack_count'] = Variable<String>(packCount);
    map['pack_size_amount'] = Variable<String>(packSizeAmount);
    map['pack_size_unit'] = Variable<String>(packSizeUnit);
    map['total_price_amount'] = Variable<String>(totalPriceAmount);
    map['currency'] = Variable<String>(currency);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  PurchaseLinesTableCompanion toCompanion(bool nullToAbsent) {
    return PurchaseLinesTableCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      purchaseId: Value(purchaseId),
      ingredientId: Value(ingredientId),
      position: Value(position),
      packCount: Value(packCount),
      packSizeAmount: Value(packSizeAmount),
      packSizeUnit: Value(packSizeUnit),
      totalPriceAmount: Value(totalPriceAmount),
      currency: Value(currency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PurchaseLinesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseLinesTableData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      purchaseId: serializer.fromJson<String>(json['purchaseId']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      position: serializer.fromJson<int>(json['position']),
      packCount: serializer.fromJson<String>(json['packCount']),
      packSizeAmount: serializer.fromJson<String>(json['packSizeAmount']),
      packSizeUnit: serializer.fromJson<String>(json['packSizeUnit']),
      totalPriceAmount: serializer.fromJson<String>(json['totalPriceAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'purchaseId': serializer.toJson<String>(purchaseId),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'position': serializer.toJson<int>(position),
      'packCount': serializer.toJson<String>(packCount),
      'packSizeAmount': serializer.toJson<String>(packSizeAmount),
      'packSizeUnit': serializer.toJson<String>(packSizeUnit),
      'totalPriceAmount': serializer.toJson<String>(totalPriceAmount),
      'currency': serializer.toJson<String>(currency),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  PurchaseLinesTableData copyWith({
    String? id,
    String? workspaceId,
    String? purchaseId,
    String? ingredientId,
    int? position,
    String? packCount,
    String? packSizeAmount,
    String? packSizeUnit,
    String? totalPriceAmount,
    String? currency,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => PurchaseLinesTableData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    purchaseId: purchaseId ?? this.purchaseId,
    ingredientId: ingredientId ?? this.ingredientId,
    position: position ?? this.position,
    packCount: packCount ?? this.packCount,
    packSizeAmount: packSizeAmount ?? this.packSizeAmount,
    packSizeUnit: packSizeUnit ?? this.packSizeUnit,
    totalPriceAmount: totalPriceAmount ?? this.totalPriceAmount,
    currency: currency ?? this.currency,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PurchaseLinesTableData copyWithCompanion(PurchaseLinesTableCompanion data) {
    return PurchaseLinesTableData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      position: data.position.present ? data.position.value : this.position,
      packCount: data.packCount.present ? data.packCount.value : this.packCount,
      packSizeAmount: data.packSizeAmount.present
          ? data.packSizeAmount.value
          : this.packSizeAmount,
      packSizeUnit: data.packSizeUnit.present
          ? data.packSizeUnit.value
          : this.packSizeUnit,
      totalPriceAmount: data.totalPriceAmount.present
          ? data.totalPriceAmount.value
          : this.totalPriceAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLinesTableData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('position: $position, ')
          ..write('packCount: $packCount, ')
          ..write('packSizeAmount: $packSizeAmount, ')
          ..write('packSizeUnit: $packSizeUnit, ')
          ..write('totalPriceAmount: $totalPriceAmount, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    purchaseId,
    ingredientId,
    position,
    packCount,
    packSizeAmount,
    packSizeUnit,
    totalPriceAmount,
    currency,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseLinesTableData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.purchaseId == this.purchaseId &&
          other.ingredientId == this.ingredientId &&
          other.position == this.position &&
          other.packCount == this.packCount &&
          other.packSizeAmount == this.packSizeAmount &&
          other.packSizeUnit == this.packSizeUnit &&
          other.totalPriceAmount == this.totalPriceAmount &&
          other.currency == this.currency &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PurchaseLinesTableCompanion
    extends UpdateCompanion<PurchaseLinesTableData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> purchaseId;
  final Value<String> ingredientId;
  final Value<int> position;
  final Value<String> packCount;
  final Value<String> packSizeAmount;
  final Value<String> packSizeUnit;
  final Value<String> totalPriceAmount;
  final Value<String> currency;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const PurchaseLinesTableCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.position = const Value.absent(),
    this.packCount = const Value.absent(),
    this.packSizeAmount = const Value.absent(),
    this.packSizeUnit = const Value.absent(),
    this.totalPriceAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseLinesTableCompanion.insert({
    required String id,
    required String workspaceId,
    required String purchaseId,
    required String ingredientId,
    required int position,
    required String packCount,
    required String packSizeAmount,
    required String packSizeUnit,
    required String totalPriceAmount,
    required String currency,
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       purchaseId = Value(purchaseId),
       ingredientId = Value(ingredientId),
       position = Value(position),
       packCount = Value(packCount),
       packSizeAmount = Value(packSizeAmount),
       packSizeUnit = Value(packSizeUnit),
       totalPriceAmount = Value(totalPriceAmount),
       currency = Value(currency),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PurchaseLinesTableData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? purchaseId,
    Expression<String>? ingredientId,
    Expression<int>? position,
    Expression<String>? packCount,
    Expression<String>? packSizeAmount,
    Expression<String>? packSizeUnit,
    Expression<String>? totalPriceAmount,
    Expression<String>? currency,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (position != null) 'position': position,
      if (packCount != null) 'pack_count': packCount,
      if (packSizeAmount != null) 'pack_size_amount': packSizeAmount,
      if (packSizeUnit != null) 'pack_size_unit': packSizeUnit,
      if (totalPriceAmount != null) 'total_price_amount': totalPriceAmount,
      if (currency != null) 'currency': currency,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseLinesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? purchaseId,
    Value<String>? ingredientId,
    Value<int>? position,
    Value<String>? packCount,
    Value<String>? packSizeAmount,
    Value<String>? packSizeUnit,
    Value<String>? totalPriceAmount,
    Value<String>? currency,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PurchaseLinesTableCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      purchaseId: purchaseId ?? this.purchaseId,
      ingredientId: ingredientId ?? this.ingredientId,
      position: position ?? this.position,
      packCount: packCount ?? this.packCount,
      packSizeAmount: packSizeAmount ?? this.packSizeAmount,
      packSizeUnit: packSizeUnit ?? this.packSizeUnit,
      totalPriceAmount: totalPriceAmount ?? this.totalPriceAmount,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (packCount.present) {
      map['pack_count'] = Variable<String>(packCount.value);
    }
    if (packSizeAmount.present) {
      map['pack_size_amount'] = Variable<String>(packSizeAmount.value);
    }
    if (packSizeUnit.present) {
      map['pack_size_unit'] = Variable<String>(packSizeUnit.value);
    }
    if (totalPriceAmount.present) {
      map['total_price_amount'] = Variable<String>(totalPriceAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLinesTableCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('position: $position, ')
          ..write('packCount: $packCount, ')
          ..write('packSizeAmount: $packSizeAmount, ')
          ..write('packSizeUnit: $packSizeUnit, ')
          ..write('totalPriceAmount: $totalPriceAmount, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipesTableTable extends RecipesTable
    with TableInfo<$RecipesTableTable, RecipesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workspaces (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portionsMeta = const VerificationMeta(
    'portions',
  );
  @override
  late final GeneratedColumn<String> portions = GeneratedColumn<String>(
    'portions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qFactorFractionMeta = const VerificationMeta(
    'qFactorFraction',
  );
  @override
  late final GeneratedColumn<String> qFactorFraction = GeneratedColumn<String>(
    'q_factor_fraction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetFoodCostFractionMeta =
      const VerificationMeta('targetFoodCostFraction');
  @override
  late final GeneratedColumn<String> targetFoodCostFraction =
      GeneratedColumn<String>(
        'target_food_cost_fraction',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _menuPriceAmountMeta = const VerificationMeta(
    'menuPriceAmount',
  );
  @override
  late final GeneratedColumn<String> menuPriceAmount = GeneratedColumn<String>(
    'menu_price_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _menuPriceCurrencyMeta = const VerificationMeta(
    'menuPriceCurrency',
  );
  @override
  late final GeneratedColumn<String> menuPriceCurrency =
      GeneratedColumn<String>(
        'menu_price_currency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    name,
    portions,
    qFactorFraction,
    targetFoodCostFraction,
    menuPriceAmount,
    menuPriceCurrency,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('portions')) {
      context.handle(
        _portionsMeta,
        portions.isAcceptableOrUnknown(data['portions']!, _portionsMeta),
      );
    } else if (isInserting) {
      context.missing(_portionsMeta);
    }
    if (data.containsKey('q_factor_fraction')) {
      context.handle(
        _qFactorFractionMeta,
        qFactorFraction.isAcceptableOrUnknown(
          data['q_factor_fraction']!,
          _qFactorFractionMeta,
        ),
      );
    }
    if (data.containsKey('target_food_cost_fraction')) {
      context.handle(
        _targetFoodCostFractionMeta,
        targetFoodCostFraction.isAcceptableOrUnknown(
          data['target_food_cost_fraction']!,
          _targetFoodCostFractionMeta,
        ),
      );
    }
    if (data.containsKey('menu_price_amount')) {
      context.handle(
        _menuPriceAmountMeta,
        menuPriceAmount.isAcceptableOrUnknown(
          data['menu_price_amount']!,
          _menuPriceAmountMeta,
        ),
      );
    }
    if (data.containsKey('menu_price_currency')) {
      context.handle(
        _menuPriceCurrencyMeta,
        menuPriceCurrency.isAcceptableOrUnknown(
          data['menu_price_currency']!,
          _menuPriceCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      portions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portions'],
      )!,
      qFactorFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}q_factor_fraction'],
      ),
      targetFoodCostFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_food_cost_fraction'],
      ),
      menuPriceAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}menu_price_amount'],
      ),
      menuPriceCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}menu_price_currency'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RecipesTableTable createAlias(String alias) {
    return $RecipesTableTable(attachedDatabase, alias);
  }
}

class RecipesTableData extends DataClass
    implements Insertable<RecipesTableData> {
  final String id;
  final String workspaceId;
  final String name;
  final String portions;
  final String? qFactorFraction;
  final String? targetFoodCostFraction;
  final String? menuPriceAmount;
  final String? menuPriceCurrency;
  final String notes;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const RecipesTableData({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.portions,
    this.qFactorFraction,
    this.targetFoodCostFraction,
    this.menuPriceAmount,
    this.menuPriceCurrency,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['name'] = Variable<String>(name);
    map['portions'] = Variable<String>(portions);
    if (!nullToAbsent || qFactorFraction != null) {
      map['q_factor_fraction'] = Variable<String>(qFactorFraction);
    }
    if (!nullToAbsent || targetFoodCostFraction != null) {
      map['target_food_cost_fraction'] = Variable<String>(
        targetFoodCostFraction,
      );
    }
    if (!nullToAbsent || menuPriceAmount != null) {
      map['menu_price_amount'] = Variable<String>(menuPriceAmount);
    }
    if (!nullToAbsent || menuPriceCurrency != null) {
      map['menu_price_currency'] = Variable<String>(menuPriceCurrency);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  RecipesTableCompanion toCompanion(bool nullToAbsent) {
    return RecipesTableCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      name: Value(name),
      portions: Value(portions),
      qFactorFraction: qFactorFraction == null && nullToAbsent
          ? const Value.absent()
          : Value(qFactorFraction),
      targetFoodCostFraction: targetFoodCostFraction == null && nullToAbsent
          ? const Value.absent()
          : Value(targetFoodCostFraction),
      menuPriceAmount: menuPriceAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(menuPriceAmount),
      menuPriceCurrency: menuPriceCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(menuPriceCurrency),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RecipesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipesTableData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      name: serializer.fromJson<String>(json['name']),
      portions: serializer.fromJson<String>(json['portions']),
      qFactorFraction: serializer.fromJson<String?>(json['qFactorFraction']),
      targetFoodCostFraction: serializer.fromJson<String?>(
        json['targetFoodCostFraction'],
      ),
      menuPriceAmount: serializer.fromJson<String?>(json['menuPriceAmount']),
      menuPriceCurrency: serializer.fromJson<String?>(
        json['menuPriceCurrency'],
      ),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'name': serializer.toJson<String>(name),
      'portions': serializer.toJson<String>(portions),
      'qFactorFraction': serializer.toJson<String?>(qFactorFraction),
      'targetFoodCostFraction': serializer.toJson<String?>(
        targetFoodCostFraction,
      ),
      'menuPriceAmount': serializer.toJson<String?>(menuPriceAmount),
      'menuPriceCurrency': serializer.toJson<String?>(menuPriceCurrency),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  RecipesTableData copyWith({
    String? id,
    String? workspaceId,
    String? name,
    String? portions,
    Value<String?> qFactorFraction = const Value.absent(),
    Value<String?> targetFoodCostFraction = const Value.absent(),
    Value<String?> menuPriceAmount = const Value.absent(),
    Value<String?> menuPriceCurrency = const Value.absent(),
    String? notes,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => RecipesTableData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    name: name ?? this.name,
    portions: portions ?? this.portions,
    qFactorFraction: qFactorFraction.present
        ? qFactorFraction.value
        : this.qFactorFraction,
    targetFoodCostFraction: targetFoodCostFraction.present
        ? targetFoodCostFraction.value
        : this.targetFoodCostFraction,
    menuPriceAmount: menuPriceAmount.present
        ? menuPriceAmount.value
        : this.menuPriceAmount,
    menuPriceCurrency: menuPriceCurrency.present
        ? menuPriceCurrency.value
        : this.menuPriceCurrency,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  RecipesTableData copyWithCompanion(RecipesTableCompanion data) {
    return RecipesTableData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      name: data.name.present ? data.name.value : this.name,
      portions: data.portions.present ? data.portions.value : this.portions,
      qFactorFraction: data.qFactorFraction.present
          ? data.qFactorFraction.value
          : this.qFactorFraction,
      targetFoodCostFraction: data.targetFoodCostFraction.present
          ? data.targetFoodCostFraction.value
          : this.targetFoodCostFraction,
      menuPriceAmount: data.menuPriceAmount.present
          ? data.menuPriceAmount.value
          : this.menuPriceAmount,
      menuPriceCurrency: data.menuPriceCurrency.present
          ? data.menuPriceCurrency.value
          : this.menuPriceCurrency,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipesTableData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('portions: $portions, ')
          ..write('qFactorFraction: $qFactorFraction, ')
          ..write('targetFoodCostFraction: $targetFoodCostFraction, ')
          ..write('menuPriceAmount: $menuPriceAmount, ')
          ..write('menuPriceCurrency: $menuPriceCurrency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    name,
    portions,
    qFactorFraction,
    targetFoodCostFraction,
    menuPriceAmount,
    menuPriceCurrency,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipesTableData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.name == this.name &&
          other.portions == this.portions &&
          other.qFactorFraction == this.qFactorFraction &&
          other.targetFoodCostFraction == this.targetFoodCostFraction &&
          other.menuPriceAmount == this.menuPriceAmount &&
          other.menuPriceCurrency == this.menuPriceCurrency &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RecipesTableCompanion extends UpdateCompanion<RecipesTableData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> name;
  final Value<String> portions;
  final Value<String?> qFactorFraction;
  final Value<String?> targetFoodCostFraction;
  final Value<String?> menuPriceAmount;
  final Value<String?> menuPriceCurrency;
  final Value<String> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const RecipesTableCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.name = const Value.absent(),
    this.portions = const Value.absent(),
    this.qFactorFraction = const Value.absent(),
    this.targetFoodCostFraction = const Value.absent(),
    this.menuPriceAmount = const Value.absent(),
    this.menuPriceCurrency = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipesTableCompanion.insert({
    required String id,
    required String workspaceId,
    required String name,
    required String portions,
    this.qFactorFraction = const Value.absent(),
    this.targetFoodCostFraction = const Value.absent(),
    this.menuPriceAmount = const Value.absent(),
    this.menuPriceCurrency = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       name = Value(name),
       portions = Value(portions),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RecipesTableData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? name,
    Expression<String>? portions,
    Expression<String>? qFactorFraction,
    Expression<String>? targetFoodCostFraction,
    Expression<String>? menuPriceAmount,
    Expression<String>? menuPriceCurrency,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (name != null) 'name': name,
      if (portions != null) 'portions': portions,
      if (qFactorFraction != null) 'q_factor_fraction': qFactorFraction,
      if (targetFoodCostFraction != null)
        'target_food_cost_fraction': targetFoodCostFraction,
      if (menuPriceAmount != null) 'menu_price_amount': menuPriceAmount,
      if (menuPriceCurrency != null) 'menu_price_currency': menuPriceCurrency,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? name,
    Value<String>? portions,
    Value<String?>? qFactorFraction,
    Value<String?>? targetFoodCostFraction,
    Value<String?>? menuPriceAmount,
    Value<String?>? menuPriceCurrency,
    Value<String>? notes,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RecipesTableCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      portions: portions ?? this.portions,
      qFactorFraction: qFactorFraction ?? this.qFactorFraction,
      targetFoodCostFraction:
          targetFoodCostFraction ?? this.targetFoodCostFraction,
      menuPriceAmount: menuPriceAmount ?? this.menuPriceAmount,
      menuPriceCurrency: menuPriceCurrency ?? this.menuPriceCurrency,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (portions.present) {
      map['portions'] = Variable<String>(portions.value);
    }
    if (qFactorFraction.present) {
      map['q_factor_fraction'] = Variable<String>(qFactorFraction.value);
    }
    if (targetFoodCostFraction.present) {
      map['target_food_cost_fraction'] = Variable<String>(
        targetFoodCostFraction.value,
      );
    }
    if (menuPriceAmount.present) {
      map['menu_price_amount'] = Variable<String>(menuPriceAmount.value);
    }
    if (menuPriceCurrency.present) {
      map['menu_price_currency'] = Variable<String>(menuPriceCurrency.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesTableCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('name: $name, ')
          ..write('portions: $portions, ')
          ..write('qFactorFraction: $qFactorFraction, ')
          ..write('targetFoodCostFraction: $targetFoodCostFraction, ')
          ..write('menuPriceAmount: $menuPriceAmount, ')
          ..write('menuPriceCurrency: $menuPriceCurrency, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeLinesTableTable extends RecipeLinesTable
    with TableInfo<$RecipeLinesTableTable, RecipeLinesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeLinesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workspaceIdMeta = const VerificationMeta(
    'workspaceId',
  );
  @override
  late final GeneratedColumn<String> workspaceId = GeneratedColumn<String>(
    'workspace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workspaces (id)',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
    ),
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ingredients (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityAmountMeta = const VerificationMeta(
    'quantityAmount',
  );
  @override
  late final GeneratedColumn<String> quantityAmount = GeneratedColumn<String>(
    'quantity_amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workspaceId,
    recipeId,
    ingredientId,
    position,
    quantityAmount,
    quantityUnit,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeLinesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workspace_id')) {
      context.handle(
        _workspaceIdMeta,
        workspaceId.isAcceptableOrUnknown(
          data['workspace_id']!,
          _workspaceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workspaceIdMeta);
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('quantity_amount')) {
      context.handle(
        _quantityAmountMeta,
        quantityAmount.isAcceptableOrUnknown(
          data['quantity_amount']!,
          _quantityAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityAmountMeta);
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityUnitMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeLinesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeLinesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workspace_id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredient_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      quantityAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_amount'],
      )!,
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RecipeLinesTableTable createAlias(String alias) {
    return $RecipeLinesTableTable(attachedDatabase, alias);
  }
}

class RecipeLinesTableData extends DataClass
    implements Insertable<RecipeLinesTableData> {
  final String id;
  final String workspaceId;
  final String recipeId;
  final String ingredientId;
  final int position;
  final String quantityAmount;
  final String quantityUnit;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  const RecipeLinesTableData({
    required this.id,
    required this.workspaceId,
    required this.recipeId,
    required this.ingredientId,
    required this.position,
    required this.quantityAmount,
    required this.quantityUnit,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workspace_id'] = Variable<String>(workspaceId);
    map['recipe_id'] = Variable<String>(recipeId);
    map['ingredient_id'] = Variable<String>(ingredientId);
    map['position'] = Variable<int>(position);
    map['quantity_amount'] = Variable<String>(quantityAmount);
    map['quantity_unit'] = Variable<String>(quantityUnit);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  RecipeLinesTableCompanion toCompanion(bool nullToAbsent) {
    return RecipeLinesTableCompanion(
      id: Value(id),
      workspaceId: Value(workspaceId),
      recipeId: Value(recipeId),
      ingredientId: Value(ingredientId),
      position: Value(position),
      quantityAmount: Value(quantityAmount),
      quantityUnit: Value(quantityUnit),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RecipeLinesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeLinesTableData(
      id: serializer.fromJson<String>(json['id']),
      workspaceId: serializer.fromJson<String>(json['workspaceId']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      ingredientId: serializer.fromJson<String>(json['ingredientId']),
      position: serializer.fromJson<int>(json['position']),
      quantityAmount: serializer.fromJson<String>(json['quantityAmount']),
      quantityUnit: serializer.fromJson<String>(json['quantityUnit']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workspaceId': serializer.toJson<String>(workspaceId),
      'recipeId': serializer.toJson<String>(recipeId),
      'ingredientId': serializer.toJson<String>(ingredientId),
      'position': serializer.toJson<int>(position),
      'quantityAmount': serializer.toJson<String>(quantityAmount),
      'quantityUnit': serializer.toJson<String>(quantityUnit),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  RecipeLinesTableData copyWith({
    String? id,
    String? workspaceId,
    String? recipeId,
    String? ingredientId,
    int? position,
    String? quantityAmount,
    String? quantityUnit,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => RecipeLinesTableData(
    id: id ?? this.id,
    workspaceId: workspaceId ?? this.workspaceId,
    recipeId: recipeId ?? this.recipeId,
    ingredientId: ingredientId ?? this.ingredientId,
    position: position ?? this.position,
    quantityAmount: quantityAmount ?? this.quantityAmount,
    quantityUnit: quantityUnit ?? this.quantityUnit,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  RecipeLinesTableData copyWithCompanion(RecipeLinesTableCompanion data) {
    return RecipeLinesTableData(
      id: data.id.present ? data.id.value : this.id,
      workspaceId: data.workspaceId.present
          ? data.workspaceId.value
          : this.workspaceId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      position: data.position.present ? data.position.value : this.position,
      quantityAmount: data.quantityAmount.present
          ? data.quantityAmount.value
          : this.quantityAmount,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLinesTableData(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('recipeId: $recipeId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('position: $position, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    recipeId,
    ingredientId,
    position,
    quantityAmount,
    quantityUnit,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeLinesTableData &&
          other.id == this.id &&
          other.workspaceId == this.workspaceId &&
          other.recipeId == this.recipeId &&
          other.ingredientId == this.ingredientId &&
          other.position == this.position &&
          other.quantityAmount == this.quantityAmount &&
          other.quantityUnit == this.quantityUnit &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RecipeLinesTableCompanion extends UpdateCompanion<RecipeLinesTableData> {
  final Value<String> id;
  final Value<String> workspaceId;
  final Value<String> recipeId;
  final Value<String> ingredientId;
  final Value<int> position;
  final Value<String> quantityAmount;
  final Value<String> quantityUnit;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const RecipeLinesTableCompanion({
    this.id = const Value.absent(),
    this.workspaceId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.position = const Value.absent(),
    this.quantityAmount = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipeLinesTableCompanion.insert({
    required String id,
    required String workspaceId,
    required String recipeId,
    required String ingredientId,
    required int position,
    required String quantityAmount,
    required String quantityUnit,
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workspaceId = Value(workspaceId),
       recipeId = Value(recipeId),
       ingredientId = Value(ingredientId),
       position = Value(position),
       quantityAmount = Value(quantityAmount),
       quantityUnit = Value(quantityUnit),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RecipeLinesTableData> custom({
    Expression<String>? id,
    Expression<String>? workspaceId,
    Expression<String>? recipeId,
    Expression<String>? ingredientId,
    Expression<int>? position,
    Expression<String>? quantityAmount,
    Expression<String>? quantityUnit,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (position != null) 'position': position,
      if (quantityAmount != null) 'quantity_amount': quantityAmount,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipeLinesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? workspaceId,
    Value<String>? recipeId,
    Value<String>? ingredientId,
    Value<int>? position,
    Value<String>? quantityAmount,
    Value<String>? quantityUnit,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RecipeLinesTableCompanion(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      recipeId: recipeId ?? this.recipeId,
      ingredientId: ingredientId ?? this.ingredientId,
      position: position ?? this.position,
      quantityAmount: quantityAmount ?? this.quantityAmount,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workspaceId.present) {
      map['workspace_id'] = Variable<String>(workspaceId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (quantityAmount.present) {
      map['quantity_amount'] = Variable<String>(quantityAmount.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeLinesTableCompanion(')
          ..write('id: $id, ')
          ..write('workspaceId: $workspaceId, ')
          ..write('recipeId: $recipeId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('position: $position, ')
          ..write('quantityAmount: $quantityAmount, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTableTable extends SyncStateTable
    with TableInfo<$SyncStateTableTable, SyncStateTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeWorkspaceIdMeta = const VerificationMeta(
    'activeWorkspaceId',
  );
  @override
  late final GeneratedColumn<String> activeWorkspaceId =
      GeneratedColumn<String>(
        'active_workspace_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastPulledAtMeta = const VerificationMeta(
    'lastPulledAt',
  );
  @override
  late final GeneratedColumn<String> lastPulledAt = GeneratedColumn<String>(
    'last_pulled_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPushedAtMeta = const VerificationMeta(
    'lastPushedAt',
  );
  @override
  late final GeneratedColumn<String> lastPushedAt = GeneratedColumn<String>(
    'last_pushed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    activeWorkspaceId,
    lastPulledAt,
    lastPushedAt,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateTableData> instance, {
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
    if (data.containsKey('active_workspace_id')) {
      context.handle(
        _activeWorkspaceIdMeta,
        activeWorkspaceId.isAcceptableOrUnknown(
          data['active_workspace_id']!,
          _activeWorkspaceIdMeta,
        ),
      );
    }
    if (data.containsKey('last_pulled_at')) {
      context.handle(
        _lastPulledAtMeta,
        lastPulledAt.isAcceptableOrUnknown(
          data['last_pulled_at']!,
          _lastPulledAtMeta,
        ),
      );
    }
    if (data.containsKey('last_pushed_at')) {
      context.handle(
        _lastPushedAtMeta,
        lastPushedAt.isAcceptableOrUnknown(
          data['last_pushed_at']!,
          _lastPushedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateTableData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      activeWorkspaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_workspace_id'],
      ),
      lastPulledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_pulled_at'],
      ),
      lastPushedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_pushed_at'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      ),
    );
  }

  @override
  $SyncStateTableTable createAlias(String alias) {
    return $SyncStateTableTable(attachedDatabase, alias);
  }
}

class SyncStateTableData extends DataClass
    implements Insertable<SyncStateTableData> {
  final String key;
  final String? activeWorkspaceId;
  final String? lastPulledAt;
  final String? lastPushedAt;
  final String? lastSyncedAt;
  const SyncStateTableData({
    required this.key,
    this.activeWorkspaceId,
    this.lastPulledAt,
    this.lastPushedAt,
    this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || activeWorkspaceId != null) {
      map['active_workspace_id'] = Variable<String>(activeWorkspaceId);
    }
    if (!nullToAbsent || lastPulledAt != null) {
      map['last_pulled_at'] = Variable<String>(lastPulledAt);
    }
    if (!nullToAbsent || lastPushedAt != null) {
      map['last_pushed_at'] = Variable<String>(lastPushedAt);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    return map;
  }

  SyncStateTableCompanion toCompanion(bool nullToAbsent) {
    return SyncStateTableCompanion(
      key: Value(key),
      activeWorkspaceId: activeWorkspaceId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeWorkspaceId),
      lastPulledAt: lastPulledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPulledAt),
      lastPushedAt: lastPushedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory SyncStateTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateTableData(
      key: serializer.fromJson<String>(json['key']),
      activeWorkspaceId: serializer.fromJson<String?>(
        json['activeWorkspaceId'],
      ),
      lastPulledAt: serializer.fromJson<String?>(json['lastPulledAt']),
      lastPushedAt: serializer.fromJson<String?>(json['lastPushedAt']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'activeWorkspaceId': serializer.toJson<String?>(activeWorkspaceId),
      'lastPulledAt': serializer.toJson<String?>(lastPulledAt),
      'lastPushedAt': serializer.toJson<String?>(lastPushedAt),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
    };
  }

  SyncStateTableData copyWith({
    String? key,
    Value<String?> activeWorkspaceId = const Value.absent(),
    Value<String?> lastPulledAt = const Value.absent(),
    Value<String?> lastPushedAt = const Value.absent(),
    Value<String?> lastSyncedAt = const Value.absent(),
  }) => SyncStateTableData(
    key: key ?? this.key,
    activeWorkspaceId: activeWorkspaceId.present
        ? activeWorkspaceId.value
        : this.activeWorkspaceId,
    lastPulledAt: lastPulledAt.present ? lastPulledAt.value : this.lastPulledAt,
    lastPushedAt: lastPushedAt.present ? lastPushedAt.value : this.lastPushedAt,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
  );
  SyncStateTableData copyWithCompanion(SyncStateTableCompanion data) {
    return SyncStateTableData(
      key: data.key.present ? data.key.value : this.key,
      activeWorkspaceId: data.activeWorkspaceId.present
          ? data.activeWorkspaceId.value
          : this.activeWorkspaceId,
      lastPulledAt: data.lastPulledAt.present
          ? data.lastPulledAt.value
          : this.lastPulledAt,
      lastPushedAt: data.lastPushedAt.present
          ? data.lastPushedAt.value
          : this.lastPushedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateTableData(')
          ..write('key: $key, ')
          ..write('activeWorkspaceId: $activeWorkspaceId, ')
          ..write('lastPulledAt: $lastPulledAt, ')
          ..write('lastPushedAt: $lastPushedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    key,
    activeWorkspaceId,
    lastPulledAt,
    lastPushedAt,
    lastSyncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateTableData &&
          other.key == this.key &&
          other.activeWorkspaceId == this.activeWorkspaceId &&
          other.lastPulledAt == this.lastPulledAt &&
          other.lastPushedAt == this.lastPushedAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncStateTableCompanion extends UpdateCompanion<SyncStateTableData> {
  final Value<String> key;
  final Value<String?> activeWorkspaceId;
  final Value<String?> lastPulledAt;
  final Value<String?> lastPushedAt;
  final Value<String?> lastSyncedAt;
  final Value<int> rowid;
  const SyncStateTableCompanion({
    this.key = const Value.absent(),
    this.activeWorkspaceId = const Value.absent(),
    this.lastPulledAt = const Value.absent(),
    this.lastPushedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateTableCompanion.insert({
    required String key,
    this.activeWorkspaceId = const Value.absent(),
    this.lastPulledAt = const Value.absent(),
    this.lastPushedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<SyncStateTableData> custom({
    Expression<String>? key,
    Expression<String>? activeWorkspaceId,
    Expression<String>? lastPulledAt,
    Expression<String>? lastPushedAt,
    Expression<String>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (activeWorkspaceId != null) 'active_workspace_id': activeWorkspaceId,
      if (lastPulledAt != null) 'last_pulled_at': lastPulledAt,
      if (lastPushedAt != null) 'last_pushed_at': lastPushedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateTableCompanion copyWith({
    Value<String>? key,
    Value<String?>? activeWorkspaceId,
    Value<String?>? lastPulledAt,
    Value<String?>? lastPushedAt,
    Value<String?>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return SyncStateTableCompanion(
      key: key ?? this.key,
      activeWorkspaceId: activeWorkspaceId ?? this.activeWorkspaceId,
      lastPulledAt: lastPulledAt ?? this.lastPulledAt,
      lastPushedAt: lastPushedAt ?? this.lastPushedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (activeWorkspaceId.present) {
      map['active_workspace_id'] = Variable<String>(activeWorkspaceId.value);
    }
    if (lastPulledAt.present) {
      map['last_pulled_at'] = Variable<String>(lastPulledAt.value);
    }
    if (lastPushedAt.present) {
      map['last_pushed_at'] = Variable<String>(lastPushedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateTableCompanion(')
          ..write('key: $key, ')
          ..write('activeWorkspaceId: $activeWorkspaceId, ')
          ..write('lastPulledAt: $lastPulledAt, ')
          ..write('lastPushedAt: $lastPushedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ScandaglioDatabase extends GeneratedDatabase {
  _$ScandaglioDatabase(QueryExecutor e) : super(e);
  $ScandaglioDatabaseManager get managers => $ScandaglioDatabaseManager(this);
  late final $WorkspacesTableTable workspacesTable = $WorkspacesTableTable(
    this,
  );
  late final $IngredientsTableTable ingredientsTable = $IngredientsTableTable(
    this,
  );
  late final $PurchasesTableTable purchasesTable = $PurchasesTableTable(this);
  late final $PurchaseLinesTableTable purchaseLinesTable =
      $PurchaseLinesTableTable(this);
  late final $RecipesTableTable recipesTable = $RecipesTableTable(this);
  late final $RecipeLinesTableTable recipeLinesTable = $RecipeLinesTableTable(
    this,
  );
  late final $SyncStateTableTable syncStateTable = $SyncStateTableTable(this);
  late final WorkspaceDao workspaceDao = WorkspaceDao(
    this as ScandaglioDatabase,
  );
  late final IngredientDao ingredientDao = IngredientDao(
    this as ScandaglioDatabase,
  );
  late final PurchaseDao purchaseDao = PurchaseDao(this as ScandaglioDatabase);
  late final RecipeDao recipeDao = RecipeDao(this as ScandaglioDatabase);
  late final SyncDao syncDao = SyncDao(this as ScandaglioDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workspacesTable,
    ingredientsTable,
    purchasesTable,
    purchaseLinesTable,
    recipesTable,
    recipeLinesTable,
    syncStateTable,
  ];
}

typedef $$WorkspacesTableTableCreateCompanionBuilder =
    WorkspacesTableCompanion Function({
      required String id,
      required String name,
      required String currency,
      required String vatRate,
      required String targetFoodCost,
      required String defaultQFactor,
      required String costingMethod,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$WorkspacesTableTableUpdateCompanionBuilder =
    WorkspacesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> currency,
      Value<String> vatRate,
      Value<String> targetFoodCost,
      Value<String> defaultQFactor,
      Value<String> costingMethod,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$WorkspacesTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $WorkspacesTableTable,
          WorkspacesTableData
        > {
  $$WorkspacesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$IngredientsTableTable, List<IngredientsTableData>>
  _ingredientsTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.ingredientsTable,
        aliasName: 'workspaces__id__ingredients__workspace_id',
      );

  $$IngredientsTableTableProcessedTableManager get ingredientsTableRefs {
    final manager = $$IngredientsTableTableTableManager(
      $_db,
      $_db.ingredientsTable,
    ).filter((f) => f.workspaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _ingredientsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PurchasesTableTable, List<PurchasesTableData>>
  _purchasesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchasesTable,
        aliasName: 'workspaces__id__purchases__workspace_id',
      );

  $$PurchasesTableTableProcessedTableManager get purchasesTableRefs {
    final manager = $$PurchasesTableTableTableManager(
      $_db,
      $_db.purchasesTable,
    ).filter((f) => f.workspaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_purchasesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PurchaseLinesTableTable,
    List<PurchaseLinesTableData>
  >
  _purchaseLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseLinesTable,
        aliasName: 'workspaces__id__purchase_lines__workspace_id',
      );

  $$PurchaseLinesTableTableProcessedTableManager get purchaseLinesTableRefs {
    final manager = $$PurchaseLinesTableTableTableManager(
      $_db,
      $_db.purchaseLinesTable,
    ).filter((f) => f.workspaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipesTableTable, List<RecipesTableData>>
  _recipesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipesTable,
        aliasName: 'workspaces__id__recipes__workspace_id',
      );

  $$RecipesTableTableProcessedTableManager get recipesTableRefs {
    final manager = $$RecipesTableTableTableManager(
      $_db,
      $_db.recipesTable,
    ).filter((f) => f.workspaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipeLinesTableTable, List<RecipeLinesTableData>>
  _recipeLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipeLinesTable,
        aliasName: 'workspaces__id__recipe_lines__workspace_id',
      );

  $$RecipeLinesTableTableProcessedTableManager get recipeLinesTableRefs {
    final manager = $$RecipeLinesTableTableTableManager(
      $_db,
      $_db.recipeLinesTable,
    ).filter((f) => f.workspaceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recipeLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkspacesTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $WorkspacesTableTable> {
  $$WorkspacesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetFoodCost => $composableBuilder(
    column: $table.targetFoodCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultQFactor => $composableBuilder(
    column: $table.defaultQFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ingredientsTableRefs(
    Expression<bool> Function($$IngredientsTableTableFilterComposer f) f,
  ) {
    final $$IngredientsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableFilterComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> purchasesTableRefs(
    Expression<bool> Function($$PurchasesTableTableFilterComposer f) f,
  ) {
    final $$PurchasesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> purchaseLinesTableRefs(
    Expression<bool> Function($$PurchaseLinesTableTableFilterComposer f) f,
  ) {
    final $$PurchaseLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseLinesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchaseLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipesTableRefs(
    Expression<bool> Function($$RecipesTableTableFilterComposer f) f,
  ) {
    final $$RecipesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableTableFilterComposer(
            $db: $db,
            $table: $db.recipesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipeLinesTableRefs(
    Expression<bool> Function($$RecipeLinesTableTableFilterComposer f) f,
  ) {
    final $$RecipeLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkspacesTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $WorkspacesTableTable> {
  $$WorkspacesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetFoodCost => $composableBuilder(
    column: $table.targetFoodCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultQFactor => $composableBuilder(
    column: $table.defaultQFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkspacesTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $WorkspacesTableTable> {
  $$WorkspacesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get vatRate =>
      $composableBuilder(column: $table.vatRate, builder: (column) => column);

  GeneratedColumn<String> get targetFoodCost => $composableBuilder(
    column: $table.targetFoodCost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultQFactor => $composableBuilder(
    column: $table.defaultQFactor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> ingredientsTableRefs<T extends Object>(
    Expression<T> Function($$IngredientsTableTableAnnotationComposer a) f,
  ) {
    final $$IngredientsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> purchasesTableRefs<T extends Object>(
    Expression<T> Function($$PurchasesTableTableAnnotationComposer a) f,
  ) {
    final $$PurchasesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> purchaseLinesTableRefs<T extends Object>(
    Expression<T> Function($$PurchaseLinesTableTableAnnotationComposer a) f,
  ) {
    final $$PurchaseLinesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.purchaseLinesTable,
          getReferencedColumn: (t) => t.workspaceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PurchaseLinesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.purchaseLinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> recipesTableRefs<T extends Object>(
    Expression<T> Function($$RecipesTableTableAnnotationComposer a) f,
  ) {
    final $$RecipesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recipeLinesTableRefs<T extends Object>(
    Expression<T> Function($$RecipeLinesTableTableAnnotationComposer a) f,
  ) {
    final $$RecipeLinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.workspaceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkspacesTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $WorkspacesTableTable,
          WorkspacesTableData,
          $$WorkspacesTableTableFilterComposer,
          $$WorkspacesTableTableOrderingComposer,
          $$WorkspacesTableTableAnnotationComposer,
          $$WorkspacesTableTableCreateCompanionBuilder,
          $$WorkspacesTableTableUpdateCompanionBuilder,
          (WorkspacesTableData, $$WorkspacesTableTableReferences),
          WorkspacesTableData,
          PrefetchHooks Function({
            bool ingredientsTableRefs,
            bool purchasesTableRefs,
            bool purchaseLinesTableRefs,
            bool recipesTableRefs,
            bool recipeLinesTableRefs,
          })
        > {
  $$WorkspacesTableTableTableManager(
    _$ScandaglioDatabase db,
    $WorkspacesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkspacesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkspacesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkspacesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> vatRate = const Value.absent(),
                Value<String> targetFoodCost = const Value.absent(),
                Value<String> defaultQFactor = const Value.absent(),
                Value<String> costingMethod = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkspacesTableCompanion(
                id: id,
                name: name,
                currency: currency,
                vatRate: vatRate,
                targetFoodCost: targetFoodCost,
                defaultQFactor: defaultQFactor,
                costingMethod: costingMethod,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String currency,
                required String vatRate,
                required String targetFoodCost,
                required String defaultQFactor,
                required String costingMethod,
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkspacesTableCompanion.insert(
                id: id,
                name: name,
                currency: currency,
                vatRate: vatRate,
                targetFoodCost: targetFoodCost,
                defaultQFactor: defaultQFactor,
                costingMethod: costingMethod,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkspacesTableTable, WorkspacesTableData>(
                    table,
                  ),
                  $$WorkspacesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ingredientsTableRefs = false,
                purchasesTableRefs = false,
                purchaseLinesTableRefs = false,
                recipesTableRefs = false,
                recipeLinesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ingredientsTableRefs) db.ingredientsTable,
                    if (purchasesTableRefs) db.purchasesTable,
                    if (purchaseLinesTableRefs) db.purchaseLinesTable,
                    if (recipesTableRefs) db.recipesTable,
                    if (recipeLinesTableRefs) db.recipeLinesTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ingredientsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkspacesTableData,
                          $WorkspacesTableTable,
                          IngredientsTableData,
                          $IngredientsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkspacesTableTableReferences
                              ._ingredientsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkspacesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).ingredientsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (purchasesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkspacesTableData,
                          $WorkspacesTableTable,
                          PurchasesTableData,
                          $PurchasesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkspacesTableTableReferences
                              ._purchasesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkspacesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).purchasesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (purchaseLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkspacesTableData,
                          $WorkspacesTableTable,
                          PurchaseLinesTableData,
                          $PurchaseLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkspacesTableTableReferences
                              ._purchaseLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkspacesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recipesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkspacesTableData,
                          $WorkspacesTableTable,
                          RecipesTableData,
                          $RecipesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkspacesTableTableReferences
                              ._recipesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkspacesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).recipesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                      if (recipeLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkspacesTableData,
                          $WorkspacesTableTable,
                          RecipeLinesTableData,
                          $RecipeLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkspacesTableTableReferences
                              ._recipeLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkspacesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workspace_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkspacesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $WorkspacesTableTable,
      WorkspacesTableData,
      $$WorkspacesTableTableFilterComposer,
      $$WorkspacesTableTableOrderingComposer,
      $$WorkspacesTableTableAnnotationComposer,
      $$WorkspacesTableTableCreateCompanionBuilder,
      $$WorkspacesTableTableUpdateCompanionBuilder,
      (WorkspacesTableData, $$WorkspacesTableTableReferences),
      WorkspacesTableData,
      PrefetchHooks Function({
        bool ingredientsTableRefs,
        bool purchasesTableRefs,
        bool purchaseLinesTableRefs,
        bool recipesTableRefs,
        bool recipeLinesTableRefs,
      })
    >;
typedef $$IngredientsTableTableCreateCompanionBuilder =
    IngredientsTableCompanion Function({
      required String id,
      required String workspaceId,
      required String name,
      Value<String> category,
      required String dimension,
      required String yieldFraction,
      Value<String?> defaultUnitCostAmount,
      Value<String?> defaultUnitCostCurrency,
      Value<String?> densityGPerMl,
      Value<String?> gramsPerPiece,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$IngredientsTableTableUpdateCompanionBuilder =
    IngredientsTableCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> name,
      Value<String> category,
      Value<String> dimension,
      Value<String> yieldFraction,
      Value<String?> defaultUnitCostAmount,
      Value<String?> defaultUnitCostCurrency,
      Value<String?> densityGPerMl,
      Value<String?> gramsPerPiece,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$IngredientsTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $IngredientsTableTable,
          IngredientsTableData
        > {
  $$IngredientsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkspacesTableTable _workspaceIdTable(_$ScandaglioDatabase db) => db
      .workspacesTable
      .createAlias('ingredients__workspace_id__workspaces__id');

  $$WorkspacesTableTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$WorkspacesTableTableTableManager(
      $_db,
      $_db.workspacesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PurchaseLinesTableTable,
    List<PurchaseLinesTableData>
  >
  _purchaseLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseLinesTable,
        aliasName: 'ingredients__id__purchase_lines__ingredient_id',
      );

  $$PurchaseLinesTableTableProcessedTableManager get purchaseLinesTableRefs {
    final manager = $$PurchaseLinesTableTableTableManager(
      $_db,
      $_db.purchaseLinesTable,
    ).filter((f) => f.ingredientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipeLinesTableTable, List<RecipeLinesTableData>>
  _recipeLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipeLinesTable,
        aliasName: 'ingredients__id__recipe_lines__ingredient_id',
      );

  $$RecipeLinesTableTableProcessedTableManager get recipeLinesTableRefs {
    final manager = $$RecipeLinesTableTableTableManager(
      $_db,
      $_db.recipeLinesTable,
    ).filter((f) => f.ingredientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recipeLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IngredientsTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $IngredientsTableTable> {
  $$IngredientsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yieldFraction => $composableBuilder(
    column: $table.yieldFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultUnitCostAmount => $composableBuilder(
    column: $table.defaultUnitCostAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultUnitCostCurrency => $composableBuilder(
    column: $table.defaultUnitCostCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gramsPerPiece => $composableBuilder(
    column: $table.gramsPerPiece,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkspacesTableTableFilterComposer get workspaceId {
    final $$WorkspacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableFilterComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> purchaseLinesTableRefs(
    Expression<bool> Function($$PurchaseLinesTableTableFilterComposer f) f,
  ) {
    final $$PurchaseLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseLinesTable,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchaseLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipeLinesTableRefs(
    Expression<bool> Function($$RecipeLinesTableTableFilterComposer f) f,
  ) {
    final $$RecipeLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientsTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $IngredientsTableTable> {
  $$IngredientsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yieldFraction => $composableBuilder(
    column: $table.yieldFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnitCostAmount => $composableBuilder(
    column: $table.defaultUnitCostAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnitCostCurrency => $composableBuilder(
    column: $table.defaultUnitCostCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gramsPerPiece => $composableBuilder(
    column: $table.gramsPerPiece,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkspacesTableTableOrderingComposer get workspaceId {
    final $$WorkspacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IngredientsTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $IngredientsTableTable> {
  $$IngredientsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get dimension =>
      $composableBuilder(column: $table.dimension, builder: (column) => column);

  GeneratedColumn<String> get yieldFraction => $composableBuilder(
    column: $table.yieldFraction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultUnitCostAmount => $composableBuilder(
    column: $table.defaultUnitCostAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultUnitCostCurrency => $composableBuilder(
    column: $table.defaultUnitCostCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gramsPerPiece => $composableBuilder(
    column: $table.gramsPerPiece,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkspacesTableTableAnnotationComposer get workspaceId {
    final $$WorkspacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> purchaseLinesTableRefs<T extends Object>(
    Expression<T> Function($$PurchaseLinesTableTableAnnotationComposer a) f,
  ) {
    final $$PurchaseLinesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.purchaseLinesTable,
          getReferencedColumn: (t) => t.ingredientId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PurchaseLinesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.purchaseLinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> recipeLinesTableRefs<T extends Object>(
    Expression<T> Function($$RecipeLinesTableTableAnnotationComposer a) f,
  ) {
    final $$RecipeLinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.ingredientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IngredientsTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $IngredientsTableTable,
          IngredientsTableData,
          $$IngredientsTableTableFilterComposer,
          $$IngredientsTableTableOrderingComposer,
          $$IngredientsTableTableAnnotationComposer,
          $$IngredientsTableTableCreateCompanionBuilder,
          $$IngredientsTableTableUpdateCompanionBuilder,
          (IngredientsTableData, $$IngredientsTableTableReferences),
          IngredientsTableData,
          PrefetchHooks Function({
            bool workspaceId,
            bool purchaseLinesTableRefs,
            bool recipeLinesTableRefs,
          })
        > {
  $$IngredientsTableTableTableManager(
    _$ScandaglioDatabase db,
    $IngredientsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IngredientsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IngredientsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IngredientsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> dimension = const Value.absent(),
                Value<String> yieldFraction = const Value.absent(),
                Value<String?> defaultUnitCostAmount = const Value.absent(),
                Value<String?> defaultUnitCostCurrency = const Value.absent(),
                Value<String?> densityGPerMl = const Value.absent(),
                Value<String?> gramsPerPiece = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsTableCompanion(
                id: id,
                workspaceId: workspaceId,
                name: name,
                category: category,
                dimension: dimension,
                yieldFraction: yieldFraction,
                defaultUnitCostAmount: defaultUnitCostAmount,
                defaultUnitCostCurrency: defaultUnitCostCurrency,
                densityGPerMl: densityGPerMl,
                gramsPerPiece: gramsPerPiece,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String name,
                Value<String> category = const Value.absent(),
                required String dimension,
                required String yieldFraction,
                Value<String?> defaultUnitCostAmount = const Value.absent(),
                Value<String?> defaultUnitCostCurrency = const Value.absent(),
                Value<String?> densityGPerMl = const Value.absent(),
                Value<String?> gramsPerPiece = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsTableCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                name: name,
                category: category,
                dimension: dimension,
                yieldFraction: yieldFraction,
                defaultUnitCostAmount: defaultUnitCostAmount,
                defaultUnitCostCurrency: defaultUnitCostCurrency,
                densityGPerMl: densityGPerMl,
                gramsPerPiece: gramsPerPiece,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IngredientsTableTable, IngredientsTableData>(
                    table,
                  ),
                  $$IngredientsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                workspaceId = false,
                purchaseLinesTableRefs = false,
                recipeLinesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (purchaseLinesTableRefs) db.purchaseLinesTable,
                    if (recipeLinesTableRefs) db.recipeLinesTable,
                  ],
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
                        if (workspaceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workspaceId,
                                    referencedTable:
                                        $$IngredientsTableTableReferences
                                            ._workspaceIdTable(db),
                                    referencedColumn:
                                        $$IngredientsTableTableReferences
                                            ._workspaceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (purchaseLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          IngredientsTableData,
                          $IngredientsTableTable,
                          PurchaseLinesTableData,
                          $PurchaseLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientsTableTableReferences
                              ._purchaseLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ingredient_id',
                          typedResults: items,
                        ),
                      if (recipeLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          IngredientsTableData,
                          $IngredientsTableTable,
                          RecipeLinesTableData,
                          $RecipeLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$IngredientsTableTableReferences
                              ._recipeLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$IngredientsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ingredient_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$IngredientsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $IngredientsTableTable,
      IngredientsTableData,
      $$IngredientsTableTableFilterComposer,
      $$IngredientsTableTableOrderingComposer,
      $$IngredientsTableTableAnnotationComposer,
      $$IngredientsTableTableCreateCompanionBuilder,
      $$IngredientsTableTableUpdateCompanionBuilder,
      (IngredientsTableData, $$IngredientsTableTableReferences),
      IngredientsTableData,
      PrefetchHooks Function({
        bool workspaceId,
        bool purchaseLinesTableRefs,
        bool recipeLinesTableRefs,
      })
    >;
typedef $$PurchasesTableTableCreateCompanionBuilder =
    PurchasesTableCompanion Function({
      required String id,
      required String workspaceId,
      required String purchasedAt,
      required String currency,
      Value<String> supplier,
      Value<String> note,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$PurchasesTableTableUpdateCompanionBuilder =
    PurchasesTableCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> purchasedAt,
      Value<String> currency,
      Value<String> supplier,
      Value<String> note,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$PurchasesTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $PurchasesTableTable,
          PurchasesTableData
        > {
  $$PurchasesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkspacesTableTable _workspaceIdTable(_$ScandaglioDatabase db) =>
      db.workspacesTable.createAlias('purchases__workspace_id__workspaces__id');

  $$WorkspacesTableTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$WorkspacesTableTableTableManager(
      $_db,
      $_db.workspacesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PurchaseLinesTableTable,
    List<PurchaseLinesTableData>
  >
  _purchaseLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseLinesTable,
        aliasName: 'purchases__id__purchase_lines__purchase_id',
      );

  $$PurchaseLinesTableTableProcessedTableManager get purchaseLinesTableRefs {
    final manager = $$PurchaseLinesTableTableTableManager(
      $_db,
      $_db.purchaseLinesTable,
    ).filter((f) => f.purchaseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _purchaseLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchasesTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkspacesTableTableFilterComposer get workspaceId {
    final $$WorkspacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableFilterComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> purchaseLinesTableRefs(
    Expression<bool> Function($$PurchaseLinesTableTableFilterComposer f) f,
  ) {
    final $$PurchaseLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseLinesTable,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchaseLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkspacesTableTableOrderingComposer get workspaceId {
    final $$WorkspacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchasesTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $PurchasesTableTable> {
  $$PurchasesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkspacesTableTableAnnotationComposer get workspaceId {
    final $$WorkspacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> purchaseLinesTableRefs<T extends Object>(
    Expression<T> Function($$PurchaseLinesTableTableAnnotationComposer a) f,
  ) {
    final $$PurchaseLinesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.purchaseLinesTable,
          getReferencedColumn: (t) => t.purchaseId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PurchaseLinesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.purchaseLinesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PurchasesTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $PurchasesTableTable,
          PurchasesTableData,
          $$PurchasesTableTableFilterComposer,
          $$PurchasesTableTableOrderingComposer,
          $$PurchasesTableTableAnnotationComposer,
          $$PurchasesTableTableCreateCompanionBuilder,
          $$PurchasesTableTableUpdateCompanionBuilder,
          (PurchasesTableData, $$PurchasesTableTableReferences),
          PurchasesTableData,
          PrefetchHooks Function({
            bool workspaceId,
            bool purchaseLinesTableRefs,
          })
        > {
  $$PurchasesTableTableTableManager(
    _$ScandaglioDatabase db,
    $PurchasesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> purchasedAt = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> supplier = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesTableCompanion(
                id: id,
                workspaceId: workspaceId,
                purchasedAt: purchasedAt,
                currency: currency,
                supplier: supplier,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String purchasedAt,
                required String currency,
                Value<String> supplier = const Value.absent(),
                Value<String> note = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesTableCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                purchasedAt: purchasedAt,
                currency: currency,
                supplier: supplier,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTableTable, PurchasesTableData>(table),
                  $$PurchasesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workspaceId = false, purchaseLinesTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (purchaseLinesTableRefs) db.purchaseLinesTable,
                  ],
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
                        if (workspaceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workspaceId,
                                    referencedTable:
                                        $$PurchasesTableTableReferences
                                            ._workspaceIdTable(db),
                                    referencedColumn:
                                        $$PurchasesTableTableReferences
                                            ._workspaceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (purchaseLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PurchasesTableData,
                          $PurchasesTableTable,
                          PurchaseLinesTableData,
                          $PurchaseLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PurchasesTableTableReferences
                              ._purchaseLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PurchasesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).purchaseLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'purchase_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PurchasesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $PurchasesTableTable,
      PurchasesTableData,
      $$PurchasesTableTableFilterComposer,
      $$PurchasesTableTableOrderingComposer,
      $$PurchasesTableTableAnnotationComposer,
      $$PurchasesTableTableCreateCompanionBuilder,
      $$PurchasesTableTableUpdateCompanionBuilder,
      (PurchasesTableData, $$PurchasesTableTableReferences),
      PurchasesTableData,
      PrefetchHooks Function({bool workspaceId, bool purchaseLinesTableRefs})
    >;
typedef $$PurchaseLinesTableTableCreateCompanionBuilder =
    PurchaseLinesTableCompanion Function({
      required String id,
      required String workspaceId,
      required String purchaseId,
      required String ingredientId,
      required int position,
      required String packCount,
      required String packSizeAmount,
      required String packSizeUnit,
      required String totalPriceAmount,
      required String currency,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$PurchaseLinesTableTableUpdateCompanionBuilder =
    PurchaseLinesTableCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> purchaseId,
      Value<String> ingredientId,
      Value<int> position,
      Value<String> packCount,
      Value<String> packSizeAmount,
      Value<String> packSizeUnit,
      Value<String> totalPriceAmount,
      Value<String> currency,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$PurchaseLinesTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $PurchaseLinesTableTable,
          PurchaseLinesTableData
        > {
  $$PurchaseLinesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkspacesTableTable _workspaceIdTable(_$ScandaglioDatabase db) => db
      .workspacesTable
      .createAlias('purchase_lines__workspace_id__workspaces__id');

  $$WorkspacesTableTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$WorkspacesTableTableTableManager(
      $_db,
      $_db.workspacesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PurchasesTableTable _purchaseIdTable(_$ScandaglioDatabase db) => db
      .purchasesTable
      .createAlias('purchase_lines__purchase_id__purchases__id');

  $$PurchasesTableTableProcessedTableManager get purchaseId {
    final $_column = $_itemColumn<String>('purchase_id')!;

    final manager = $$PurchasesTableTableTableManager(
      $_db,
      $_db.purchasesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IngredientsTableTable _ingredientIdTable(_$ScandaglioDatabase db) =>
      db.ingredientsTable.createAlias(
        'purchase_lines__ingredient_id__ingredients__id',
      );

  $$IngredientsTableTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<String>('ingredient_id')!;

    final manager = $$IngredientsTableTableTableManager(
      $_db,
      $_db.ingredientsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PurchaseLinesTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $PurchaseLinesTableTable> {
  $$PurchaseLinesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packCount => $composableBuilder(
    column: $table.packCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packSizeAmount => $composableBuilder(
    column: $table.packSizeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packSizeUnit => $composableBuilder(
    column: $table.packSizeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalPriceAmount => $composableBuilder(
    column: $table.totalPriceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkspacesTableTableFilterComposer get workspaceId {
    final $$WorkspacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableFilterComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchasesTableTableFilterComposer get purchaseId {
    final $$PurchasesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableFilterComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableFilterComposer get ingredientId {
    final $$IngredientsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableFilterComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $PurchaseLinesTableTable> {
  $$PurchaseLinesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packCount => $composableBuilder(
    column: $table.packCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packSizeAmount => $composableBuilder(
    column: $table.packSizeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packSizeUnit => $composableBuilder(
    column: $table.packSizeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalPriceAmount => $composableBuilder(
    column: $table.totalPriceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkspacesTableTableOrderingComposer get workspaceId {
    final $$WorkspacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchasesTableTableOrderingComposer get purchaseId {
    final $$PurchasesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableOrderingComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableOrderingComposer get ingredientId {
    final $$IngredientsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $PurchaseLinesTableTable> {
  $$PurchaseLinesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get packCount =>
      $composableBuilder(column: $table.packCount, builder: (column) => column);

  GeneratedColumn<String> get packSizeAmount => $composableBuilder(
    column: $table.packSizeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packSizeUnit => $composableBuilder(
    column: $table.packSizeUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totalPriceAmount => $composableBuilder(
    column: $table.totalPriceAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkspacesTableTableAnnotationComposer get workspaceId {
    final $$WorkspacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PurchasesTableTableAnnotationComposer get purchaseId {
    final $$PurchasesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchasesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.purchasesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableAnnotationComposer get ingredientId {
    final $$IngredientsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $PurchaseLinesTableTable,
          PurchaseLinesTableData,
          $$PurchaseLinesTableTableFilterComposer,
          $$PurchaseLinesTableTableOrderingComposer,
          $$PurchaseLinesTableTableAnnotationComposer,
          $$PurchaseLinesTableTableCreateCompanionBuilder,
          $$PurchaseLinesTableTableUpdateCompanionBuilder,
          (PurchaseLinesTableData, $$PurchaseLinesTableTableReferences),
          PurchaseLinesTableData,
          PrefetchHooks Function({
            bool workspaceId,
            bool purchaseId,
            bool ingredientId,
          })
        > {
  $$PurchaseLinesTableTableTableManager(
    _$ScandaglioDatabase db,
    $PurchaseLinesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseLinesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseLinesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseLinesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> purchaseId = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> packCount = const Value.absent(),
                Value<String> packSizeAmount = const Value.absent(),
                Value<String> packSizeUnit = const Value.absent(),
                Value<String> totalPriceAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesTableCompanion(
                id: id,
                workspaceId: workspaceId,
                purchaseId: purchaseId,
                ingredientId: ingredientId,
                position: position,
                packCount: packCount,
                packSizeAmount: packSizeAmount,
                packSizeUnit: packSizeUnit,
                totalPriceAmount: totalPriceAmount,
                currency: currency,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String purchaseId,
                required String ingredientId,
                required int position,
                required String packCount,
                required String packSizeAmount,
                required String packSizeUnit,
                required String totalPriceAmount,
                required String currency,
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesTableCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                purchaseId: purchaseId,
                ingredientId: ingredientId,
                position: position,
                packCount: packCount,
                packSizeAmount: packSizeAmount,
                packSizeUnit: packSizeUnit,
                totalPriceAmount: totalPriceAmount,
                currency: currency,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseLinesTableTable, PurchaseLinesTableData>(
                    table,
                  ),
                  $$PurchaseLinesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                workspaceId = false,
                purchaseId = false,
                ingredientId = false,
              }) {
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
                        if (workspaceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workspaceId,
                                    referencedTable:
                                        $$PurchaseLinesTableTableReferences
                                            ._workspaceIdTable(db),
                                    referencedColumn:
                                        $$PurchaseLinesTableTableReferences
                                            ._workspaceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (purchaseId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.purchaseId,
                                    referencedTable:
                                        $$PurchaseLinesTableTableReferences
                                            ._purchaseIdTable(db),
                                    referencedColumn:
                                        $$PurchaseLinesTableTableReferences
                                            ._purchaseIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (ingredientId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.ingredientId,
                                    referencedTable:
                                        $$PurchaseLinesTableTableReferences
                                            ._ingredientIdTable(db),
                                    referencedColumn:
                                        $$PurchaseLinesTableTableReferences
                                            ._ingredientIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$PurchaseLinesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $PurchaseLinesTableTable,
      PurchaseLinesTableData,
      $$PurchaseLinesTableTableFilterComposer,
      $$PurchaseLinesTableTableOrderingComposer,
      $$PurchaseLinesTableTableAnnotationComposer,
      $$PurchaseLinesTableTableCreateCompanionBuilder,
      $$PurchaseLinesTableTableUpdateCompanionBuilder,
      (PurchaseLinesTableData, $$PurchaseLinesTableTableReferences),
      PurchaseLinesTableData,
      PrefetchHooks Function({
        bool workspaceId,
        bool purchaseId,
        bool ingredientId,
      })
    >;
typedef $$RecipesTableTableCreateCompanionBuilder =
    RecipesTableCompanion Function({
      required String id,
      required String workspaceId,
      required String name,
      required String portions,
      Value<String?> qFactorFraction,
      Value<String?> targetFoodCostFraction,
      Value<String?> menuPriceAmount,
      Value<String?> menuPriceCurrency,
      Value<String> notes,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$RecipesTableTableUpdateCompanionBuilder =
    RecipesTableCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> name,
      Value<String> portions,
      Value<String?> qFactorFraction,
      Value<String?> targetFoodCostFraction,
      Value<String?> menuPriceAmount,
      Value<String?> menuPriceCurrency,
      Value<String> notes,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$RecipesTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $RecipesTableTable,
          RecipesTableData
        > {
  $$RecipesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkspacesTableTable _workspaceIdTable(_$ScandaglioDatabase db) =>
      db.workspacesTable.createAlias('recipes__workspace_id__workspaces__id');

  $$WorkspacesTableTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$WorkspacesTableTableTableManager(
      $_db,
      $_db.workspacesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecipeLinesTableTable, List<RecipeLinesTableData>>
  _recipeLinesTableRefsTable(_$ScandaglioDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recipeLinesTable,
        aliasName: 'recipes__id__recipe_lines__recipe_id',
      );

  $$RecipeLinesTableTableProcessedTableManager get recipeLinesTableRefs {
    final manager = $$RecipeLinesTableTableTableManager(
      $_db,
      $_db.recipeLinesTable,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recipeLinesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecipesTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $RecipesTableTable> {
  $$RecipesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portions => $composableBuilder(
    column: $table.portions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qFactorFraction => $composableBuilder(
    column: $table.qFactorFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetFoodCostFraction => $composableBuilder(
    column: $table.targetFoodCostFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get menuPriceAmount => $composableBuilder(
    column: $table.menuPriceAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get menuPriceCurrency => $composableBuilder(
    column: $table.menuPriceCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkspacesTableTableFilterComposer get workspaceId {
    final $$WorkspacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableFilterComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recipeLinesTableRefs(
    Expression<bool> Function($$RecipeLinesTableTableFilterComposer f) f,
  ) {
    final $$RecipeLinesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableFilterComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipesTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $RecipesTableTable> {
  $$RecipesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portions => $composableBuilder(
    column: $table.portions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qFactorFraction => $composableBuilder(
    column: $table.qFactorFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetFoodCostFraction => $composableBuilder(
    column: $table.targetFoodCostFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get menuPriceAmount => $composableBuilder(
    column: $table.menuPriceAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get menuPriceCurrency => $composableBuilder(
    column: $table.menuPriceCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkspacesTableTableOrderingComposer get workspaceId {
    final $$WorkspacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $RecipesTableTable> {
  $$RecipesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get portions =>
      $composableBuilder(column: $table.portions, builder: (column) => column);

  GeneratedColumn<String> get qFactorFraction => $composableBuilder(
    column: $table.qFactorFraction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetFoodCostFraction => $composableBuilder(
    column: $table.targetFoodCostFraction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get menuPriceAmount => $composableBuilder(
    column: $table.menuPriceAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get menuPriceCurrency => $composableBuilder(
    column: $table.menuPriceCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkspacesTableTableAnnotationComposer get workspaceId {
    final $$WorkspacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recipeLinesTableRefs<T extends Object>(
    Expression<T> Function($$RecipeLinesTableTableAnnotationComposer a) f,
  ) {
    final $$RecipeLinesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeLinesTable,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeLinesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeLinesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipesTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $RecipesTableTable,
          RecipesTableData,
          $$RecipesTableTableFilterComposer,
          $$RecipesTableTableOrderingComposer,
          $$RecipesTableTableAnnotationComposer,
          $$RecipesTableTableCreateCompanionBuilder,
          $$RecipesTableTableUpdateCompanionBuilder,
          (RecipesTableData, $$RecipesTableTableReferences),
          RecipesTableData,
          PrefetchHooks Function({bool workspaceId, bool recipeLinesTableRefs})
        > {
  $$RecipesTableTableTableManager(
    _$ScandaglioDatabase db,
    $RecipesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> portions = const Value.absent(),
                Value<String?> qFactorFraction = const Value.absent(),
                Value<String?> targetFoodCostFraction = const Value.absent(),
                Value<String?> menuPriceAmount = const Value.absent(),
                Value<String?> menuPriceCurrency = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesTableCompanion(
                id: id,
                workspaceId: workspaceId,
                name: name,
                portions: portions,
                qFactorFraction: qFactorFraction,
                targetFoodCostFraction: targetFoodCostFraction,
                menuPriceAmount: menuPriceAmount,
                menuPriceCurrency: menuPriceCurrency,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String name,
                required String portions,
                Value<String?> qFactorFraction = const Value.absent(),
                Value<String?> targetFoodCostFraction = const Value.absent(),
                Value<String?> menuPriceAmount = const Value.absent(),
                Value<String?> menuPriceCurrency = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesTableCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                name: name,
                portions: portions,
                qFactorFraction: qFactorFraction,
                targetFoodCostFraction: targetFoodCostFraction,
                menuPriceAmount: menuPriceAmount,
                menuPriceCurrency: menuPriceCurrency,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTableTable, RecipesTableData>(table),
                  $$RecipesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workspaceId = false, recipeLinesTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recipeLinesTableRefs) db.recipeLinesTable,
                  ],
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
                        if (workspaceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workspaceId,
                                    referencedTable:
                                        $$RecipesTableTableReferences
                                            ._workspaceIdTable(db),
                                    referencedColumn:
                                        $$RecipesTableTableReferences
                                            ._workspaceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recipeLinesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          RecipesTableData,
                          $RecipesTableTable,
                          RecipeLinesTableData,
                          $RecipeLinesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableTableReferences
                              ._recipeLinesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeLinesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecipesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $RecipesTableTable,
      RecipesTableData,
      $$RecipesTableTableFilterComposer,
      $$RecipesTableTableOrderingComposer,
      $$RecipesTableTableAnnotationComposer,
      $$RecipesTableTableCreateCompanionBuilder,
      $$RecipesTableTableUpdateCompanionBuilder,
      (RecipesTableData, $$RecipesTableTableReferences),
      RecipesTableData,
      PrefetchHooks Function({bool workspaceId, bool recipeLinesTableRefs})
    >;
typedef $$RecipeLinesTableTableCreateCompanionBuilder =
    RecipeLinesTableCompanion Function({
      required String id,
      required String workspaceId,
      required String recipeId,
      required String ingredientId,
      required int position,
      required String quantityAmount,
      required String quantityUnit,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$RecipeLinesTableTableUpdateCompanionBuilder =
    RecipeLinesTableCompanion Function({
      Value<String> id,
      Value<String> workspaceId,
      Value<String> recipeId,
      Value<String> ingredientId,
      Value<int> position,
      Value<String> quantityAmount,
      Value<String> quantityUnit,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$RecipeLinesTableTableReferences
    extends
        BaseReferences<
          _$ScandaglioDatabase,
          $RecipeLinesTableTable,
          RecipeLinesTableData
        > {
  $$RecipeLinesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkspacesTableTable _workspaceIdTable(_$ScandaglioDatabase db) => db
      .workspacesTable
      .createAlias('recipe_lines__workspace_id__workspaces__id');

  $$WorkspacesTableTableProcessedTableManager get workspaceId {
    final $_column = $_itemColumn<String>('workspace_id')!;

    final manager = $$WorkspacesTableTableTableManager(
      $_db,
      $_db.workspacesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workspaceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecipesTableTable _recipeIdTable(_$ScandaglioDatabase db) =>
      db.recipesTable.createAlias('recipe_lines__recipe_id__recipes__id');

  $$RecipesTableTableProcessedTableManager get recipeId {
    final $_column = $_itemColumn<String>('recipe_id')!;

    final manager = $$RecipesTableTableTableManager(
      $_db,
      $_db.recipesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IngredientsTableTable _ingredientIdTable(_$ScandaglioDatabase db) =>
      db.ingredientsTable.createAlias(
        'recipe_lines__ingredient_id__ingredients__id',
      );

  $$IngredientsTableTableProcessedTableManager get ingredientId {
    final $_column = $_itemColumn<String>('ingredient_id')!;

    final manager = $$IngredientsTableTableTableManager(
      $_db,
      $_db.ingredientsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ingredientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipeLinesTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $RecipeLinesTableTable> {
  $$RecipeLinesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkspacesTableTableFilterComposer get workspaceId {
    final $$WorkspacesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableFilterComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableTableFilterComposer get recipeId {
    final $$RecipesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableTableFilterComposer(
            $db: $db,
            $table: $db.recipesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableFilterComposer get ingredientId {
    final $$IngredientsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableFilterComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $RecipeLinesTableTable> {
  $$RecipeLinesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkspacesTableTableOrderingComposer get workspaceId {
    final $$WorkspacesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableOrderingComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableTableOrderingComposer get recipeId {
    final $$RecipesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableTableOrderingComposer(
            $db: $db,
            $table: $db.recipesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableOrderingComposer get ingredientId {
    final $$IngredientsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableOrderingComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $RecipeLinesTableTable> {
  $$RecipeLinesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get quantityAmount => $composableBuilder(
    column: $table.quantityAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkspacesTableTableAnnotationComposer get workspaceId {
    final $$WorkspacesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workspaceId,
      referencedTable: $db.workspacesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkspacesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workspacesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableTableAnnotationComposer get recipeId {
    final $$RecipesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.recipesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IngredientsTableTableAnnotationComposer get ingredientId {
    final $$IngredientsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ingredientId,
      referencedTable: $db.ingredientsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IngredientsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ingredientsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeLinesTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $RecipeLinesTableTable,
          RecipeLinesTableData,
          $$RecipeLinesTableTableFilterComposer,
          $$RecipeLinesTableTableOrderingComposer,
          $$RecipeLinesTableTableAnnotationComposer,
          $$RecipeLinesTableTableCreateCompanionBuilder,
          $$RecipeLinesTableTableUpdateCompanionBuilder,
          (RecipeLinesTableData, $$RecipeLinesTableTableReferences),
          RecipeLinesTableData,
          PrefetchHooks Function({
            bool workspaceId,
            bool recipeId,
            bool ingredientId,
          })
        > {
  $$RecipeLinesTableTableTableManager(
    _$ScandaglioDatabase db,
    $RecipeLinesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeLinesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeLinesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeLinesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workspaceId = const Value.absent(),
                Value<String> recipeId = const Value.absent(),
                Value<String> ingredientId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> quantityAmount = const Value.absent(),
                Value<String> quantityUnit = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesTableCompanion(
                id: id,
                workspaceId: workspaceId,
                recipeId: recipeId,
                ingredientId: ingredientId,
                position: position,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workspaceId,
                required String recipeId,
                required String ingredientId,
                required int position,
                required String quantityAmount,
                required String quantityUnit,
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipeLinesTableCompanion.insert(
                id: id,
                workspaceId: workspaceId,
                recipeId: recipeId,
                ingredientId: ingredientId,
                position: position,
                quantityAmount: quantityAmount,
                quantityUnit: quantityUnit,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeLinesTableTable, RecipeLinesTableData>(
                    table,
                  ),
                  $$RecipeLinesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workspaceId = false, recipeId = false, ingredientId = false}) {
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
                        if (workspaceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workspaceId,
                                    referencedTable:
                                        $$RecipeLinesTableTableReferences
                                            ._workspaceIdTable(db),
                                    referencedColumn:
                                        $$RecipeLinesTableTableReferences
                                            ._workspaceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (recipeId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.recipeId,
                                    referencedTable:
                                        $$RecipeLinesTableTableReferences
                                            ._recipeIdTable(db),
                                    referencedColumn:
                                        $$RecipeLinesTableTableReferences
                                            ._recipeIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (ingredientId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.ingredientId,
                                    referencedTable:
                                        $$RecipeLinesTableTableReferences
                                            ._ingredientIdTable(db),
                                    referencedColumn:
                                        $$RecipeLinesTableTableReferences
                                            ._ingredientIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$RecipeLinesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $RecipeLinesTableTable,
      RecipeLinesTableData,
      $$RecipeLinesTableTableFilterComposer,
      $$RecipeLinesTableTableOrderingComposer,
      $$RecipeLinesTableTableAnnotationComposer,
      $$RecipeLinesTableTableCreateCompanionBuilder,
      $$RecipeLinesTableTableUpdateCompanionBuilder,
      (RecipeLinesTableData, $$RecipeLinesTableTableReferences),
      RecipeLinesTableData,
      PrefetchHooks Function({
        bool workspaceId,
        bool recipeId,
        bool ingredientId,
      })
    >;
typedef $$SyncStateTableTableCreateCompanionBuilder =
    SyncStateTableCompanion Function({
      required String key,
      Value<String?> activeWorkspaceId,
      Value<String?> lastPulledAt,
      Value<String?> lastPushedAt,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });
typedef $$SyncStateTableTableUpdateCompanionBuilder =
    SyncStateTableCompanion Function({
      Value<String> key,
      Value<String?> activeWorkspaceId,
      Value<String?> lastPulledAt,
      Value<String?> lastPushedAt,
      Value<String?> lastSyncedAt,
      Value<int> rowid,
    });

class $$SyncStateTableTableFilterComposer
    extends Composer<_$ScandaglioDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableFilterComposer({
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

  ColumnFilters<String> get activeWorkspaceId => $composableBuilder(
    column: $table.activeWorkspaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPushedAt => $composableBuilder(
    column: $table.lastPushedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableTableOrderingComposer
    extends Composer<_$ScandaglioDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableOrderingComposer({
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

  ColumnOrderings<String> get activeWorkspaceId => $composableBuilder(
    column: $table.activeWorkspaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPushedAt => $composableBuilder(
    column: $table.lastPushedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableTableAnnotationComposer
    extends Composer<_$ScandaglioDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get activeWorkspaceId => $composableBuilder(
    column: $table.activeWorkspaceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPulledAt => $composableBuilder(
    column: $table.lastPulledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPushedAt => $composableBuilder(
    column: $table.lastPushedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncStateTableTableTableManager
    extends
        RootTableManager<
          _$ScandaglioDatabase,
          $SyncStateTableTable,
          SyncStateTableData,
          $$SyncStateTableTableFilterComposer,
          $$SyncStateTableTableOrderingComposer,
          $$SyncStateTableTableAnnotationComposer,
          $$SyncStateTableTableCreateCompanionBuilder,
          $$SyncStateTableTableUpdateCompanionBuilder,
          (
            SyncStateTableData,
            BaseReferences<
              _$ScandaglioDatabase,
              $SyncStateTableTable,
              SyncStateTableData
            >,
          ),
          SyncStateTableData,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableTableManager(
    _$ScandaglioDatabase db,
    $SyncStateTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> activeWorkspaceId = const Value.absent(),
                Value<String?> lastPulledAt = const Value.absent(),
                Value<String?> lastPushedAt = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTableCompanion(
                key: key,
                activeWorkspaceId: activeWorkspaceId,
                lastPulledAt: lastPulledAt,
                lastPushedAt: lastPushedAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> activeWorkspaceId = const Value.absent(),
                Value<String?> lastPulledAt = const Value.absent(),
                Value<String?> lastPushedAt = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTableCompanion.insert(
                key: key,
                activeWorkspaceId: activeWorkspaceId,
                lastPulledAt: lastPulledAt,
                lastPushedAt: lastPushedAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTableTable, SyncStateTableData>(table),
                  BaseReferences<
                    _$ScandaglioDatabase,
                    $SyncStateTableTable,
                    SyncStateTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$ScandaglioDatabase,
      $SyncStateTableTable,
      SyncStateTableData,
      $$SyncStateTableTableFilterComposer,
      $$SyncStateTableTableOrderingComposer,
      $$SyncStateTableTableAnnotationComposer,
      $$SyncStateTableTableCreateCompanionBuilder,
      $$SyncStateTableTableUpdateCompanionBuilder,
      (
        SyncStateTableData,
        BaseReferences<
          _$ScandaglioDatabase,
          $SyncStateTableTable,
          SyncStateTableData
        >,
      ),
      SyncStateTableData,
      PrefetchHooks Function()
    >;

class $ScandaglioDatabaseManager {
  final _$ScandaglioDatabase _db;
  $ScandaglioDatabaseManager(this._db);
  $$WorkspacesTableTableTableManager get workspacesTable =>
      $$WorkspacesTableTableTableManager(_db, _db.workspacesTable);
  $$IngredientsTableTableTableManager get ingredientsTable =>
      $$IngredientsTableTableTableManager(_db, _db.ingredientsTable);
  $$PurchasesTableTableTableManager get purchasesTable =>
      $$PurchasesTableTableTableManager(_db, _db.purchasesTable);
  $$PurchaseLinesTableTableTableManager get purchaseLinesTable =>
      $$PurchaseLinesTableTableTableManager(_db, _db.purchaseLinesTable);
  $$RecipesTableTableTableManager get recipesTable =>
      $$RecipesTableTableTableManager(_db, _db.recipesTable);
  $$RecipeLinesTableTableTableManager get recipeLinesTable =>
      $$RecipeLinesTableTableTableManager(_db, _db.recipeLinesTable);
  $$SyncStateTableTableTableManager get syncStateTable =>
      $$SyncStateTableTableTableManager(_db, _db.syncStateTable);
}

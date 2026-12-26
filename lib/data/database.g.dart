// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $VehiclesTable extends Vehicles with TableInfo<$VehiclesTable, Vehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  @override
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateMeta = const VerificationMeta('plate');
  @override
  late final GeneratedColumn<String> plate = GeneratedColumn<String>(
    'plate',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelTypeMeta = const VerificationMeta(
    'fuelType',
  );
  @override
  late final GeneratedColumn<String> fuelType = GeneratedColumn<String>(
    'fuel_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('petrol'),
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<int> odometerKm = GeneratedColumn<int>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _odometerUpdatedAtMeta = const VerificationMeta(
    'odometerUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> odometerUpdatedAt =
      GeneratedColumn<DateTime>(
        'odometer_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _paintNameMeta = const VerificationMeta(
    'paintName',
  );
  @override
  late final GeneratedColumn<String> paintName = GeneratedColumn<String>(
    'paint_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paintArgbMeta = const VerificationMeta(
    'paintArgb',
  );
  @override
  late final GeneratedColumn<int> paintArgb = GeneratedColumn<int>(
    'paint_argb',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tintSourceMeta = const VerificationMeta(
    'tintSource',
  );
  @override
  late final GeneratedColumn<String> tintSource = GeneratedColumn<String>(
    'tint_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(TintSource.paint),
  );
  static const VerificationMeta _customTintArgbMeta = const VerificationMeta(
    'customTintArgb',
  );
  @override
  late final GeneratedColumn<int> customTintArgb = GeneratedColumn<int>(
    'custom_tint_argb',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceIntervalKmMeta = const VerificationMeta(
    'serviceIntervalKm',
  );
  @override
  late final GeneratedColumn<int> serviceIntervalKm = GeneratedColumn<int>(
    'service_interval_km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(kDefaultServiceIntervalKm),
  );
  static const VerificationMeta _serviceIntervalMonthsMeta =
      const VerificationMeta('serviceIntervalMonths');
  @override
  late final GeneratedColumn<int> serviceIntervalMonths = GeneratedColumn<int>(
    'service_interval_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(kDefaultServiceIntervalMonths),
  );
  static const VerificationMeta _vehicleTypeMeta = const VerificationMeta(
    'vehicleType',
  );
  @override
  late final GeneratedColumn<String> vehicleType = GeneratedColumn<String>(
    'vehicle_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('car'),
  );
  static const VerificationMeta _odometerBoxMeta = const VerificationMeta(
    'odometerBox',
  );
  @override
  late final GeneratedColumn<String> odometerBox = GeneratedColumn<String>(
    'odometer_box',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    make,
    model,
    year,
    plate,
    nickname,
    fuelType,
    odometerKm,
    odometerUpdatedAt,
    createdAt,
    paintName,
    paintArgb,
    tintSource,
    customTintArgb,
    serviceIntervalKm,
    serviceIntervalMonths,
    vehicleType,
    odometerBox,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    } else if (isInserting) {
      context.missing(_makeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('plate')) {
      context.handle(
        _plateMeta,
        plate.isAcceptableOrUnknown(data['plate']!, _plateMeta),
      );
    } else if (isInserting) {
      context.missing(_plateMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('fuel_type')) {
      context.handle(
        _fuelTypeMeta,
        fuelType.isAcceptableOrUnknown(data['fuel_type']!, _fuelTypeMeta),
      );
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    }
    if (data.containsKey('odometer_updated_at')) {
      context.handle(
        _odometerUpdatedAtMeta,
        odometerUpdatedAt.isAcceptableOrUnknown(
          data['odometer_updated_at']!,
          _odometerUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('paint_name')) {
      context.handle(
        _paintNameMeta,
        paintName.isAcceptableOrUnknown(data['paint_name']!, _paintNameMeta),
      );
    }
    if (data.containsKey('paint_argb')) {
      context.handle(
        _paintArgbMeta,
        paintArgb.isAcceptableOrUnknown(data['paint_argb']!, _paintArgbMeta),
      );
    }
    if (data.containsKey('tint_source')) {
      context.handle(
        _tintSourceMeta,
        tintSource.isAcceptableOrUnknown(data['tint_source']!, _tintSourceMeta),
      );
    }
    if (data.containsKey('custom_tint_argb')) {
      context.handle(
        _customTintArgbMeta,
        customTintArgb.isAcceptableOrUnknown(
          data['custom_tint_argb']!,
          _customTintArgbMeta,
        ),
      );
    }
    if (data.containsKey('service_interval_km')) {
      context.handle(
        _serviceIntervalKmMeta,
        serviceIntervalKm.isAcceptableOrUnknown(
          data['service_interval_km']!,
          _serviceIntervalKmMeta,
        ),
      );
    }
    if (data.containsKey('service_interval_months')) {
      context.handle(
        _serviceIntervalMonthsMeta,
        serviceIntervalMonths.isAcceptableOrUnknown(
          data['service_interval_months']!,
          _serviceIntervalMonthsMeta,
        ),
      );
    }
    if (data.containsKey('vehicle_type')) {
      context.handle(
        _vehicleTypeMeta,
        vehicleType.isAcceptableOrUnknown(
          data['vehicle_type']!,
          _vehicleTypeMeta,
        ),
      );
    }
    if (data.containsKey('odometer_box')) {
      context.handle(
        _odometerBoxMeta,
        odometerBox.isAcceptableOrUnknown(
          data['odometer_box']!,
          _odometerBoxMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vehicle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      plate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      ),
      fuelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_type'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_km'],
      )!,
      odometerUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}odometer_updated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      paintName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paint_name'],
      ),
      paintArgb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paint_argb'],
      ),
      tintSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tint_source'],
      )!,
      customTintArgb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_tint_argb'],
      ),
      serviceIntervalKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_interval_km'],
      )!,
      serviceIntervalMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_interval_months'],
      )!,
      vehicleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_type'],
      )!,
      odometerBox: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}odometer_box'],
      ),
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }
}

class Vehicle extends DataClass implements Insertable<Vehicle> {
  final int id;
  final String make;
  final String model;
  final int? year;
  final String plate;
  final String? nickname;

  /// e.g. petrol, diesel, hybrid, electric.
  final String fuelType;
  final int odometerKm;
  final DateTime? odometerUpdatedAt;
  final DateTime createdAt;

  /// Paint name as the owner knows it, e.g. "Ocean Blue".
  final String? paintName;

  /// Factory paint colour as 0xAARRGGBB.
  final int? paintArgb;

  /// [TintSource.paint] or [TintSource.custom].
  final String tintSource;

  /// User-picked tint colour as 0xAARRGGBB (used when tintSource is custom).
  final int? customTintArgb;

  /// Service interval (km). Default 10 000. Set 0 to disable km-based
  /// reminder; otherwise at least 1000.
  final int serviceIntervalKm;

  /// Service interval (months). Default 6. Set 0 to disable months-based
  /// reminder; otherwise at least 1.
  final int serviceIntervalMonths;

  /// The name of a `VehicleKind` (schema v12). Chosen once, when it is added.
  final String vehicleType;

  /// Where the odometer was in the last dashboard photo (schema v14), as
  /// written by `writeOdometerBox`. Null until one has been scanned.
  final String? odometerBox;
  const Vehicle({
    required this.id,
    required this.make,
    required this.model,
    this.year,
    required this.plate,
    this.nickname,
    required this.fuelType,
    required this.odometerKm,
    this.odometerUpdatedAt,
    required this.createdAt,
    this.paintName,
    this.paintArgb,
    required this.tintSource,
    this.customTintArgb,
    required this.serviceIntervalKm,
    required this.serviceIntervalMonths,
    required this.vehicleType,
    this.odometerBox,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['plate'] = Variable<String>(plate);
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    map['fuel_type'] = Variable<String>(fuelType);
    map['odometer_km'] = Variable<int>(odometerKm);
    if (!nullToAbsent || odometerUpdatedAt != null) {
      map['odometer_updated_at'] = Variable<DateTime>(odometerUpdatedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || paintName != null) {
      map['paint_name'] = Variable<String>(paintName);
    }
    if (!nullToAbsent || paintArgb != null) {
      map['paint_argb'] = Variable<int>(paintArgb);
    }
    map['tint_source'] = Variable<String>(tintSource);
    if (!nullToAbsent || customTintArgb != null) {
      map['custom_tint_argb'] = Variable<int>(customTintArgb);
    }
    map['service_interval_km'] = Variable<int>(serviceIntervalKm);
    map['service_interval_months'] = Variable<int>(serviceIntervalMonths);
    map['vehicle_type'] = Variable<String>(vehicleType);
    if (!nullToAbsent || odometerBox != null) {
      map['odometer_box'] = Variable<String>(odometerBox);
    }
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      make: Value(make),
      model: Value(model),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      plate: Value(plate),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      fuelType: Value(fuelType),
      odometerKm: Value(odometerKm),
      odometerUpdatedAt: odometerUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerUpdatedAt),
      createdAt: Value(createdAt),
      paintName: paintName == null && nullToAbsent
          ? const Value.absent()
          : Value(paintName),
      paintArgb: paintArgb == null && nullToAbsent
          ? const Value.absent()
          : Value(paintArgb),
      tintSource: Value(tintSource),
      customTintArgb: customTintArgb == null && nullToAbsent
          ? const Value.absent()
          : Value(customTintArgb),
      serviceIntervalKm: Value(serviceIntervalKm),
      serviceIntervalMonths: Value(serviceIntervalMonths),
      vehicleType: Value(vehicleType),
      odometerBox: odometerBox == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerBox),
    );
  }

  factory Vehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vehicle(
      id: serializer.fromJson<int>(json['id']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int?>(json['year']),
      plate: serializer.fromJson<String>(json['plate']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      fuelType: serializer.fromJson<String>(json['fuelType']),
      odometerKm: serializer.fromJson<int>(json['odometerKm']),
      odometerUpdatedAt: serializer.fromJson<DateTime?>(
        json['odometerUpdatedAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      paintName: serializer.fromJson<String?>(json['paintName']),
      paintArgb: serializer.fromJson<int?>(json['paintArgb']),
      tintSource: serializer.fromJson<String>(json['tintSource']),
      customTintArgb: serializer.fromJson<int?>(json['customTintArgb']),
      serviceIntervalKm: serializer.fromJson<int>(json['serviceIntervalKm']),
      serviceIntervalMonths: serializer.fromJson<int>(
        json['serviceIntervalMonths'],
      ),
      vehicleType: serializer.fromJson<String>(json['vehicleType']),
      odometerBox: serializer.fromJson<String?>(json['odometerBox']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int?>(year),
      'plate': serializer.toJson<String>(plate),
      'nickname': serializer.toJson<String?>(nickname),
      'fuelType': serializer.toJson<String>(fuelType),
      'odometerKm': serializer.toJson<int>(odometerKm),
      'odometerUpdatedAt': serializer.toJson<DateTime?>(odometerUpdatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'paintName': serializer.toJson<String?>(paintName),
      'paintArgb': serializer.toJson<int?>(paintArgb),
      'tintSource': serializer.toJson<String>(tintSource),
      'customTintArgb': serializer.toJson<int?>(customTintArgb),
      'serviceIntervalKm': serializer.toJson<int>(serviceIntervalKm),
      'serviceIntervalMonths': serializer.toJson<int>(serviceIntervalMonths),
      'vehicleType': serializer.toJson<String>(vehicleType),
      'odometerBox': serializer.toJson<String?>(odometerBox),
    };
  }

  Vehicle copyWith({
    int? id,
    String? make,
    String? model,
    Value<int?> year = const Value.absent(),
    String? plate,
    Value<String?> nickname = const Value.absent(),
    String? fuelType,
    int? odometerKm,
    Value<DateTime?> odometerUpdatedAt = const Value.absent(),
    DateTime? createdAt,
    Value<String?> paintName = const Value.absent(),
    Value<int?> paintArgb = const Value.absent(),
    String? tintSource,
    Value<int?> customTintArgb = const Value.absent(),
    int? serviceIntervalKm,
    int? serviceIntervalMonths,
    String? vehicleType,
    Value<String?> odometerBox = const Value.absent(),
  }) => Vehicle(
    id: id ?? this.id,
    make: make ?? this.make,
    model: model ?? this.model,
    year: year.present ? year.value : this.year,
    plate: plate ?? this.plate,
    nickname: nickname.present ? nickname.value : this.nickname,
    fuelType: fuelType ?? this.fuelType,
    odometerKm: odometerKm ?? this.odometerKm,
    odometerUpdatedAt: odometerUpdatedAt.present
        ? odometerUpdatedAt.value
        : this.odometerUpdatedAt,
    createdAt: createdAt ?? this.createdAt,
    paintName: paintName.present ? paintName.value : this.paintName,
    paintArgb: paintArgb.present ? paintArgb.value : this.paintArgb,
    tintSource: tintSource ?? this.tintSource,
    customTintArgb: customTintArgb.present
        ? customTintArgb.value
        : this.customTintArgb,
    serviceIntervalKm: serviceIntervalKm ?? this.serviceIntervalKm,
    serviceIntervalMonths: serviceIntervalMonths ?? this.serviceIntervalMonths,
    vehicleType: vehicleType ?? this.vehicleType,
    odometerBox: odometerBox.present ? odometerBox.value : this.odometerBox,
  );
  Vehicle copyWithCompanion(VehiclesCompanion data) {
    return Vehicle(
      id: data.id.present ? data.id.value : this.id,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      plate: data.plate.present ? data.plate.value : this.plate,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      fuelType: data.fuelType.present ? data.fuelType.value : this.fuelType,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      odometerUpdatedAt: data.odometerUpdatedAt.present
          ? data.odometerUpdatedAt.value
          : this.odometerUpdatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      paintName: data.paintName.present ? data.paintName.value : this.paintName,
      paintArgb: data.paintArgb.present ? data.paintArgb.value : this.paintArgb,
      tintSource: data.tintSource.present
          ? data.tintSource.value
          : this.tintSource,
      customTintArgb: data.customTintArgb.present
          ? data.customTintArgb.value
          : this.customTintArgb,
      serviceIntervalKm: data.serviceIntervalKm.present
          ? data.serviceIntervalKm.value
          : this.serviceIntervalKm,
      serviceIntervalMonths: data.serviceIntervalMonths.present
          ? data.serviceIntervalMonths.value
          : this.serviceIntervalMonths,
      vehicleType: data.vehicleType.present
          ? data.vehicleType.value
          : this.vehicleType,
      odometerBox: data.odometerBox.present
          ? data.odometerBox.value
          : this.odometerBox,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vehicle(')
          ..write('id: $id, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('plate: $plate, ')
          ..write('nickname: $nickname, ')
          ..write('fuelType: $fuelType, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('odometerUpdatedAt: $odometerUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('paintName: $paintName, ')
          ..write('paintArgb: $paintArgb, ')
          ..write('tintSource: $tintSource, ')
          ..write('customTintArgb: $customTintArgb, ')
          ..write('serviceIntervalKm: $serviceIntervalKm, ')
          ..write('serviceIntervalMonths: $serviceIntervalMonths, ')
          ..write('vehicleType: $vehicleType, ')
          ..write('odometerBox: $odometerBox')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    make,
    model,
    year,
    plate,
    nickname,
    fuelType,
    odometerKm,
    odometerUpdatedAt,
    createdAt,
    paintName,
    paintArgb,
    tintSource,
    customTintArgb,
    serviceIntervalKm,
    serviceIntervalMonths,
    vehicleType,
    odometerBox,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vehicle &&
          other.id == this.id &&
          other.make == this.make &&
          other.model == this.model &&
          other.year == this.year &&
          other.plate == this.plate &&
          other.nickname == this.nickname &&
          other.fuelType == this.fuelType &&
          other.odometerKm == this.odometerKm &&
          other.odometerUpdatedAt == this.odometerUpdatedAt &&
          other.createdAt == this.createdAt &&
          other.paintName == this.paintName &&
          other.paintArgb == this.paintArgb &&
          other.tintSource == this.tintSource &&
          other.customTintArgb == this.customTintArgb &&
          other.serviceIntervalKm == this.serviceIntervalKm &&
          other.serviceIntervalMonths == this.serviceIntervalMonths &&
          other.vehicleType == this.vehicleType &&
          other.odometerBox == this.odometerBox);
}

class VehiclesCompanion extends UpdateCompanion<Vehicle> {
  final Value<int> id;
  final Value<String> make;
  final Value<String> model;
  final Value<int?> year;
  final Value<String> plate;
  final Value<String?> nickname;
  final Value<String> fuelType;
  final Value<int> odometerKm;
  final Value<DateTime?> odometerUpdatedAt;
  final Value<DateTime> createdAt;
  final Value<String?> paintName;
  final Value<int?> paintArgb;
  final Value<String> tintSource;
  final Value<int?> customTintArgb;
  final Value<int> serviceIntervalKm;
  final Value<int> serviceIntervalMonths;
  final Value<String> vehicleType;
  final Value<String?> odometerBox;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.plate = const Value.absent(),
    this.nickname = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.odometerUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paintName = const Value.absent(),
    this.paintArgb = const Value.absent(),
    this.tintSource = const Value.absent(),
    this.customTintArgb = const Value.absent(),
    this.serviceIntervalKm = const Value.absent(),
    this.serviceIntervalMonths = const Value.absent(),
    this.vehicleType = const Value.absent(),
    this.odometerBox = const Value.absent(),
  });
  VehiclesCompanion.insert({
    this.id = const Value.absent(),
    required String make,
    required String model,
    this.year = const Value.absent(),
    required String plate,
    this.nickname = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.odometerUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paintName = const Value.absent(),
    this.paintArgb = const Value.absent(),
    this.tintSource = const Value.absent(),
    this.customTintArgb = const Value.absent(),
    this.serviceIntervalKm = const Value.absent(),
    this.serviceIntervalMonths = const Value.absent(),
    this.vehicleType = const Value.absent(),
    this.odometerBox = const Value.absent(),
  }) : make = Value(make),
       model = Value(model),
       plate = Value(plate);
  static Insertable<Vehicle> custom({
    Expression<int>? id,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? year,
    Expression<String>? plate,
    Expression<String>? nickname,
    Expression<String>? fuelType,
    Expression<int>? odometerKm,
    Expression<DateTime>? odometerUpdatedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? paintName,
    Expression<int>? paintArgb,
    Expression<String>? tintSource,
    Expression<int>? customTintArgb,
    Expression<int>? serviceIntervalKm,
    Expression<int>? serviceIntervalMonths,
    Expression<String>? vehicleType,
    Expression<String>? odometerBox,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (plate != null) 'plate': plate,
      if (nickname != null) 'nickname': nickname,
      if (fuelType != null) 'fuel_type': fuelType,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (odometerUpdatedAt != null) 'odometer_updated_at': odometerUpdatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (paintName != null) 'paint_name': paintName,
      if (paintArgb != null) 'paint_argb': paintArgb,
      if (tintSource != null) 'tint_source': tintSource,
      if (customTintArgb != null) 'custom_tint_argb': customTintArgb,
      if (serviceIntervalKm != null) 'service_interval_km': serviceIntervalKm,
      if (serviceIntervalMonths != null)
        'service_interval_months': serviceIntervalMonths,
      if (vehicleType != null) 'vehicle_type': vehicleType,
      if (odometerBox != null) 'odometer_box': odometerBox,
    });
  }

  VehiclesCompanion copyWith({
    Value<int>? id,
    Value<String>? make,
    Value<String>? model,
    Value<int?>? year,
    Value<String>? plate,
    Value<String?>? nickname,
    Value<String>? fuelType,
    Value<int>? odometerKm,
    Value<DateTime?>? odometerUpdatedAt,
    Value<DateTime>? createdAt,
    Value<String?>? paintName,
    Value<int?>? paintArgb,
    Value<String>? tintSource,
    Value<int?>? customTintArgb,
    Value<int>? serviceIntervalKm,
    Value<int>? serviceIntervalMonths,
    Value<String>? vehicleType,
    Value<String?>? odometerBox,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      plate: plate ?? this.plate,
      nickname: nickname ?? this.nickname,
      fuelType: fuelType ?? this.fuelType,
      odometerKm: odometerKm ?? this.odometerKm,
      odometerUpdatedAt: odometerUpdatedAt ?? this.odometerUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
      paintName: paintName ?? this.paintName,
      paintArgb: paintArgb ?? this.paintArgb,
      tintSource: tintSource ?? this.tintSource,
      customTintArgb: customTintArgb ?? this.customTintArgb,
      serviceIntervalKm: serviceIntervalKm ?? this.serviceIntervalKm,
      serviceIntervalMonths:
          serviceIntervalMonths ?? this.serviceIntervalMonths,
      vehicleType: vehicleType ?? this.vehicleType,
      odometerBox: odometerBox ?? this.odometerBox,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (plate.present) {
      map['plate'] = Variable<String>(plate.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (fuelType.present) {
      map['fuel_type'] = Variable<String>(fuelType.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<int>(odometerKm.value);
    }
    if (odometerUpdatedAt.present) {
      map['odometer_updated_at'] = Variable<DateTime>(odometerUpdatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (paintName.present) {
      map['paint_name'] = Variable<String>(paintName.value);
    }
    if (paintArgb.present) {
      map['paint_argb'] = Variable<int>(paintArgb.value);
    }
    if (tintSource.present) {
      map['tint_source'] = Variable<String>(tintSource.value);
    }
    if (customTintArgb.present) {
      map['custom_tint_argb'] = Variable<int>(customTintArgb.value);
    }
    if (serviceIntervalKm.present) {
      map['service_interval_km'] = Variable<int>(serviceIntervalKm.value);
    }
    if (serviceIntervalMonths.present) {
      map['service_interval_months'] = Variable<int>(
        serviceIntervalMonths.value,
      );
    }
    if (vehicleType.present) {
      map['vehicle_type'] = Variable<String>(vehicleType.value);
    }
    if (odometerBox.present) {
      map['odometer_box'] = Variable<String>(odometerBox.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('plate: $plate, ')
          ..write('nickname: $nickname, ')
          ..write('fuelType: $fuelType, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('odometerUpdatedAt: $odometerUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('paintName: $paintName, ')
          ..write('paintArgb: $paintArgb, ')
          ..write('tintSource: $tintSource, ')
          ..write('customTintArgb: $customTintArgb, ')
          ..write('serviceIntervalKm: $serviceIntervalKm, ')
          ..write('serviceIntervalMonths: $serviceIntervalMonths, ')
          ..write('vehicleType: $vehicleType, ')
          ..write('odometerBox: $odometerBox')
          ..write(')'))
        .toString();
  }
}

class $FuelLogsTable extends FuelLogs with TableInfo<$FuelLogsTable, FuelLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<int> odometerKm = GeneratedColumn<int>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _litersMeta = const VerificationMeta('liters');
  @override
  late final GeneratedColumn<double> liters = GeneratedColumn<double>(
    'liters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePerLiterMeta = const VerificationMeta(
    'pricePerLiter',
  );
  @override
  late final GeneratedColumn<double> pricePerLiter = GeneratedColumn<double>(
    'price_per_liter',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationMeta = const VerificationMeta(
    'station',
  );
  @override
  late final GeneratedColumn<String> station = GeneratedColumn<String>(
    'station',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    date,
    odometerKm,
    liters,
    pricePerLiter,
    totalCost,
    station,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    } else if (isInserting) {
      context.missing(_odometerKmMeta);
    }
    if (data.containsKey('liters')) {
      context.handle(
        _litersMeta,
        liters.isAcceptableOrUnknown(data['liters']!, _litersMeta),
      );
    } else if (isInserting) {
      context.missing(_litersMeta);
    }
    if (data.containsKey('price_per_liter')) {
      context.handle(
        _pricePerLiterMeta,
        pricePerLiter.isAcceptableOrUnknown(
          data['price_per_liter']!,
          _pricePerLiterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricePerLiterMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCostMeta);
    }
    if (data.containsKey('station')) {
      context.handle(
        _stationMeta,
        station.isAcceptableOrUnknown(data['station']!, _stationMeta),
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
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FuelLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_km'],
      )!,
      liters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}liters'],
      )!,
      pricePerLiter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_per_liter'],
      )!,
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cost'],
      )!,
      station: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FuelLogsTable createAlias(String alias) {
    return $FuelLogsTable(attachedDatabase, alias);
  }
}

class FuelLog extends DataClass implements Insertable<FuelLog> {
  final int id;
  final int vehicleId;
  final DateTime date;
  final int odometerKm;
  final double liters;
  final double pricePerLiter;
  final double totalCost;
  final String? station;
  final String? notes;
  final DateTime createdAt;
  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.odometerKm,
    required this.liters,
    required this.pricePerLiter,
    required this.totalCost,
    this.station,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['date'] = Variable<DateTime>(date);
    map['odometer_km'] = Variable<int>(odometerKm);
    map['liters'] = Variable<double>(liters);
    map['price_per_liter'] = Variable<double>(pricePerLiter);
    map['total_cost'] = Variable<double>(totalCost);
    if (!nullToAbsent || station != null) {
      map['station'] = Variable<String>(station);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FuelLogsCompanion toCompanion(bool nullToAbsent) {
    return FuelLogsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      date: Value(date),
      odometerKm: Value(odometerKm),
      liters: Value(liters),
      pricePerLiter: Value(pricePerLiter),
      totalCost: Value(totalCost),
      station: station == null && nullToAbsent
          ? const Value.absent()
          : Value(station),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory FuelLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelLog(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      date: serializer.fromJson<DateTime>(json['date']),
      odometerKm: serializer.fromJson<int>(json['odometerKm']),
      liters: serializer.fromJson<double>(json['liters']),
      pricePerLiter: serializer.fromJson<double>(json['pricePerLiter']),
      totalCost: serializer.fromJson<double>(json['totalCost']),
      station: serializer.fromJson<String?>(json['station']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'date': serializer.toJson<DateTime>(date),
      'odometerKm': serializer.toJson<int>(odometerKm),
      'liters': serializer.toJson<double>(liters),
      'pricePerLiter': serializer.toJson<double>(pricePerLiter),
      'totalCost': serializer.toJson<double>(totalCost),
      'station': serializer.toJson<String?>(station),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FuelLog copyWith({
    int? id,
    int? vehicleId,
    DateTime? date,
    int? odometerKm,
    double? liters,
    double? pricePerLiter,
    double? totalCost,
    Value<String?> station = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => FuelLog(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    odometerKm: odometerKm ?? this.odometerKm,
    liters: liters ?? this.liters,
    pricePerLiter: pricePerLiter ?? this.pricePerLiter,
    totalCost: totalCost ?? this.totalCost,
    station: station.present ? station.value : this.station,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  FuelLog copyWithCompanion(FuelLogsCompanion data) {
    return FuelLog(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      date: data.date.present ? data.date.value : this.date,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      liters: data.liters.present ? data.liters.value : this.liters,
      pricePerLiter: data.pricePerLiter.present
          ? data.pricePerLiter.value
          : this.pricePerLiter,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      station: data.station.present ? data.station.value : this.station,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelLog(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('liters: $liters, ')
          ..write('pricePerLiter: $pricePerLiter, ')
          ..write('totalCost: $totalCost, ')
          ..write('station: $station, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    odometerKm,
    liters,
    pricePerLiter,
    totalCost,
    station,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelLog &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.date == this.date &&
          other.odometerKm == this.odometerKm &&
          other.liters == this.liters &&
          other.pricePerLiter == this.pricePerLiter &&
          other.totalCost == this.totalCost &&
          other.station == this.station &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class FuelLogsCompanion extends UpdateCompanion<FuelLog> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<DateTime> date;
  final Value<int> odometerKm;
  final Value<double> liters;
  final Value<double> pricePerLiter;
  final Value<double> totalCost;
  final Value<String?> station;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const FuelLogsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.date = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.liters = const Value.absent(),
    this.pricePerLiter = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.station = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FuelLogsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required DateTime date,
    required int odometerKm,
    required double liters,
    required double pricePerLiter,
    required double totalCost,
    this.station = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       date = Value(date),
       odometerKm = Value(odometerKm),
       liters = Value(liters),
       pricePerLiter = Value(pricePerLiter),
       totalCost = Value(totalCost);
  static Insertable<FuelLog> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<DateTime>? date,
    Expression<int>? odometerKm,
    Expression<double>? liters,
    Expression<double>? pricePerLiter,
    Expression<double>? totalCost,
    Expression<String>? station,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (date != null) 'date': date,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (liters != null) 'liters': liters,
      if (pricePerLiter != null) 'price_per_liter': pricePerLiter,
      if (totalCost != null) 'total_cost': totalCost,
      if (station != null) 'station': station,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FuelLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<DateTime>? date,
    Value<int>? odometerKm,
    Value<double>? liters,
    Value<double>? pricePerLiter,
    Value<double>? totalCost,
    Value<String?>? station,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return FuelLogsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      odometerKm: odometerKm ?? this.odometerKm,
      liters: liters ?? this.liters,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      totalCost: totalCost ?? this.totalCost,
      station: station ?? this.station,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<int>(odometerKm.value);
    }
    if (liters.present) {
      map['liters'] = Variable<double>(liters.value);
    }
    if (pricePerLiter.present) {
      map['price_per_liter'] = Variable<double>(pricePerLiter.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (station.present) {
      map['station'] = Variable<String>(station.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelLogsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('liters: $liters, ')
          ..write('pricePerLiter: $pricePerLiter, ')
          ..write('totalCost: $totalCost, ')
          ..write('station: $station, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ServiceVisitsTable extends ServiceVisits
    with TableInfo<$ServiceVisitsTable, ServiceVisit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceVisitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<int> odometerKm = GeneratedColumn<int>(
    'odometer_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _nextDueKmMeta = const VerificationMeta(
    'nextDueKm',
  );
  @override
  late final GeneratedColumn<int> nextDueKm = GeneratedColumn<int>(
    'next_due_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueDate = GeneratedColumn<DateTime>(
    'next_due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    date,
    odometerKm,
    type,
    cost,
    discount,
    notes,
    createdAt,
    nextDueKm,
    nextDueDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceVisit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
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
    }
    if (data.containsKey('next_due_km')) {
      context.handle(
        _nextDueKmMeta,
        nextDueKm.isAcceptableOrUnknown(data['next_due_km']!, _nextDueKmMeta),
      );
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceVisit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceVisit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_km'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      nextDueKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_due_km'],
      ),
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_date'],
      ),
    );
  }

  @override
  $ServiceVisitsTable createAlias(String alias) {
    return $ServiceVisitsTable(attachedDatabase, alias);
  }
}

class ServiceVisit extends DataClass implements Insertable<ServiceVisit> {
  final int id;
  final int vehicleId;
  final DateTime date;
  final int? odometerKm;

  /// One of [ServiceVisitType].
  final String? type;

  /// Total cost in local currency, before [discount].
  final double? cost;

  /// Discount amount in local currency.
  final double? discount;
  final String? notes;
  final DateTime createdAt;

  /// When the next one of this kind is due, as the owner entered it (schema
  /// v13): an odometer reading, a day, both or neither.
  final int? nextDueKm;
  final DateTime? nextDueDate;
  const ServiceVisit({
    required this.id,
    required this.vehicleId,
    required this.date,
    this.odometerKm,
    this.type,
    this.cost,
    this.discount,
    this.notes,
    required this.createdAt,
    this.nextDueKm,
    this.nextDueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || odometerKm != null) {
      map['odometer_km'] = Variable<int>(odometerKm);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || nextDueKm != null) {
      map['next_due_km'] = Variable<int>(nextDueKm);
    }
    if (!nullToAbsent || nextDueDate != null) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate);
    }
    return map;
  }

  ServiceVisitsCompanion toCompanion(bool nullToAbsent) {
    return ServiceVisitsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      date: Value(date),
      odometerKm: odometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerKm),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      nextDueKm: nextDueKm == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueKm),
      nextDueDate: nextDueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueDate),
    );
  }

  factory ServiceVisit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceVisit(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      date: serializer.fromJson<DateTime>(json['date']),
      odometerKm: serializer.fromJson<int?>(json['odometerKm']),
      type: serializer.fromJson<String?>(json['type']),
      cost: serializer.fromJson<double?>(json['cost']),
      discount: serializer.fromJson<double?>(json['discount']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      nextDueKm: serializer.fromJson<int?>(json['nextDueKm']),
      nextDueDate: serializer.fromJson<DateTime?>(json['nextDueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'date': serializer.toJson<DateTime>(date),
      'odometerKm': serializer.toJson<int?>(odometerKm),
      'type': serializer.toJson<String?>(type),
      'cost': serializer.toJson<double?>(cost),
      'discount': serializer.toJson<double?>(discount),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'nextDueKm': serializer.toJson<int?>(nextDueKm),
      'nextDueDate': serializer.toJson<DateTime?>(nextDueDate),
    };
  }

  ServiceVisit copyWith({
    int? id,
    int? vehicleId,
    DateTime? date,
    Value<int?> odometerKm = const Value.absent(),
    Value<String?> type = const Value.absent(),
    Value<double?> cost = const Value.absent(),
    Value<double?> discount = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    Value<int?> nextDueKm = const Value.absent(),
    Value<DateTime?> nextDueDate = const Value.absent(),
  }) => ServiceVisit(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    odometerKm: odometerKm.present ? odometerKm.value : this.odometerKm,
    type: type.present ? type.value : this.type,
    cost: cost.present ? cost.value : this.cost,
    discount: discount.present ? discount.value : this.discount,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    nextDueKm: nextDueKm.present ? nextDueKm.value : this.nextDueKm,
    nextDueDate: nextDueDate.present ? nextDueDate.value : this.nextDueDate,
  );
  ServiceVisit copyWithCompanion(ServiceVisitsCompanion data) {
    return ServiceVisit(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      date: data.date.present ? data.date.value : this.date,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      type: data.type.present ? data.type.value : this.type,
      cost: data.cost.present ? data.cost.value : this.cost,
      discount: data.discount.present ? data.discount.value : this.discount,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      nextDueKm: data.nextDueKm.present ? data.nextDueKm.value : this.nextDueKm,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceVisit(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('type: $type, ')
          ..write('cost: $cost, ')
          ..write('discount: $discount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('nextDueKm: $nextDueKm, ')
          ..write('nextDueDate: $nextDueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    odometerKm,
    type,
    cost,
    discount,
    notes,
    createdAt,
    nextDueKm,
    nextDueDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceVisit &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.date == this.date &&
          other.odometerKm == this.odometerKm &&
          other.type == this.type &&
          other.cost == this.cost &&
          other.discount == this.discount &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.nextDueKm == this.nextDueKm &&
          other.nextDueDate == this.nextDueDate);
}

class ServiceVisitsCompanion extends UpdateCompanion<ServiceVisit> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<DateTime> date;
  final Value<int?> odometerKm;
  final Value<String?> type;
  final Value<double?> cost;
  final Value<double?> discount;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int?> nextDueKm;
  final Value<DateTime?> nextDueDate;
  const ServiceVisitsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.date = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.type = const Value.absent(),
    this.cost = const Value.absent(),
    this.discount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.nextDueKm = const Value.absent(),
    this.nextDueDate = const Value.absent(),
  });
  ServiceVisitsCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required DateTime date,
    this.odometerKm = const Value.absent(),
    this.type = const Value.absent(),
    this.cost = const Value.absent(),
    this.discount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.nextDueKm = const Value.absent(),
    this.nextDueDate = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       date = Value(date);
  static Insertable<ServiceVisit> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<DateTime>? date,
    Expression<int>? odometerKm,
    Expression<String>? type,
    Expression<double>? cost,
    Expression<double>? discount,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? nextDueKm,
    Expression<DateTime>? nextDueDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (date != null) 'date': date,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (type != null) 'type': type,
      if (cost != null) 'cost': cost,
      if (discount != null) 'discount': discount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (nextDueKm != null) 'next_due_km': nextDueKm,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
    });
  }

  ServiceVisitsCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<DateTime>? date,
    Value<int?>? odometerKm,
    Value<String?>? type,
    Value<double?>? cost,
    Value<double?>? discount,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<int?>? nextDueKm,
    Value<DateTime?>? nextDueDate,
  }) {
    return ServiceVisitsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      odometerKm: odometerKm ?? this.odometerKm,
      type: type ?? this.type,
      cost: cost ?? this.cost,
      discount: discount ?? this.discount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      nextDueKm: nextDueKm ?? this.nextDueKm,
      nextDueDate: nextDueDate ?? this.nextDueDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<int>(odometerKm.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (nextDueKm.present) {
      map['next_due_km'] = Variable<int>(nextDueKm.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceVisitsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('type: $type, ')
          ..write('cost: $cost, ')
          ..write('discount: $discount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('nextDueKm: $nextDueKm, ')
          ..write('nextDueDate: $nextDueDate')
          ..write(')'))
        .toString();
  }
}

class $TyresTable extends Tyres with TableInfo<$TyresTable, Tyre> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TyresTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wheelPositionMeta = const VerificationMeta(
    'wheelPosition',
  );
  @override
  late final GeneratedColumn<String> wheelPosition = GeneratedColumn<String>(
    'wheel_position',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<String> size = GeneratedColumn<String>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fittingDateMeta = const VerificationMeta(
    'fittingDate',
  );
  @override
  late final GeneratedColumn<DateTime> fittingDate = GeneratedColumn<DateTime>(
    'fitting_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<int> odometerKm = GeneratedColumn<int>(
    'odometer_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replacementDateMeta = const VerificationMeta(
    'replacementDate',
  );
  @override
  late final GeneratedColumn<DateTime> replacementDate =
      GeneratedColumn<DateTime>(
        'replacement_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    wheelPosition,
    brand,
    model,
    size,
    fittingDate,
    odometerKm,
    replacementDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tyres';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tyre> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('wheel_position')) {
      context.handle(
        _wheelPositionMeta,
        wheelPosition.isAcceptableOrUnknown(
          data['wheel_position']!,
          _wheelPositionMeta,
        ),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('fitting_date')) {
      context.handle(
        _fittingDateMeta,
        fittingDate.isAcceptableOrUnknown(
          data['fitting_date']!,
          _fittingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fittingDateMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    }
    if (data.containsKey('replacement_date')) {
      context.handle(
        _replacementDateMeta,
        replacementDate.isAcceptableOrUnknown(
          data['replacement_date']!,
          _replacementDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tyre map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tyre(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      wheelPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wheel_position'],
      ),
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size'],
      ),
      fittingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fitting_date'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odometer_km'],
      ),
      replacementDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}replacement_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TyresTable createAlias(String alias) {
    return $TyresTable(attachedDatabase, alias);
  }
}

class Tyre extends DataClass implements Insertable<Tyre> {
  final int id;
  final int vehicleId;
  final String? wheelPosition;
  final String brand;
  final String? model;
  final String? size;
  final DateTime fittingDate;
  final int? odometerKm;
  final DateTime? replacementDate;
  final DateTime createdAt;
  const Tyre({
    required this.id,
    required this.vehicleId,
    this.wheelPosition,
    required this.brand,
    this.model,
    this.size,
    required this.fittingDate,
    this.odometerKm,
    this.replacementDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    if (!nullToAbsent || wheelPosition != null) {
      map['wheel_position'] = Variable<String>(wheelPosition);
    }
    map['brand'] = Variable<String>(brand);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<String>(size);
    }
    map['fitting_date'] = Variable<DateTime>(fittingDate);
    if (!nullToAbsent || odometerKm != null) {
      map['odometer_km'] = Variable<int>(odometerKm);
    }
    if (!nullToAbsent || replacementDate != null) {
      map['replacement_date'] = Variable<DateTime>(replacementDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TyresCompanion toCompanion(bool nullToAbsent) {
    return TyresCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      wheelPosition: wheelPosition == null && nullToAbsent
          ? const Value.absent()
          : Value(wheelPosition),
      brand: Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      fittingDate: Value(fittingDate),
      odometerKm: odometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(odometerKm),
      replacementDate: replacementDate == null && nullToAbsent
          ? const Value.absent()
          : Value(replacementDate),
      createdAt: Value(createdAt),
    );
  }

  factory Tyre.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tyre(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      wheelPosition: serializer.fromJson<String?>(json['wheelPosition']),
      brand: serializer.fromJson<String>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      size: serializer.fromJson<String?>(json['size']),
      fittingDate: serializer.fromJson<DateTime>(json['fittingDate']),
      odometerKm: serializer.fromJson<int?>(json['odometerKm']),
      replacementDate: serializer.fromJson<DateTime?>(json['replacementDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'wheelPosition': serializer.toJson<String?>(wheelPosition),
      'brand': serializer.toJson<String>(brand),
      'model': serializer.toJson<String?>(model),
      'size': serializer.toJson<String?>(size),
      'fittingDate': serializer.toJson<DateTime>(fittingDate),
      'odometerKm': serializer.toJson<int?>(odometerKm),
      'replacementDate': serializer.toJson<DateTime?>(replacementDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Tyre copyWith({
    int? id,
    int? vehicleId,
    Value<String?> wheelPosition = const Value.absent(),
    String? brand,
    Value<String?> model = const Value.absent(),
    Value<String?> size = const Value.absent(),
    DateTime? fittingDate,
    Value<int?> odometerKm = const Value.absent(),
    Value<DateTime?> replacementDate = const Value.absent(),
    DateTime? createdAt,
  }) => Tyre(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    wheelPosition: wheelPosition.present
        ? wheelPosition.value
        : this.wheelPosition,
    brand: brand ?? this.brand,
    model: model.present ? model.value : this.model,
    size: size.present ? size.value : this.size,
    fittingDate: fittingDate ?? this.fittingDate,
    odometerKm: odometerKm.present ? odometerKm.value : this.odometerKm,
    replacementDate: replacementDate.present
        ? replacementDate.value
        : this.replacementDate,
    createdAt: createdAt ?? this.createdAt,
  );
  Tyre copyWithCompanion(TyresCompanion data) {
    return Tyre(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      wheelPosition: data.wheelPosition.present
          ? data.wheelPosition.value
          : this.wheelPosition,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      size: data.size.present ? data.size.value : this.size,
      fittingDate: data.fittingDate.present
          ? data.fittingDate.value
          : this.fittingDate,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      replacementDate: data.replacementDate.present
          ? data.replacementDate.value
          : this.replacementDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tyre(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('wheelPosition: $wheelPosition, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('size: $size, ')
          ..write('fittingDate: $fittingDate, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('replacementDate: $replacementDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    wheelPosition,
    brand,
    model,
    size,
    fittingDate,
    odometerKm,
    replacementDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tyre &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.wheelPosition == this.wheelPosition &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.size == this.size &&
          other.fittingDate == this.fittingDate &&
          other.odometerKm == this.odometerKm &&
          other.replacementDate == this.replacementDate &&
          other.createdAt == this.createdAt);
}

class TyresCompanion extends UpdateCompanion<Tyre> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String?> wheelPosition;
  final Value<String> brand;
  final Value<String?> model;
  final Value<String?> size;
  final Value<DateTime> fittingDate;
  final Value<int?> odometerKm;
  final Value<DateTime?> replacementDate;
  final Value<DateTime> createdAt;
  const TyresCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.wheelPosition = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.size = const Value.absent(),
    this.fittingDate = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.replacementDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TyresCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    this.wheelPosition = const Value.absent(),
    required String brand,
    this.model = const Value.absent(),
    this.size = const Value.absent(),
    required DateTime fittingDate,
    this.odometerKm = const Value.absent(),
    this.replacementDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       brand = Value(brand),
       fittingDate = Value(fittingDate);
  static Insertable<Tyre> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? wheelPosition,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<String>? size,
    Expression<DateTime>? fittingDate,
    Expression<int>? odometerKm,
    Expression<DateTime>? replacementDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (wheelPosition != null) 'wheel_position': wheelPosition,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (size != null) 'size': size,
      if (fittingDate != null) 'fitting_date': fittingDate,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (replacementDate != null) 'replacement_date': replacementDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TyresCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String?>? wheelPosition,
    Value<String>? brand,
    Value<String?>? model,
    Value<String?>? size,
    Value<DateTime>? fittingDate,
    Value<int?>? odometerKm,
    Value<DateTime?>? replacementDate,
    Value<DateTime>? createdAt,
  }) {
    return TyresCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      wheelPosition: wheelPosition ?? this.wheelPosition,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      size: size ?? this.size,
      fittingDate: fittingDate ?? this.fittingDate,
      odometerKm: odometerKm ?? this.odometerKm,
      replacementDate: replacementDate ?? this.replacementDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (wheelPosition.present) {
      map['wheel_position'] = Variable<String>(wheelPosition.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (size.present) {
      map['size'] = Variable<String>(size.value);
    }
    if (fittingDate.present) {
      map['fitting_date'] = Variable<DateTime>(fittingDate.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<int>(odometerKm.value);
    }
    if (replacementDate.present) {
      map['replacement_date'] = Variable<DateTime>(replacementDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TyresCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('wheelPosition: $wheelPosition, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('size: $size, ')
          ..write('fittingDate: $fittingDate, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('replacementDate: $replacementDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BatteriesTable extends Batteries
    with TableInfo<$BatteriesTable, Battery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BatteriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacityAhMeta = const VerificationMeta(
    'capacityAh',
  );
  @override
  late final GeneratedColumn<int> capacityAh = GeneratedColumn<int>(
    'capacity_ah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedDateMeta = const VerificationMeta(
    'installedDate',
  );
  @override
  late final GeneratedColumn<DateTime> installedDate =
      GeneratedColumn<DateTime>(
        'installed_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _warrantyExpiryMeta = const VerificationMeta(
    'warrantyExpiry',
  );
  @override
  late final GeneratedColumn<DateTime> warrantyExpiry =
      GeneratedColumn<DateTime>(
        'warranty_expiry',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _removalDateMeta = const VerificationMeta(
    'removalDate',
  );
  @override
  late final GeneratedColumn<DateTime> removalDate = GeneratedColumn<DateTime>(
    'removal_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    brand,
    model,
    capacityAh,
    installedDate,
    warrantyExpiry,
    removalDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'batteries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Battery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('capacity_ah')) {
      context.handle(
        _capacityAhMeta,
        capacityAh.isAcceptableOrUnknown(data['capacity_ah']!, _capacityAhMeta),
      );
    }
    if (data.containsKey('installed_date')) {
      context.handle(
        _installedDateMeta,
        installedDate.isAcceptableOrUnknown(
          data['installed_date']!,
          _installedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedDateMeta);
    }
    if (data.containsKey('warranty_expiry')) {
      context.handle(
        _warrantyExpiryMeta,
        warrantyExpiry.isAcceptableOrUnknown(
          data['warranty_expiry']!,
          _warrantyExpiryMeta,
        ),
      );
    }
    if (data.containsKey('removal_date')) {
      context.handle(
        _removalDateMeta,
        removalDate.isAcceptableOrUnknown(
          data['removal_date']!,
          _removalDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Battery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Battery(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      capacityAh: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity_ah'],
      ),
      installedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_date'],
      )!,
      warrantyExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}warranty_expiry'],
      ),
      removalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}removal_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BatteriesTable createAlias(String alias) {
    return $BatteriesTable(attachedDatabase, alias);
  }
}

class Battery extends DataClass implements Insertable<Battery> {
  final int id;
  final int vehicleId;
  final String brand;
  final String? model;
  final int? capacityAh;
  final DateTime installedDate;
  final DateTime? warrantyExpiry;
  final DateTime? removalDate;
  final DateTime createdAt;
  const Battery({
    required this.id,
    required this.vehicleId,
    required this.brand,
    this.model,
    this.capacityAh,
    required this.installedDate,
    this.warrantyExpiry,
    this.removalDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['brand'] = Variable<String>(brand);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || capacityAh != null) {
      map['capacity_ah'] = Variable<int>(capacityAh);
    }
    map['installed_date'] = Variable<DateTime>(installedDate);
    if (!nullToAbsent || warrantyExpiry != null) {
      map['warranty_expiry'] = Variable<DateTime>(warrantyExpiry);
    }
    if (!nullToAbsent || removalDate != null) {
      map['removal_date'] = Variable<DateTime>(removalDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BatteriesCompanion toCompanion(bool nullToAbsent) {
    return BatteriesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      brand: Value(brand),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      capacityAh: capacityAh == null && nullToAbsent
          ? const Value.absent()
          : Value(capacityAh),
      installedDate: Value(installedDate),
      warrantyExpiry: warrantyExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(warrantyExpiry),
      removalDate: removalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(removalDate),
      createdAt: Value(createdAt),
    );
  }

  factory Battery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Battery(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      brand: serializer.fromJson<String>(json['brand']),
      model: serializer.fromJson<String?>(json['model']),
      capacityAh: serializer.fromJson<int?>(json['capacityAh']),
      installedDate: serializer.fromJson<DateTime>(json['installedDate']),
      warrantyExpiry: serializer.fromJson<DateTime?>(json['warrantyExpiry']),
      removalDate: serializer.fromJson<DateTime?>(json['removalDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'brand': serializer.toJson<String>(brand),
      'model': serializer.toJson<String?>(model),
      'capacityAh': serializer.toJson<int?>(capacityAh),
      'installedDate': serializer.toJson<DateTime>(installedDate),
      'warrantyExpiry': serializer.toJson<DateTime?>(warrantyExpiry),
      'removalDate': serializer.toJson<DateTime?>(removalDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Battery copyWith({
    int? id,
    int? vehicleId,
    String? brand,
    Value<String?> model = const Value.absent(),
    Value<int?> capacityAh = const Value.absent(),
    DateTime? installedDate,
    Value<DateTime?> warrantyExpiry = const Value.absent(),
    Value<DateTime?> removalDate = const Value.absent(),
    DateTime? createdAt,
  }) => Battery(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    brand: brand ?? this.brand,
    model: model.present ? model.value : this.model,
    capacityAh: capacityAh.present ? capacityAh.value : this.capacityAh,
    installedDate: installedDate ?? this.installedDate,
    warrantyExpiry: warrantyExpiry.present
        ? warrantyExpiry.value
        : this.warrantyExpiry,
    removalDate: removalDate.present ? removalDate.value : this.removalDate,
    createdAt: createdAt ?? this.createdAt,
  );
  Battery copyWithCompanion(BatteriesCompanion data) {
    return Battery(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      brand: data.brand.present ? data.brand.value : this.brand,
      model: data.model.present ? data.model.value : this.model,
      capacityAh: data.capacityAh.present
          ? data.capacityAh.value
          : this.capacityAh,
      installedDate: data.installedDate.present
          ? data.installedDate.value
          : this.installedDate,
      warrantyExpiry: data.warrantyExpiry.present
          ? data.warrantyExpiry.value
          : this.warrantyExpiry,
      removalDate: data.removalDate.present
          ? data.removalDate.value
          : this.removalDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Battery(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('capacityAh: $capacityAh, ')
          ..write('installedDate: $installedDate, ')
          ..write('warrantyExpiry: $warrantyExpiry, ')
          ..write('removalDate: $removalDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    brand,
    model,
    capacityAh,
    installedDate,
    warrantyExpiry,
    removalDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Battery &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.brand == this.brand &&
          other.model == this.model &&
          other.capacityAh == this.capacityAh &&
          other.installedDate == this.installedDate &&
          other.warrantyExpiry == this.warrantyExpiry &&
          other.removalDate == this.removalDate &&
          other.createdAt == this.createdAt);
}

class BatteriesCompanion extends UpdateCompanion<Battery> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> brand;
  final Value<String?> model;
  final Value<int?> capacityAh;
  final Value<DateTime> installedDate;
  final Value<DateTime?> warrantyExpiry;
  final Value<DateTime?> removalDate;
  final Value<DateTime> createdAt;
  const BatteriesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.brand = const Value.absent(),
    this.model = const Value.absent(),
    this.capacityAh = const Value.absent(),
    this.installedDate = const Value.absent(),
    this.warrantyExpiry = const Value.absent(),
    this.removalDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BatteriesCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String brand,
    this.model = const Value.absent(),
    this.capacityAh = const Value.absent(),
    required DateTime installedDate,
    this.warrantyExpiry = const Value.absent(),
    this.removalDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       brand = Value(brand),
       installedDate = Value(installedDate);
  static Insertable<Battery> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? brand,
    Expression<String>? model,
    Expression<int>? capacityAh,
    Expression<DateTime>? installedDate,
    Expression<DateTime>? warrantyExpiry,
    Expression<DateTime>? removalDate,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
      if (capacityAh != null) 'capacity_ah': capacityAh,
      if (installedDate != null) 'installed_date': installedDate,
      if (warrantyExpiry != null) 'warranty_expiry': warrantyExpiry,
      if (removalDate != null) 'removal_date': removalDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BatteriesCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? brand,
    Value<String?>? model,
    Value<int?>? capacityAh,
    Value<DateTime>? installedDate,
    Value<DateTime?>? warrantyExpiry,
    Value<DateTime?>? removalDate,
    Value<DateTime>? createdAt,
  }) {
    return BatteriesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      capacityAh: capacityAh ?? this.capacityAh,
      installedDate: installedDate ?? this.installedDate,
      warrantyExpiry: warrantyExpiry ?? this.warrantyExpiry,
      removalDate: removalDate ?? this.removalDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (capacityAh.present) {
      map['capacity_ah'] = Variable<int>(capacityAh.value);
    }
    if (installedDate.present) {
      map['installed_date'] = Variable<DateTime>(installedDate.value);
    }
    if (warrantyExpiry.present) {
      map['warranty_expiry'] = Variable<DateTime>(warrantyExpiry.value);
    }
    if (removalDate.present) {
      map['removal_date'] = Variable<DateTime>(removalDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BatteriesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('brand: $brand, ')
          ..write('model: $model, ')
          ..write('capacityAh: $capacityAh, ')
          ..write('installedDate: $installedDate, ')
          ..write('warrantyExpiry: $warrantyExpiry, ')
          ..write('removalDate: $removalDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WarrantiesTable extends Warranties
    with TableInfo<$WarrantiesTable, Warranty> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WarrantiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _warrantyTypeMeta = const VerificationMeta(
    'warrantyType',
  );
  @override
  late final GeneratedColumn<String> warrantyType = GeneratedColumn<String>(
    'warranty_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    defaultValue: const Constant(WarrantyStatus.active),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    warrantyType,
    provider,
    description,
    startDate,
    expiryDate,
    status,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'warranties';
  @override
  VerificationContext validateIntegrity(
    Insertable<Warranty> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('warranty_type')) {
      context.handle(
        _warrantyTypeMeta,
        warrantyType.isAcceptableOrUnknown(
          data['warranty_type']!,
          _warrantyTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warrantyTypeMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Warranty map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Warranty(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      warrantyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warranty_type'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WarrantiesTable createAlias(String alias) {
    return $WarrantiesTable(attachedDatabase, alias);
  }
}

class Warranty extends DataClass implements Insertable<Warranty> {
  final int id;
  final int vehicleId;
  final String warrantyType;
  final String? provider;
  final String? description;
  final DateTime startDate;
  final DateTime expiryDate;
  final String status;
  final String? notes;
  final DateTime createdAt;
  const Warranty({
    required this.id,
    required this.vehicleId,
    required this.warrantyType,
    this.provider,
    this.description,
    required this.startDate,
    required this.expiryDate,
    required this.status,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['warranty_type'] = Variable<String>(warrantyType);
    if (!nullToAbsent || provider != null) {
      map['provider'] = Variable<String>(provider);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    map['expiry_date'] = Variable<DateTime>(expiryDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WarrantiesCompanion toCompanion(bool nullToAbsent) {
    return WarrantiesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      warrantyType: Value(warrantyType),
      provider: provider == null && nullToAbsent
          ? const Value.absent()
          : Value(provider),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      startDate: Value(startDate),
      expiryDate: Value(expiryDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Warranty.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Warranty(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      warrantyType: serializer.fromJson<String>(json['warrantyType']),
      provider: serializer.fromJson<String?>(json['provider']),
      description: serializer.fromJson<String?>(json['description']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      expiryDate: serializer.fromJson<DateTime>(json['expiryDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'warrantyType': serializer.toJson<String>(warrantyType),
      'provider': serializer.toJson<String?>(provider),
      'description': serializer.toJson<String?>(description),
      'startDate': serializer.toJson<DateTime>(startDate),
      'expiryDate': serializer.toJson<DateTime>(expiryDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Warranty copyWith({
    int? id,
    int? vehicleId,
    String? warrantyType,
    Value<String?> provider = const Value.absent(),
    Value<String?> description = const Value.absent(),
    DateTime? startDate,
    DateTime? expiryDate,
    String? status,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => Warranty(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    warrantyType: warrantyType ?? this.warrantyType,
    provider: provider.present ? provider.value : this.provider,
    description: description.present ? description.value : this.description,
    startDate: startDate ?? this.startDate,
    expiryDate: expiryDate ?? this.expiryDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  Warranty copyWithCompanion(WarrantiesCompanion data) {
    return Warranty(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      warrantyType: data.warrantyType.present
          ? data.warrantyType.value
          : this.warrantyType,
      provider: data.provider.present ? data.provider.value : this.provider,
      description: data.description.present
          ? data.description.value
          : this.description,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Warranty(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('warrantyType: $warrantyType, ')
          ..write('provider: $provider, ')
          ..write('description: $description, ')
          ..write('startDate: $startDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    warrantyType,
    provider,
    description,
    startDate,
    expiryDate,
    status,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Warranty &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.warrantyType == this.warrantyType &&
          other.provider == this.provider &&
          other.description == this.description &&
          other.startDate == this.startDate &&
          other.expiryDate == this.expiryDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class WarrantiesCompanion extends UpdateCompanion<Warranty> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> warrantyType;
  final Value<String?> provider;
  final Value<String?> description;
  final Value<DateTime> startDate;
  final Value<DateTime> expiryDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const WarrantiesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.warrantyType = const Value.absent(),
    this.provider = const Value.absent(),
    this.description = const Value.absent(),
    this.startDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WarrantiesCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String warrantyType,
    this.provider = const Value.absent(),
    this.description = const Value.absent(),
    required DateTime startDate,
    required DateTime expiryDate,
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       warrantyType = Value(warrantyType),
       startDate = Value(startDate),
       expiryDate = Value(expiryDate);
  static Insertable<Warranty> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? warrantyType,
    Expression<String>? provider,
    Expression<String>? description,
    Expression<DateTime>? startDate,
    Expression<DateTime>? expiryDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (warrantyType != null) 'warranty_type': warrantyType,
      if (provider != null) 'provider': provider,
      if (description != null) 'description': description,
      if (startDate != null) 'start_date': startDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WarrantiesCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? warrantyType,
    Value<String?>? provider,
    Value<String?>? description,
    Value<DateTime>? startDate,
    Value<DateTime>? expiryDate,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return WarrantiesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      warrantyType: warrantyType ?? this.warrantyType,
      provider: provider ?? this.provider,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (warrantyType.present) {
      map['warranty_type'] = Variable<String>(warrantyType.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WarrantiesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('warrantyType: $warrantyType, ')
          ..write('provider: $provider, ')
          ..write('description: $description, ')
          ..write('startDate: $startDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InsurancesTable extends Insurances
    with TableInfo<$InsurancesTable, Insurance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsurancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _insuranceTypeMeta = const VerificationMeta(
    'insuranceType',
  );
  @override
  late final GeneratedColumn<String> insuranceType = GeneratedColumn<String>(
    'insurance_type',
    aliasedName,
    false,
    check: () => insuranceType.isIn(InsuranceType.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _policyNumberMeta = const VerificationMeta(
    'policyNumber',
  );
  @override
  late final GeneratedColumn<String> policyNumber = GeneratedColumn<String>(
    'policy_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleDetailsMeta = const VerificationMeta(
    'vehicleDetails',
  );
  @override
  late final GeneratedColumn<String> vehicleDetails = GeneratedColumn<String>(
    'vehicle_details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    check: () => status.isIn(InsuranceStatus.all),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(InsuranceStatus.active),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _premiumMeta = const VerificationMeta(
    'premium',
  );
  @override
  late final GeneratedColumn<double> premium = GeneratedColumn<double>(
    'premium',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    insuranceType,
    provider,
    policyNumber,
    vehicleDetails,
    startDate,
    expiryDate,
    status,
    notes,
    createdAt,
    premium,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insurances';
  @override
  VerificationContext validateIntegrity(
    Insertable<Insurance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('insurance_type')) {
      context.handle(
        _insuranceTypeMeta,
        insuranceType.isAcceptableOrUnknown(
          data['insurance_type']!,
          _insuranceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_insuranceTypeMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('policy_number')) {
      context.handle(
        _policyNumberMeta,
        policyNumber.isAcceptableOrUnknown(
          data['policy_number']!,
          _policyNumberMeta,
        ),
      );
    }
    if (data.containsKey('vehicle_details')) {
      context.handle(
        _vehicleDetailsMeta,
        vehicleDetails.isAcceptableOrUnknown(
          data['vehicle_details']!,
          _vehicleDetailsMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('premium')) {
      context.handle(
        _premiumMeta,
        premium.isAcceptableOrUnknown(data['premium']!, _premiumMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Insurance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Insurance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      insuranceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}insurance_type'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      ),
      policyNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_number'],
      ),
      vehicleDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_details'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      premium: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}premium'],
      ),
    );
  }

  @override
  $InsurancesTable createAlias(String alias) {
    return $InsurancesTable(attachedDatabase, alias);
  }
}

class Insurance extends DataClass implements Insertable<Insurance> {
  final int id;
  final int vehicleId;

  /// One of [InsuranceType], enforced by a CHECK constraint.
  final String insuranceType;

  /// Insurance company.
  final String? provider;
  final String? policyNumber;

  /// Free text such as the licence plate or chassis number on the policy.
  final String? vehicleDetails;
  final DateTime startDate;
  final DateTime expiryDate;

  /// One of [InsuranceStatus], enforced by a CHECK constraint.
  final String status;
  final String? notes;
  final DateTime createdAt;

  /// Premium paid for this policy in local currency (schema v11, optional).
  final double? premium;
  const Insurance({
    required this.id,
    required this.vehicleId,
    required this.insuranceType,
    this.provider,
    this.policyNumber,
    this.vehicleDetails,
    required this.startDate,
    required this.expiryDate,
    required this.status,
    this.notes,
    required this.createdAt,
    this.premium,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['insurance_type'] = Variable<String>(insuranceType);
    if (!nullToAbsent || provider != null) {
      map['provider'] = Variable<String>(provider);
    }
    if (!nullToAbsent || policyNumber != null) {
      map['policy_number'] = Variable<String>(policyNumber);
    }
    if (!nullToAbsent || vehicleDetails != null) {
      map['vehicle_details'] = Variable<String>(vehicleDetails);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    map['expiry_date'] = Variable<DateTime>(expiryDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || premium != null) {
      map['premium'] = Variable<double>(premium);
    }
    return map;
  }

  InsuranceCompanion toCompanion(bool nullToAbsent) {
    return InsuranceCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      insuranceType: Value(insuranceType),
      provider: provider == null && nullToAbsent
          ? const Value.absent()
          : Value(provider),
      policyNumber: policyNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(policyNumber),
      vehicleDetails: vehicleDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(vehicleDetails),
      startDate: Value(startDate),
      expiryDate: Value(expiryDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      premium: premium == null && nullToAbsent
          ? const Value.absent()
          : Value(premium),
    );
  }

  factory Insurance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Insurance(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      insuranceType: serializer.fromJson<String>(json['insuranceType']),
      provider: serializer.fromJson<String?>(json['provider']),
      policyNumber: serializer.fromJson<String?>(json['policyNumber']),
      vehicleDetails: serializer.fromJson<String?>(json['vehicleDetails']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      expiryDate: serializer.fromJson<DateTime>(json['expiryDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      premium: serializer.fromJson<double?>(json['premium']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'insuranceType': serializer.toJson<String>(insuranceType),
      'provider': serializer.toJson<String?>(provider),
      'policyNumber': serializer.toJson<String?>(policyNumber),
      'vehicleDetails': serializer.toJson<String?>(vehicleDetails),
      'startDate': serializer.toJson<DateTime>(startDate),
      'expiryDate': serializer.toJson<DateTime>(expiryDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'premium': serializer.toJson<double?>(premium),
    };
  }

  Insurance copyWith({
    int? id,
    int? vehicleId,
    String? insuranceType,
    Value<String?> provider = const Value.absent(),
    Value<String?> policyNumber = const Value.absent(),
    Value<String?> vehicleDetails = const Value.absent(),
    DateTime? startDate,
    DateTime? expiryDate,
    String? status,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    Value<double?> premium = const Value.absent(),
  }) => Insurance(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    insuranceType: insuranceType ?? this.insuranceType,
    provider: provider.present ? provider.value : this.provider,
    policyNumber: policyNumber.present ? policyNumber.value : this.policyNumber,
    vehicleDetails: vehicleDetails.present
        ? vehicleDetails.value
        : this.vehicleDetails,
    startDate: startDate ?? this.startDate,
    expiryDate: expiryDate ?? this.expiryDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    premium: premium.present ? premium.value : this.premium,
  );
  Insurance copyWithCompanion(InsuranceCompanion data) {
    return Insurance(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      insuranceType: data.insuranceType.present
          ? data.insuranceType.value
          : this.insuranceType,
      provider: data.provider.present ? data.provider.value : this.provider,
      policyNumber: data.policyNumber.present
          ? data.policyNumber.value
          : this.policyNumber,
      vehicleDetails: data.vehicleDetails.present
          ? data.vehicleDetails.value
          : this.vehicleDetails,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      premium: data.premium.present ? data.premium.value : this.premium,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Insurance(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('insuranceType: $insuranceType, ')
          ..write('provider: $provider, ')
          ..write('policyNumber: $policyNumber, ')
          ..write('vehicleDetails: $vehicleDetails, ')
          ..write('startDate: $startDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('premium: $premium')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    insuranceType,
    provider,
    policyNumber,
    vehicleDetails,
    startDate,
    expiryDate,
    status,
    notes,
    createdAt,
    premium,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Insurance &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.insuranceType == this.insuranceType &&
          other.provider == this.provider &&
          other.policyNumber == this.policyNumber &&
          other.vehicleDetails == this.vehicleDetails &&
          other.startDate == this.startDate &&
          other.expiryDate == this.expiryDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.premium == this.premium);
}

class InsuranceCompanion extends UpdateCompanion<Insurance> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> insuranceType;
  final Value<String?> provider;
  final Value<String?> policyNumber;
  final Value<String?> vehicleDetails;
  final Value<DateTime> startDate;
  final Value<DateTime> expiryDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<double?> premium;
  const InsuranceCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.insuranceType = const Value.absent(),
    this.provider = const Value.absent(),
    this.policyNumber = const Value.absent(),
    this.vehicleDetails = const Value.absent(),
    this.startDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.premium = const Value.absent(),
  });
  InsuranceCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String insuranceType,
    this.provider = const Value.absent(),
    this.policyNumber = const Value.absent(),
    this.vehicleDetails = const Value.absent(),
    required DateTime startDate,
    required DateTime expiryDate,
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.premium = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       insuranceType = Value(insuranceType),
       startDate = Value(startDate),
       expiryDate = Value(expiryDate);
  static Insertable<Insurance> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? insuranceType,
    Expression<String>? provider,
    Expression<String>? policyNumber,
    Expression<String>? vehicleDetails,
    Expression<DateTime>? startDate,
    Expression<DateTime>? expiryDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<double>? premium,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (insuranceType != null) 'insurance_type': insuranceType,
      if (provider != null) 'provider': provider,
      if (policyNumber != null) 'policy_number': policyNumber,
      if (vehicleDetails != null) 'vehicle_details': vehicleDetails,
      if (startDate != null) 'start_date': startDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (premium != null) 'premium': premium,
    });
  }

  InsuranceCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? insuranceType,
    Value<String?>? provider,
    Value<String?>? policyNumber,
    Value<String?>? vehicleDetails,
    Value<DateTime>? startDate,
    Value<DateTime>? expiryDate,
    Value<String>? status,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<double?>? premium,
  }) {
    return InsuranceCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      insuranceType: insuranceType ?? this.insuranceType,
      provider: provider ?? this.provider,
      policyNumber: policyNumber ?? this.policyNumber,
      vehicleDetails: vehicleDetails ?? this.vehicleDetails,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      premium: premium ?? this.premium,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (insuranceType.present) {
      map['insurance_type'] = Variable<String>(insuranceType.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (policyNumber.present) {
      map['policy_number'] = Variable<String>(policyNumber.value);
    }
    if (vehicleDetails.present) {
      map['vehicle_details'] = Variable<String>(vehicleDetails.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (premium.present) {
      map['premium'] = Variable<double>(premium.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('insuranceType: $insuranceType, ')
          ..write('provider: $provider, ')
          ..write('policyNumber: $policyNumber, ')
          ..write('vehicleDetails: $vehicleDetails, ')
          ..write('startDate: $startDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('premium: $premium')
          ..write(')'))
        .toString();
  }
}

class $RoadTaxesTable extends RoadTaxes
    with TableInfo<$RoadTaxesTable, RoadTax> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoadTaxesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<int> vehicleId = GeneratedColumn<int>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roadTaxTypeMeta = const VerificationMeta(
    'roadTaxType',
  );
  @override
  late final GeneratedColumn<String> roadTaxType = GeneratedColumn<String>(
    'road_tax_type',
    aliasedName,
    false,
    check: () => roadTaxType.isIn(RoadTaxType.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiptNumberMeta = const VerificationMeta(
    'receiptNumber',
  );
  @override
  late final GeneratedColumn<String> receiptNumber = GeneratedColumn<String>(
    'receipt_number',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    roadTaxType,
    expiryDate,
    receiptNumber,
    notes,
    createdAt,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'road_taxes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoadTax> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('road_tax_type')) {
      context.handle(
        _roadTaxTypeMeta,
        roadTaxType.isAcceptableOrUnknown(
          data['road_tax_type']!,
          _roadTaxTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_roadTaxTypeMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
    }
    if (data.containsKey('receipt_number')) {
      context.handle(
        _receiptNumberMeta,
        receiptNumber.isAcceptableOrUnknown(
          data['receipt_number']!,
          _receiptNumberMeta,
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
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoadTax map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoadTax(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vehicle_id'],
      )!,
      roadTaxType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}road_tax_type'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      )!,
      receiptNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_number'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $RoadTaxesTable createAlias(String alias) {
    return $RoadTaxesTable(attachedDatabase, alias);
  }
}

class RoadTax extends DataClass implements Insertable<RoadTax> {
  final int id;
  final int vehicleId;

  /// One of [RoadTaxType], enforced by a CHECK constraint.
  final String roadTaxType;

  /// When the road tax expires.
  final DateTime expiryDate;

  /// Receipt / payment reference (optional).
  final String? receiptNumber;

  /// Free text notes (optional).
  final String? notes;
  final DateTime createdAt;

  /// Amount paid in local currency (schema v11, optional).
  final double? amount;
  const RoadTax({
    required this.id,
    required this.vehicleId,
    required this.roadTaxType,
    required this.expiryDate,
    this.receiptNumber,
    this.notes,
    required this.createdAt,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vehicle_id'] = Variable<int>(vehicleId);
    map['road_tax_type'] = Variable<String>(roadTaxType);
    map['expiry_date'] = Variable<DateTime>(expiryDate);
    if (!nullToAbsent || receiptNumber != null) {
      map['receipt_number'] = Variable<String>(receiptNumber);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    return map;
  }

  RoadTaxCompanion toCompanion(bool nullToAbsent) {
    return RoadTaxCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      roadTaxType: Value(roadTaxType),
      expiryDate: Value(expiryDate),
      receiptNumber: receiptNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptNumber),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory RoadTax.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoadTax(
      id: serializer.fromJson<int>(json['id']),
      vehicleId: serializer.fromJson<int>(json['vehicleId']),
      roadTaxType: serializer.fromJson<String>(json['roadTaxType']),
      expiryDate: serializer.fromJson<DateTime>(json['expiryDate']),
      receiptNumber: serializer.fromJson<String?>(json['receiptNumber']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      amount: serializer.fromJson<double?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vehicleId': serializer.toJson<int>(vehicleId),
      'roadTaxType': serializer.toJson<String>(roadTaxType),
      'expiryDate': serializer.toJson<DateTime>(expiryDate),
      'receiptNumber': serializer.toJson<String?>(receiptNumber),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'amount': serializer.toJson<double?>(amount),
    };
  }

  RoadTax copyWith({
    int? id,
    int? vehicleId,
    String? roadTaxType,
    DateTime? expiryDate,
    Value<String?> receiptNumber = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    Value<double?> amount = const Value.absent(),
  }) => RoadTax(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    roadTaxType: roadTaxType ?? this.roadTaxType,
    expiryDate: expiryDate ?? this.expiryDate,
    receiptNumber: receiptNumber.present
        ? receiptNumber.value
        : this.receiptNumber,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    amount: amount.present ? amount.value : this.amount,
  );
  RoadTax copyWithCompanion(RoadTaxCompanion data) {
    return RoadTax(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      roadTaxType: data.roadTaxType.present
          ? data.roadTaxType.value
          : this.roadTaxType,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      receiptNumber: data.receiptNumber.present
          ? data.receiptNumber.value
          : this.receiptNumber,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoadTax(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('roadTaxType: $roadTaxType, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    roadTaxType,
    expiryDate,
    receiptNumber,
    notes,
    createdAt,
    amount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoadTax &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.roadTaxType == this.roadTaxType &&
          other.expiryDate == this.expiryDate &&
          other.receiptNumber == this.receiptNumber &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.amount == this.amount);
}

class RoadTaxCompanion extends UpdateCompanion<RoadTax> {
  final Value<int> id;
  final Value<int> vehicleId;
  final Value<String> roadTaxType;
  final Value<DateTime> expiryDate;
  final Value<String?> receiptNumber;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<double?> amount;
  const RoadTaxCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.roadTaxType = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.receiptNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.amount = const Value.absent(),
  });
  RoadTaxCompanion.insert({
    this.id = const Value.absent(),
    required int vehicleId,
    required String roadTaxType,
    required DateTime expiryDate,
    this.receiptNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.amount = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       roadTaxType = Value(roadTaxType),
       expiryDate = Value(expiryDate);
  static Insertable<RoadTax> custom({
    Expression<int>? id,
    Expression<int>? vehicleId,
    Expression<String>? roadTaxType,
    Expression<DateTime>? expiryDate,
    Expression<String>? receiptNumber,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (roadTaxType != null) 'road_tax_type': roadTaxType,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (receiptNumber != null) 'receipt_number': receiptNumber,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (amount != null) 'amount': amount,
    });
  }

  RoadTaxCompanion copyWith({
    Value<int>? id,
    Value<int>? vehicleId,
    Value<String>? roadTaxType,
    Value<DateTime>? expiryDate,
    Value<String?>? receiptNumber,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<double?>? amount,
  }) {
    return RoadTaxCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      roadTaxType: roadTaxType ?? this.roadTaxType,
      expiryDate: expiryDate ?? this.expiryDate,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<int>(vehicleId.value);
    }
    if (roadTaxType.present) {
      map['road_tax_type'] = Variable<String>(roadTaxType.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (receiptNumber.present) {
      map['receipt_number'] = Variable<String>(receiptNumber.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoadTaxCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('roadTaxType: $roadTaxType, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('receiptNumber: $receiptNumber, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $FuelLogsTable fuelLogs = $FuelLogsTable(this);
  late final $ServiceVisitsTable serviceVisits = $ServiceVisitsTable(this);
  late final $TyresTable tyres = $TyresTable(this);
  late final $BatteriesTable batteries = $BatteriesTable(this);
  late final $WarrantiesTable warranties = $WarrantiesTable(this);
  late final $InsurancesTable insurances = $InsurancesTable(this);
  late final $RoadTaxesTable roadTaxes = $RoadTaxesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    fuelLogs,
    serviceVisits,
    tyres,
    batteries,
    warranties,
    insurances,
    roadTaxes,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('service_visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tyres', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('batteries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('warranties', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('insurances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('road_taxes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  Value<int> id,
  required String make,
  required String model,
  Value<int?> year,
  required String plate,
  Value<String?> nickname,
  Value<String> fuelType,
  Value<int> odometerKm,
  Value<DateTime?> odometerUpdatedAt,
  Value<DateTime> createdAt,
  Value<String?> paintName,
  Value<int?> paintArgb,
  Value<String> tintSource,
  Value<int?> customTintArgb,
  Value<int> serviceIntervalKm,
  Value<int> serviceIntervalMonths,
  Value<String> vehicleType,
  Value<String?> odometerBox,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<int> id,
  Value<String> make,
  Value<String> model,
  Value<int?> year,
  Value<String> plate,
  Value<String?> nickname,
  Value<String> fuelType,
  Value<int> odometerKm,
  Value<DateTime?> odometerUpdatedAt,
  Value<DateTime> createdAt,
  Value<String?> paintName,
  Value<int?> paintArgb,
  Value<String> tintSource,
  Value<int?> customTintArgb,
  Value<int> serviceIntervalKm,
  Value<int> serviceIntervalMonths,
  Value<String> vehicleType,
  Value<String?> odometerBox,
});

final class $$VehiclesTableReferences
    extends BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle> {
  $$VehiclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FuelLogsTable, List<FuelLog>> _fuelLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.fuelLogs,
    aliasName: 'vehicles__id__fuel_logs__vehicle_id',
  );

  $$FuelLogsTableProcessedTableManager get fuelLogsRefs {
    final manager = $$FuelLogsTableTableManager(
      $_db,
      $_db.fuelLogs,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ServiceVisitsTable, List<ServiceVisit>>
  _serviceVisitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.serviceVisits,
    aliasName: 'vehicles__id__service_visits__vehicle_id',
  );

  $$ServiceVisitsTableProcessedTableManager get serviceVisitsRefs {
    final manager = $$ServiceVisitsTableTableManager(
      $_db,
      $_db.serviceVisits,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_serviceVisitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TyresTable, List<Tyre>> _tyresRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tyres,
    aliasName: 'vehicles__id__tyres__vehicle_id',
  );

  $$TyresTableProcessedTableManager get tyresRefs {
    final manager = $$TyresTableTableManager(
      $_db,
      $_db.tyres,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tyresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BatteriesTable, List<Battery>>
  _batteriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.batteries,
    aliasName: 'vehicles__id__batteries__vehicle_id',
  );

  $$BatteriesTableProcessedTableManager get batteriesRefs {
    final manager = $$BatteriesTableTableManager(
      $_db,
      $_db.batteries,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_batteriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WarrantiesTable, List<Warranty>>
  _warrantiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.warranties,
    aliasName: 'vehicles__id__warranties__vehicle_id',
  );

  $$WarrantiesTableProcessedTableManager get warrantiesRefs {
    final manager = $$WarrantiesTableTableManager(
      $_db,
      $_db.warranties,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_warrantiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InsurancesTable, List<Insurance>>
  _insurancesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.insurances,
    aliasName: 'vehicles__id__insurances__vehicle_id',
  );

  $$InsurancesTableProcessedTableManager get insurancesRefs {
    final manager = $$InsurancesTableTableManager(
      $_db,
      $_db.insurances,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_insurancesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoadTaxesTable, List<RoadTax>>
  _roadTaxesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.roadTaxes,
    aliasName: 'vehicles__id__road_taxes__vehicle_id',
  );

  $$RoadTaxesTableProcessedTableManager get roadTaxesRefs {
    final manager = $$RoadTaxesTableTableManager(
      $_db,
      $_db.roadTaxes,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_roadTaxesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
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

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get odometerUpdatedAt => $composableBuilder(
    column: $table.odometerUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paintName => $composableBuilder(
    column: $table.paintName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paintArgb => $composableBuilder(
    column: $table.paintArgb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tintSource => $composableBuilder(
    column: $table.tintSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customTintArgb => $composableBuilder(
    column: $table.customTintArgb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceIntervalKm => $composableBuilder(
    column: $table.serviceIntervalKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceIntervalMonths => $composableBuilder(
    column: $table.serviceIntervalMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleType => $composableBuilder(
    column: $table.vehicleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get odometerBox => $composableBuilder(
    column: $table.odometerBox,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> fuelLogsRefs(
    Expression<bool> Function($$FuelLogsTableFilterComposer f) f,
  ) {
    final $$FuelLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelLogs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelLogsTableFilterComposer(
            $db: $db,
            $table: $db.fuelLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> serviceVisitsRefs(
    Expression<bool> Function($$ServiceVisitsTableFilterComposer f) f,
  ) {
    final $$ServiceVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceVisits,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceVisitsTableFilterComposer(
            $db: $db,
            $table: $db.serviceVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tyresRefs(
    Expression<bool> Function($$TyresTableFilterComposer f) f,
  ) {
    final $$TyresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tyres,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TyresTableFilterComposer(
            $db: $db,
            $table: $db.tyres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> batteriesRefs(
    Expression<bool> Function($$BatteriesTableFilterComposer f) f,
  ) {
    final $$BatteriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.batteries,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatteriesTableFilterComposer(
            $db: $db,
            $table: $db.batteries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> warrantiesRefs(
    Expression<bool> Function($$WarrantiesTableFilterComposer f) f,
  ) {
    final $$WarrantiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.warranties,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WarrantiesTableFilterComposer(
            $db: $db,
            $table: $db.warranties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> insurancesRefs(
    Expression<bool> Function($$InsurancesTableFilterComposer f) f,
  ) {
    final $$InsurancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insurances,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsurancesTableFilterComposer(
            $db: $db,
            $table: $db.insurances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> roadTaxesRefs(
    Expression<bool> Function($$RoadTaxesTableFilterComposer f) f,
  ) {
    final $$RoadTaxesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roadTaxes,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoadTaxesTableFilterComposer(
            $db: $db,
            $table: $db.roadTaxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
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

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get odometerUpdatedAt => $composableBuilder(
    column: $table.odometerUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paintName => $composableBuilder(
    column: $table.paintName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paintArgb => $composableBuilder(
    column: $table.paintArgb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tintSource => $composableBuilder(
    column: $table.tintSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customTintArgb => $composableBuilder(
    column: $table.customTintArgb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceIntervalKm => $composableBuilder(
    column: $table.serviceIntervalKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceIntervalMonths => $composableBuilder(
    column: $table.serviceIntervalMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleType => $composableBuilder(
    column: $table.vehicleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get odometerBox => $composableBuilder(
    column: $table.odometerBox,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get plate =>
      $composableBuilder(column: $table.plate, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get fuelType =>
      $composableBuilder(column: $table.fuelType, builder: (column) => column);

  GeneratedColumn<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get odometerUpdatedAt => $composableBuilder(
    column: $table.odometerUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get paintName =>
      $composableBuilder(column: $table.paintName, builder: (column) => column);

  GeneratedColumn<int> get paintArgb =>
      $composableBuilder(column: $table.paintArgb, builder: (column) => column);

  GeneratedColumn<String> get tintSource => $composableBuilder(
    column: $table.tintSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get customTintArgb => $composableBuilder(
    column: $table.customTintArgb,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceIntervalKm => $composableBuilder(
    column: $table.serviceIntervalKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceIntervalMonths => $composableBuilder(
    column: $table.serviceIntervalMonths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vehicleType => $composableBuilder(
    column: $table.vehicleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get odometerBox => $composableBuilder(
    column: $table.odometerBox,
    builder: (column) => column,
  );

  Expression<T> fuelLogsRefs<T extends Object>(
    Expression<T> Function($$FuelLogsTableAnnotationComposer a) f,
  ) {
    final $$FuelLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelLogs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.fuelLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> serviceVisitsRefs<T extends Object>(
    Expression<T> Function($$ServiceVisitsTableAnnotationComposer a) f,
  ) {
    final $$ServiceVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceVisits,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.serviceVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tyresRefs<T extends Object>(
    Expression<T> Function($$TyresTableAnnotationComposer a) f,
  ) {
    final $$TyresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tyres,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TyresTableAnnotationComposer(
            $db: $db,
            $table: $db.tyres,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> batteriesRefs<T extends Object>(
    Expression<T> Function($$BatteriesTableAnnotationComposer a) f,
  ) {
    final $$BatteriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.batteries,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatteriesTableAnnotationComposer(
            $db: $db,
            $table: $db.batteries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> warrantiesRefs<T extends Object>(
    Expression<T> Function($$WarrantiesTableAnnotationComposer a) f,
  ) {
    final $$WarrantiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.warranties,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WarrantiesTableAnnotationComposer(
            $db: $db,
            $table: $db.warranties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> insurancesRefs<T extends Object>(
    Expression<T> Function($$InsurancesTableAnnotationComposer a) f,
  ) {
    final $$InsurancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.insurances,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InsurancesTableAnnotationComposer(
            $db: $db,
            $table: $db.insurances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> roadTaxesRefs<T extends Object>(
    Expression<T> Function($$RoadTaxesTableAnnotationComposer a) f,
  ) {
    final $$RoadTaxesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.roadTaxes,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoadTaxesTableAnnotationComposer(
            $db: $db,
            $table: $db.roadTaxes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          Vehicle,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (Vehicle, $$VehiclesTableReferences),
          Vehicle,
          PrefetchHooks Function({
            bool fuelLogsRefs,
            bool serviceVisitsRefs,
            bool tyresRefs,
            bool batteriesRefs,
            bool warrantiesRefs,
            bool insurancesRefs,
            bool roadTaxesRefs,
          })
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> plate = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<String> fuelType = const Value.absent(),
                Value<int> odometerKm = const Value.absent(),
                Value<DateTime?> odometerUpdatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> paintName = const Value.absent(),
                Value<int?> paintArgb = const Value.absent(),
                Value<String> tintSource = const Value.absent(),
                Value<int?> customTintArgb = const Value.absent(),
                Value<int> serviceIntervalKm = const Value.absent(),
                Value<int> serviceIntervalMonths = const Value.absent(),
                Value<String> vehicleType = const Value.absent(),
                Value<String?> odometerBox = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                make: make,
                model: model,
                year: year,
                plate: plate,
                nickname: nickname,
                fuelType: fuelType,
                odometerKm: odometerKm,
                odometerUpdatedAt: odometerUpdatedAt,
                createdAt: createdAt,
                paintName: paintName,
                paintArgb: paintArgb,
                tintSource: tintSource,
                customTintArgb: customTintArgb,
                serviceIntervalKm: serviceIntervalKm,
                serviceIntervalMonths: serviceIntervalMonths,
                vehicleType: vehicleType,
                odometerBox: odometerBox,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String make,
                required String model,
                Value<int?> year = const Value.absent(),
                required String plate,
                Value<String?> nickname = const Value.absent(),
                Value<String> fuelType = const Value.absent(),
                Value<int> odometerKm = const Value.absent(),
                Value<DateTime?> odometerUpdatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> paintName = const Value.absent(),
                Value<int?> paintArgb = const Value.absent(),
                Value<String> tintSource = const Value.absent(),
                Value<int?> customTintArgb = const Value.absent(),
                Value<int> serviceIntervalKm = const Value.absent(),
                Value<int> serviceIntervalMonths = const Value.absent(),
                Value<String> vehicleType = const Value.absent(),
                Value<String?> odometerBox = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                make: make,
                model: model,
                year: year,
                plate: plate,
                nickname: nickname,
                fuelType: fuelType,
                odometerKm: odometerKm,
                odometerUpdatedAt: odometerUpdatedAt,
                createdAt: createdAt,
                paintName: paintName,
                paintArgb: paintArgb,
                tintSource: tintSource,
                customTintArgb: customTintArgb,
                serviceIntervalKm: serviceIntervalKm,
                serviceIntervalMonths: serviceIntervalMonths,
                vehicleType: vehicleType,
                odometerBox: odometerBox,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, Vehicle>(table),
                  $$VehiclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fuelLogsRefs = false,
                serviceVisitsRefs = false,
                tyresRefs = false,
                batteriesRefs = false,
                warrantiesRefs = false,
                insurancesRefs = false,
                roadTaxesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fuelLogsRefs) db.fuelLogs,
                    if (serviceVisitsRefs) db.serviceVisits,
                    if (tyresRefs) db.tyres,
                    if (batteriesRefs) db.batteries,
                    if (warrantiesRefs) db.warranties,
                    if (insurancesRefs) db.insurances,
                    if (roadTaxesRefs) db.roadTaxes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fuelLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          FuelLog,
                          $FuelLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._fuelLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).fuelLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (serviceVisitsRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          ServiceVisit,
                          $ServiceVisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._serviceVisitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).serviceVisitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (tyresRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          Tyre,
                          $TyresTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._tyresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).tyresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (batteriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          Battery,
                          $BatteriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._batteriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).batteriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (warrantiesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          Warranty,
                          $WarrantiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._warrantiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).warrantiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (insurancesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          Insurance,
                          $InsurancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._insurancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).insurancesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (roadTaxesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vehicle,
                          $VehiclesTable,
                          RoadTax,
                          $RoadTaxesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._roadTaxesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).roadTaxesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      Vehicle,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (Vehicle, $$VehiclesTableReferences),
      Vehicle,
      PrefetchHooks Function({
        bool fuelLogsRefs,
        bool serviceVisitsRefs,
        bool tyresRefs,
        bool batteriesRefs,
        bool warrantiesRefs,
        bool insurancesRefs,
        bool roadTaxesRefs,
      })
    >;
typedef $$FuelLogsTableCreateCompanionBuilder = FuelLogsCompanion Function({
  Value<int> id,
  required int vehicleId,
  required DateTime date,
  required int odometerKm,
  required double liters,
  required double pricePerLiter,
  required double totalCost,
  Value<String?> station,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$FuelLogsTableUpdateCompanionBuilder = FuelLogsCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<DateTime> date,
  Value<int> odometerKm,
  Value<double> liters,
  Value<double> pricePerLiter,
  Value<double> totalCost,
  Value<String?> station,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

final class $$FuelLogsTableReferences
    extends BaseReferences<_$AppDatabase, $FuelLogsTable, FuelLog> {
  $$FuelLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('fuel_logs__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FuelLogsTableFilterComposer
    extends Composer<_$AppDatabase, $FuelLogsTable> {
  $$FuelLogsTableFilterComposer({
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

  ColumnFilters<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pricePerLiter => $composableBuilder(
    column: $table.pricePerLiter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelLogsTable> {
  $$FuelLogsTableOrderingComposer({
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

  ColumnOrderings<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePerLiter => $composableBuilder(
    column: $table.pricePerLiter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get station => $composableBuilder(
    column: $table.station,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelLogsTable> {
  $$FuelLogsTableAnnotationComposer({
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

  GeneratedColumn<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liters =>
      $composableBuilder(column: $table.liters, builder: (column) => column);

  GeneratedColumn<double> get pricePerLiter => $composableBuilder(
    column: $table.pricePerLiter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<String> get station =>
      $composableBuilder(column: $table.station, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelLogsTable,
          FuelLog,
          $$FuelLogsTableFilterComposer,
          $$FuelLogsTableOrderingComposer,
          $$FuelLogsTableAnnotationComposer,
          $$FuelLogsTableCreateCompanionBuilder,
          $$FuelLogsTableUpdateCompanionBuilder,
          (FuelLog, $$FuelLogsTableReferences),
          FuelLog,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$FuelLogsTableTableManager(_$AppDatabase db, $FuelLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> odometerKm = const Value.absent(),
                Value<double> liters = const Value.absent(),
                Value<double> pricePerLiter = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<String?> station = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FuelLogsCompanion(
                id: id,
                vehicleId: vehicleId,
                date: date,
                odometerKm: odometerKm,
                liters: liters,
                pricePerLiter: pricePerLiter,
                totalCost: totalCost,
                station: station,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required DateTime date,
                required int odometerKm,
                required double liters,
                required double pricePerLiter,
                required double totalCost,
                Value<String?> station = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FuelLogsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                date: date,
                odometerKm: odometerKm,
                liters: liters,
                pricePerLiter: pricePerLiter,
                totalCost: totalCost,
                station: station,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FuelLogsTable, FuelLog>(table),
                  $$FuelLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$FuelLogsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$FuelLogsTableReferences
                            ._vehicleIdTable(db)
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

typedef $$FuelLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelLogsTable,
      FuelLog,
      $$FuelLogsTableFilterComposer,
      $$FuelLogsTableOrderingComposer,
      $$FuelLogsTableAnnotationComposer,
      $$FuelLogsTableCreateCompanionBuilder,
      $$FuelLogsTableUpdateCompanionBuilder,
      (FuelLog, $$FuelLogsTableReferences),
      FuelLog,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ServiceVisitsTableCreateCompanionBuilder =
    ServiceVisitsCompanion Function({
      Value<int> id,
      required int vehicleId,
      required DateTime date,
      Value<int?> odometerKm,
      Value<String?> type,
      Value<double?> cost,
      Value<double?> discount,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int?> nextDueKm,
      Value<DateTime?> nextDueDate,
    });
typedef $$ServiceVisitsTableUpdateCompanionBuilder =
    ServiceVisitsCompanion Function({
      Value<int> id,
      Value<int> vehicleId,
      Value<DateTime> date,
      Value<int?> odometerKm,
      Value<String?> type,
      Value<double?> cost,
      Value<double?> discount,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int?> nextDueKm,
      Value<DateTime?> nextDueDate,
    });

final class $$ServiceVisitsTableReferences
    extends BaseReferences<_$AppDatabase, $ServiceVisitsTable, ServiceVisit> {
  $$ServiceVisitsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('service_visits__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ServiceVisitsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceVisitsTable> {
  $$ServiceVisitsTableFilterComposer({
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

  ColumnFilters<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextDueKm => $composableBuilder(
    column: $table.nextDueKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceVisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceVisitsTable> {
  $$ServiceVisitsTableOrderingComposer({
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

  ColumnOrderings<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextDueKm => $composableBuilder(
    column: $table.nextDueKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceVisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceVisitsTable> {
  $$ServiceVisitsTableAnnotationComposer({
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

  GeneratedColumn<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get nextDueKm =>
      $composableBuilder(column: $table.nextDueKm, builder: (column) => column);

  GeneratedColumn<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceVisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServiceVisitsTable,
          ServiceVisit,
          $$ServiceVisitsTableFilterComposer,
          $$ServiceVisitsTableOrderingComposer,
          $$ServiceVisitsTableAnnotationComposer,
          $$ServiceVisitsTableCreateCompanionBuilder,
          $$ServiceVisitsTableUpdateCompanionBuilder,
          (ServiceVisit, $$ServiceVisitsTableReferences),
          ServiceVisit,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ServiceVisitsTableTableManager(_$AppDatabase db, $ServiceVisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int?> odometerKm = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<double?> discount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> nextDueKm = const Value.absent(),
                Value<DateTime?> nextDueDate = const Value.absent(),
              }) => ServiceVisitsCompanion(
                id: id,
                vehicleId: vehicleId,
                date: date,
                odometerKm: odometerKm,
                type: type,
                cost: cost,
                discount: discount,
                notes: notes,
                createdAt: createdAt,
                nextDueKm: nextDueKm,
                nextDueDate: nextDueDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required DateTime date,
                Value<int?> odometerKm = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<double?> discount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> nextDueKm = const Value.absent(),
                Value<DateTime?> nextDueDate = const Value.absent(),
              }) => ServiceVisitsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                date: date,
                odometerKm: odometerKm,
                type: type,
                cost: cost,
                discount: discount,
                notes: notes,
                createdAt: createdAt,
                nextDueKm: nextDueKm,
                nextDueDate: nextDueDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceVisitsTable, ServiceVisit>(table),
                  $$ServiceVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$ServiceVisitsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$ServiceVisitsTableReferences
                            ._vehicleIdTable(db)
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

typedef $$ServiceVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServiceVisitsTable,
      ServiceVisit,
      $$ServiceVisitsTableFilterComposer,
      $$ServiceVisitsTableOrderingComposer,
      $$ServiceVisitsTableAnnotationComposer,
      $$ServiceVisitsTableCreateCompanionBuilder,
      $$ServiceVisitsTableUpdateCompanionBuilder,
      (ServiceVisit, $$ServiceVisitsTableReferences),
      ServiceVisit,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$TyresTableCreateCompanionBuilder = TyresCompanion Function({
  Value<int> id,
  required int vehicleId,
  Value<String?> wheelPosition,
  required String brand,
  Value<String?> model,
  Value<String?> size,
  required DateTime fittingDate,
  Value<int?> odometerKm,
  Value<DateTime?> replacementDate,
  Value<DateTime> createdAt,
});
typedef $$TyresTableUpdateCompanionBuilder = TyresCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<String?> wheelPosition,
  Value<String> brand,
  Value<String?> model,
  Value<String?> size,
  Value<DateTime> fittingDate,
  Value<int?> odometerKm,
  Value<DateTime?> replacementDate,
  Value<DateTime> createdAt,
});

final class $$TyresTableReferences
    extends BaseReferences<_$AppDatabase, $TyresTable, Tyre> {
  $$TyresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('tyres__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TyresTableFilterComposer extends Composer<_$AppDatabase, $TyresTable> {
  $$TyresTableFilterComposer({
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

  ColumnFilters<String> get wheelPosition => $composableBuilder(
    column: $table.wheelPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fittingDate => $composableBuilder(
    column: $table.fittingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get replacementDate => $composableBuilder(
    column: $table.replacementDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TyresTableOrderingComposer
    extends Composer<_$AppDatabase, $TyresTable> {
  $$TyresTableOrderingComposer({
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

  ColumnOrderings<String> get wheelPosition => $composableBuilder(
    column: $table.wheelPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fittingDate => $composableBuilder(
    column: $table.fittingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get replacementDate => $composableBuilder(
    column: $table.replacementDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TyresTableAnnotationComposer
    extends Composer<_$AppDatabase, $TyresTable> {
  $$TyresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get wheelPosition => $composableBuilder(
    column: $table.wheelPosition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<DateTime> get fittingDate => $composableBuilder(
    column: $table.fittingDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get replacementDate => $composableBuilder(
    column: $table.replacementDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TyresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TyresTable,
          Tyre,
          $$TyresTableFilterComposer,
          $$TyresTableOrderingComposer,
          $$TyresTableAnnotationComposer,
          $$TyresTableCreateCompanionBuilder,
          $$TyresTableUpdateCompanionBuilder,
          (Tyre, $$TyresTableReferences),
          Tyre,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$TyresTableTableManager(_$AppDatabase db, $TyresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TyresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TyresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TyresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String?> wheelPosition = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> size = const Value.absent(),
                Value<DateTime> fittingDate = const Value.absent(),
                Value<int?> odometerKm = const Value.absent(),
                Value<DateTime?> replacementDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TyresCompanion(
                id: id,
                vehicleId: vehicleId,
                wheelPosition: wheelPosition,
                brand: brand,
                model: model,
                size: size,
                fittingDate: fittingDate,
                odometerKm: odometerKm,
                replacementDate: replacementDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                Value<String?> wheelPosition = const Value.absent(),
                required String brand,
                Value<String?> model = const Value.absent(),
                Value<String?> size = const Value.absent(),
                required DateTime fittingDate,
                Value<int?> odometerKm = const Value.absent(),
                Value<DateTime?> replacementDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TyresCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                wheelPosition: wheelPosition,
                brand: brand,
                model: model,
                size: size,
                fittingDate: fittingDate,
                odometerKm: odometerKm,
                replacementDate: replacementDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TyresTable, Tyre>(table),
                  $$TyresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$TyresTableReferences._vehicleIdTable(
                          db,
                        ),
                        referencedColumn: $$TyresTableReferences
                            ._vehicleIdTable(db)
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

typedef $$TyresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TyresTable,
      Tyre,
      $$TyresTableFilterComposer,
      $$TyresTableOrderingComposer,
      $$TyresTableAnnotationComposer,
      $$TyresTableCreateCompanionBuilder,
      $$TyresTableUpdateCompanionBuilder,
      (Tyre, $$TyresTableReferences),
      Tyre,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$BatteriesTableCreateCompanionBuilder = BatteriesCompanion Function({
  Value<int> id,
  required int vehicleId,
  required String brand,
  Value<String?> model,
  Value<int?> capacityAh,
  required DateTime installedDate,
  Value<DateTime?> warrantyExpiry,
  Value<DateTime?> removalDate,
  Value<DateTime> createdAt,
});
typedef $$BatteriesTableUpdateCompanionBuilder = BatteriesCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<String> brand,
  Value<String?> model,
  Value<int?> capacityAh,
  Value<DateTime> installedDate,
  Value<DateTime?> warrantyExpiry,
  Value<DateTime?> removalDate,
  Value<DateTime> createdAt,
});

final class $$BatteriesTableReferences
    extends BaseReferences<_$AppDatabase, $BatteriesTable, Battery> {
  $$BatteriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('batteries__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BatteriesTableFilterComposer
    extends Composer<_$AppDatabase, $BatteriesTable> {
  $$BatteriesTableFilterComposer({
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

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedDate => $composableBuilder(
    column: $table.installedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get warrantyExpiry => $composableBuilder(
    column: $table.warrantyExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get removalDate => $composableBuilder(
    column: $table.removalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BatteriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BatteriesTable> {
  $$BatteriesTableOrderingComposer({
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

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedDate => $composableBuilder(
    column: $table.installedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get warrantyExpiry => $composableBuilder(
    column: $table.warrantyExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get removalDate => $composableBuilder(
    column: $table.removalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BatteriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BatteriesTable> {
  $$BatteriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedDate => $composableBuilder(
    column: $table.installedDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get warrantyExpiry => $composableBuilder(
    column: $table.warrantyExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get removalDate => $composableBuilder(
    column: $table.removalDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BatteriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BatteriesTable,
          Battery,
          $$BatteriesTableFilterComposer,
          $$BatteriesTableOrderingComposer,
          $$BatteriesTableAnnotationComposer,
          $$BatteriesTableCreateCompanionBuilder,
          $$BatteriesTableUpdateCompanionBuilder,
          (Battery, $$BatteriesTableReferences),
          Battery,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$BatteriesTableTableManager(_$AppDatabase db, $BatteriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BatteriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BatteriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BatteriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<int?> capacityAh = const Value.absent(),
                Value<DateTime> installedDate = const Value.absent(),
                Value<DateTime?> warrantyExpiry = const Value.absent(),
                Value<DateTime?> removalDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BatteriesCompanion(
                id: id,
                vehicleId: vehicleId,
                brand: brand,
                model: model,
                capacityAh: capacityAh,
                installedDate: installedDate,
                warrantyExpiry: warrantyExpiry,
                removalDate: removalDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String brand,
                Value<String?> model = const Value.absent(),
                Value<int?> capacityAh = const Value.absent(),
                required DateTime installedDate,
                Value<DateTime?> warrantyExpiry = const Value.absent(),
                Value<DateTime?> removalDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BatteriesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                brand: brand,
                model: model,
                capacityAh: capacityAh,
                installedDate: installedDate,
                warrantyExpiry: warrantyExpiry,
                removalDate: removalDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BatteriesTable, Battery>(table),
                  $$BatteriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$BatteriesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$BatteriesTableReferences
                            ._vehicleIdTable(db)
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

typedef $$BatteriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BatteriesTable,
      Battery,
      $$BatteriesTableFilterComposer,
      $$BatteriesTableOrderingComposer,
      $$BatteriesTableAnnotationComposer,
      $$BatteriesTableCreateCompanionBuilder,
      $$BatteriesTableUpdateCompanionBuilder,
      (Battery, $$BatteriesTableReferences),
      Battery,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$WarrantiesTableCreateCompanionBuilder = WarrantiesCompanion Function({
  Value<int> id,
  required int vehicleId,
  required String warrantyType,
  Value<String?> provider,
  Value<String?> description,
  required DateTime startDate,
  required DateTime expiryDate,
  Value<String> status,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$WarrantiesTableUpdateCompanionBuilder = WarrantiesCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<String> warrantyType,
  Value<String?> provider,
  Value<String?> description,
  Value<DateTime> startDate,
  Value<DateTime> expiryDate,
  Value<String> status,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

final class $$WarrantiesTableReferences
    extends BaseReferences<_$AppDatabase, $WarrantiesTable, Warranty> {
  $$WarrantiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('warranties__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WarrantiesTableFilterComposer
    extends Composer<_$AppDatabase, $WarrantiesTable> {
  $$WarrantiesTableFilterComposer({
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

  ColumnFilters<String> get warrantyType => $composableBuilder(
    column: $table.warrantyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WarrantiesTableOrderingComposer
    extends Composer<_$AppDatabase, $WarrantiesTable> {
  $$WarrantiesTableOrderingComposer({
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

  ColumnOrderings<String> get warrantyType => $composableBuilder(
    column: $table.warrantyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WarrantiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WarrantiesTable> {
  $$WarrantiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get warrantyType => $composableBuilder(
    column: $table.warrantyType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WarrantiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WarrantiesTable,
          Warranty,
          $$WarrantiesTableFilterComposer,
          $$WarrantiesTableOrderingComposer,
          $$WarrantiesTableAnnotationComposer,
          $$WarrantiesTableCreateCompanionBuilder,
          $$WarrantiesTableUpdateCompanionBuilder,
          (Warranty, $$WarrantiesTableReferences),
          Warranty,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$WarrantiesTableTableManager(_$AppDatabase db, $WarrantiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WarrantiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WarrantiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WarrantiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> warrantyType = const Value.absent(),
                Value<String?> provider = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> expiryDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WarrantiesCompanion(
                id: id,
                vehicleId: vehicleId,
                warrantyType: warrantyType,
                provider: provider,
                description: description,
                startDate: startDate,
                expiryDate: expiryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String warrantyType,
                Value<String?> provider = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required DateTime startDate,
                required DateTime expiryDate,
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WarrantiesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                warrantyType: warrantyType,
                provider: provider,
                description: description,
                startDate: startDate,
                expiryDate: expiryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WarrantiesTable, Warranty>(table),
                  $$WarrantiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$WarrantiesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$WarrantiesTableReferences
                            ._vehicleIdTable(db)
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

typedef $$WarrantiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WarrantiesTable,
      Warranty,
      $$WarrantiesTableFilterComposer,
      $$WarrantiesTableOrderingComposer,
      $$WarrantiesTableAnnotationComposer,
      $$WarrantiesTableCreateCompanionBuilder,
      $$WarrantiesTableUpdateCompanionBuilder,
      (Warranty, $$WarrantiesTableReferences),
      Warranty,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$InsurancesTableCreateCompanionBuilder = InsuranceCompanion Function({
  Value<int> id,
  required int vehicleId,
  required String insuranceType,
  Value<String?> provider,
  Value<String?> policyNumber,
  Value<String?> vehicleDetails,
  required DateTime startDate,
  required DateTime expiryDate,
  Value<String> status,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<double?> premium,
});
typedef $$InsurancesTableUpdateCompanionBuilder = InsuranceCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<String> insuranceType,
  Value<String?> provider,
  Value<String?> policyNumber,
  Value<String?> vehicleDetails,
  Value<DateTime> startDate,
  Value<DateTime> expiryDate,
  Value<String> status,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<double?> premium,
});

final class $$InsurancesTableReferences
    extends BaseReferences<_$AppDatabase, $InsurancesTable, Insurance> {
  $$InsurancesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('insurances__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InsurancesTableFilterComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableFilterComposer({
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

  ColumnFilters<String> get insuranceType => $composableBuilder(
    column: $table.insuranceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get policyNumber => $composableBuilder(
    column: $table.policyNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleDetails => $composableBuilder(
    column: $table.vehicleDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get premium => $composableBuilder(
    column: $table.premium,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsurancesTableOrderingComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableOrderingComposer({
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

  ColumnOrderings<String> get insuranceType => $composableBuilder(
    column: $table.insuranceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policyNumber => $composableBuilder(
    column: $table.policyNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleDetails => $composableBuilder(
    column: $table.vehicleDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get premium => $composableBuilder(
    column: $table.premium,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsurancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get insuranceType => $composableBuilder(
    column: $table.insuranceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get policyNumber => $composableBuilder(
    column: $table.policyNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vehicleDetails => $composableBuilder(
    column: $table.vehicleDetails,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<double> get premium =>
      $composableBuilder(column: $table.premium, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InsurancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsurancesTable,
          Insurance,
          $$InsurancesTableFilterComposer,
          $$InsurancesTableOrderingComposer,
          $$InsurancesTableAnnotationComposer,
          $$InsurancesTableCreateCompanionBuilder,
          $$InsurancesTableUpdateCompanionBuilder,
          (Insurance, $$InsurancesTableReferences),
          Insurance,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$InsurancesTableTableManager(_$AppDatabase db, $InsurancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsurancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsurancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsurancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> insuranceType = const Value.absent(),
                Value<String?> provider = const Value.absent(),
                Value<String?> policyNumber = const Value.absent(),
                Value<String?> vehicleDetails = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> expiryDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<double?> premium = const Value.absent(),
              }) => InsuranceCompanion(
                id: id,
                vehicleId: vehicleId,
                insuranceType: insuranceType,
                provider: provider,
                policyNumber: policyNumber,
                vehicleDetails: vehicleDetails,
                startDate: startDate,
                expiryDate: expiryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
                premium: premium,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String insuranceType,
                Value<String?> provider = const Value.absent(),
                Value<String?> policyNumber = const Value.absent(),
                Value<String?> vehicleDetails = const Value.absent(),
                required DateTime startDate,
                required DateTime expiryDate,
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<double?> premium = const Value.absent(),
              }) => InsuranceCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                insuranceType: insuranceType,
                provider: provider,
                policyNumber: policyNumber,
                vehicleDetails: vehicleDetails,
                startDate: startDate,
                expiryDate: expiryDate,
                status: status,
                notes: notes,
                createdAt: createdAt,
                premium: premium,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InsurancesTable, Insurance>(table),
                  $$InsurancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$InsurancesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$InsurancesTableReferences
                            ._vehicleIdTable(db)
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

typedef $$InsurancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsurancesTable,
      Insurance,
      $$InsurancesTableFilterComposer,
      $$InsurancesTableOrderingComposer,
      $$InsurancesTableAnnotationComposer,
      $$InsurancesTableCreateCompanionBuilder,
      $$InsurancesTableUpdateCompanionBuilder,
      (Insurance, $$InsurancesTableReferences),
      Insurance,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$RoadTaxesTableCreateCompanionBuilder = RoadTaxCompanion Function({
  Value<int> id,
  required int vehicleId,
  required String roadTaxType,
  required DateTime expiryDate,
  Value<String?> receiptNumber,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<double?> amount,
});
typedef $$RoadTaxesTableUpdateCompanionBuilder = RoadTaxCompanion Function({
  Value<int> id,
  Value<int> vehicleId,
  Value<String> roadTaxType,
  Value<DateTime> expiryDate,
  Value<String?> receiptNumber,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<double?> amount,
});

final class $$RoadTaxesTableReferences
    extends BaseReferences<_$AppDatabase, $RoadTaxesTable, RoadTax> {
  $$RoadTaxesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('road_taxes__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<int>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoadTaxesTableFilterComposer
    extends Composer<_$AppDatabase, $RoadTaxesTable> {
  $$RoadTaxesTableFilterComposer({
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

  ColumnFilters<String> get roadTaxType => $composableBuilder(
    column: $table.roadTaxType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoadTaxesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoadTaxesTable> {
  $$RoadTaxesTableOrderingComposer({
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

  ColumnOrderings<String> get roadTaxType => $composableBuilder(
    column: $table.roadTaxType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoadTaxesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoadTaxesTable> {
  $$RoadTaxesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get roadTaxType => $composableBuilder(
    column: $table.roadTaxType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptNumber => $composableBuilder(
    column: $table.receiptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoadTaxesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoadTaxesTable,
          RoadTax,
          $$RoadTaxesTableFilterComposer,
          $$RoadTaxesTableOrderingComposer,
          $$RoadTaxesTableAnnotationComposer,
          $$RoadTaxesTableCreateCompanionBuilder,
          $$RoadTaxesTableUpdateCompanionBuilder,
          (RoadTax, $$RoadTaxesTableReferences),
          RoadTax,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$RoadTaxesTableTableManager(_$AppDatabase db, $RoadTaxesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoadTaxesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoadTaxesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoadTaxesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> vehicleId = const Value.absent(),
                Value<String> roadTaxType = const Value.absent(),
                Value<DateTime> expiryDate = const Value.absent(),
                Value<String?> receiptNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<double?> amount = const Value.absent(),
              }) => RoadTaxCompanion(
                id: id,
                vehicleId: vehicleId,
                roadTaxType: roadTaxType,
                expiryDate: expiryDate,
                receiptNumber: receiptNumber,
                notes: notes,
                createdAt: createdAt,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int vehicleId,
                required String roadTaxType,
                required DateTime expiryDate,
                Value<String?> receiptNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<double?> amount = const Value.absent(),
              }) => RoadTaxCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                roadTaxType: roadTaxType,
                expiryDate: expiryDate,
                receiptNumber: receiptNumber,
                notes: notes,
                createdAt: createdAt,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoadTaxesTable, RoadTax>(table),
                  $$RoadTaxesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$RoadTaxesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$RoadTaxesTableReferences
                            ._vehicleIdTable(db)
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

typedef $$RoadTaxesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoadTaxesTable,
      RoadTax,
      $$RoadTaxesTableFilterComposer,
      $$RoadTaxesTableOrderingComposer,
      $$RoadTaxesTableAnnotationComposer,
      $$RoadTaxesTableCreateCompanionBuilder,
      $$RoadTaxesTableUpdateCompanionBuilder,
      (RoadTax, $$RoadTaxesTableReferences),
      RoadTax,
      PrefetchHooks Function({bool vehicleId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$FuelLogsTableTableManager get fuelLogs =>
      $$FuelLogsTableTableManager(_db, _db.fuelLogs);
  $$ServiceVisitsTableTableManager get serviceVisits =>
      $$ServiceVisitsTableTableManager(_db, _db.serviceVisits);
  $$TyresTableTableManager get tyres =>
      $$TyresTableTableManager(_db, _db.tyres);
  $$BatteriesTableTableManager get batteries =>
      $$BatteriesTableTableManager(_db, _db.batteries);
  $$WarrantiesTableTableManager get warranties =>
      $$WarrantiesTableTableManager(_db, _db.warranties);
  $$InsurancesTableTableManager get insurances =>
      $$InsurancesTableTableManager(_db, _db.insurances);
  $$RoadTaxesTableTableManager get roadTaxes =>
      $$RoadTaxesTableTableManager(_db, _db.roadTaxes);
}

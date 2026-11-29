/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../settings/app_theme_mode.dart' as _itsq5sdj;
import '../settings/date_format_type.dart' as _i01iiw9v;

abstract class UserSettings
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserSettings._({
    this.id,
    required this.authUserId,
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
    required this.updatedAt,
  }) : currency = currency ?? 'UAH',
       locale = locale ?? 'en',
       theme = theme ?? _itsq5sdj.AppThemeMode.system,
       dateFormat = dateFormat ?? _i01iiw9v.DateFormatType.dayMonthYear,
       budgetAlertsEnabled = budgetAlertsEnabled ?? true,
       monthlyReportsEnabled = monthlyReportsEnabled ?? false;

  factory UserSettings({
    int? id,
    required _isc.UuidValue authUserId,
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
    required DateTime updatedAt,
  }) = _UserSettingsImpl;

  factory UserSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserSettings(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      currency: jsonSerialization['currency'] as String?,
      locale: jsonSerialization['locale'] as String?,
      theme: jsonSerialization['theme'] == null
          ? null
          : _itsq5sdj.AppThemeMode.fromJson(
              (jsonSerialization['theme'] as String),
            ),
      dateFormat: jsonSerialization['dateFormat'] == null
          ? null
          : _i01iiw9v.DateFormatType.fromJson(
              (jsonSerialization['dateFormat'] as String),
            ),
      budgetAlertsEnabled: jsonSerialization['budgetAlertsEnabled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['budgetAlertsEnabled'],
            ),
      monthlyReportsEnabled: jsonSerialization['monthlyReportsEnabled'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['monthlyReportsEnabled'],
            ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  String currency;

  String locale;

  _itsq5sdj.AppThemeMode theme;

  _i01iiw9v.DateFormatType dateFormat;

  bool budgetAlertsEnabled;

  bool monthlyReportsEnabled;

  DateTime updatedAt;

  /// Returns a shallow copy of this [UserSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserSettings copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserSettings',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'currency': currency,
      'locale': locale,
      'theme': theme.toJson(),
      'dateFormat': dateFormat.toJson(),
      'budgetAlertsEnabled': budgetAlertsEnabled,
      'monthlyReportsEnabled': monthlyReportsEnabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserSettings',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'currency': currency,
      'locale': locale,
      'theme': theme.toJson(),
      'dateFormat': dateFormat.toJson(),
      'budgetAlertsEnabled': budgetAlertsEnabled,
      'monthlyReportsEnabled': monthlyReportsEnabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserSettingsImpl extends UserSettings {
  _UserSettingsImpl({
    int? id,
    required _isc.UuidValue authUserId,
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         currency: currency,
         locale: locale,
         theme: theme,
         dateFormat: dateFormat,
         budgetAlertsEnabled: budgetAlertsEnabled,
         monthlyReportsEnabled: monthlyReportsEnabled,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [UserSettings]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserSettings copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      currency: currency ?? this.currency,
      locale: locale ?? this.locale,
      theme: theme ?? this.theme,
      dateFormat: dateFormat ?? this.dateFormat,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      monthlyReportsEnabled:
          monthlyReportsEnabled ?? this.monthlyReportsEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

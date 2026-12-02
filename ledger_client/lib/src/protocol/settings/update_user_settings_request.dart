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

abstract class UpdateUserSettingsRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpdateUserSettingsRequest._({
    this.currency,
    this.locale,
    this.theme,
    this.dateFormat,
    this.budgetAlertsEnabled,
    this.monthlyReportsEnabled,
  });

  factory UpdateUserSettingsRequest({
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
  }) = _UpdateUserSettingsRequestImpl;

  factory UpdateUserSettingsRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UpdateUserSettingsRequest(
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
    );
  }

  String? currency;

  String? locale;

  _itsq5sdj.AppThemeMode? theme;

  _i01iiw9v.DateFormatType? dateFormat;

  bool? budgetAlertsEnabled;

  bool? monthlyReportsEnabled;

  /// Returns a shallow copy of this [UpdateUserSettingsRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpdateUserSettingsRequest copyWith({
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpdateUserSettingsRequest',
      if (currency != null) 'currency': currency,
      if (locale != null) 'locale': locale,
      if (theme != null) 'theme': theme?.toJson(),
      if (dateFormat != null) 'dateFormat': dateFormat?.toJson(),
      if (budgetAlertsEnabled != null)
        'budgetAlertsEnabled': budgetAlertsEnabled,
      if (monthlyReportsEnabled != null)
        'monthlyReportsEnabled': monthlyReportsEnabled,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpdateUserSettingsRequest',
      if (currency != null) 'currency': currency,
      if (locale != null) 'locale': locale,
      if (theme != null) 'theme': theme?.toJson(),
      if (dateFormat != null) 'dateFormat': dateFormat?.toJson(),
      if (budgetAlertsEnabled != null)
        'budgetAlertsEnabled': budgetAlertsEnabled,
      if (monthlyReportsEnabled != null)
        'monthlyReportsEnabled': monthlyReportsEnabled,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UpdateUserSettingsRequestImpl extends UpdateUserSettingsRequest {
  _UpdateUserSettingsRequestImpl({
    String? currency,
    String? locale,
    _itsq5sdj.AppThemeMode? theme,
    _i01iiw9v.DateFormatType? dateFormat,
    bool? budgetAlertsEnabled,
    bool? monthlyReportsEnabled,
  }) : super._(
         currency: currency,
         locale: locale,
         theme: theme,
         dateFormat: dateFormat,
         budgetAlertsEnabled: budgetAlertsEnabled,
         monthlyReportsEnabled: monthlyReportsEnabled,
       );

  /// Returns a shallow copy of this [UpdateUserSettingsRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpdateUserSettingsRequest copyWith({
    Object? currency = _Undefined,
    Object? locale = _Undefined,
    Object? theme = _Undefined,
    Object? dateFormat = _Undefined,
    Object? budgetAlertsEnabled = _Undefined,
    Object? monthlyReportsEnabled = _Undefined,
  }) {
    return UpdateUserSettingsRequest(
      currency: currency is String? ? currency : this.currency,
      locale: locale is String? ? locale : this.locale,
      theme: theme is _itsq5sdj.AppThemeMode? ? theme : this.theme,
      dateFormat: dateFormat is _i01iiw9v.DateFormatType?
          ? dateFormat
          : this.dateFormat,
      budgetAlertsEnabled: budgetAlertsEnabled is bool?
          ? budgetAlertsEnabled
          : this.budgetAlertsEnabled,
      monthlyReportsEnabled: monthlyReportsEnabled is bool?
          ? monthlyReportsEnabled
          : this.monthlyReportsEnabled,
    );
  }
}

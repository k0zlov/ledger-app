/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'accounts/account.dart' as _iz2jf14v;
import 'accounts/account_type.dart' as _iguutq5v;
import 'budgets/budget.dart' as _idtyoogy;
import 'categories/category.dart' as _iwxpkdmg;
import 'categories/category_type.dart' as _igktowqs;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'settings/app_theme_mode.dart' as _iirkz1c7;
import 'settings/date_format_type.dart' as _iuc90dnx;
import 'settings/user_settings.dart' as _i99f9doz;
import 'transactions/ledger_transaction.dart' as _im0kneb8;
import 'transactions/transaction_type.dart' as _ijg0uxum;
export 'accounts/account.dart';
export 'accounts/account_type.dart';
export 'budgets/budget.dart';
export 'categories/category.dart';
export 'categories/category_type.dart';
export 'greetings/greeting.dart';
export 'settings/app_theme_mode.dart';
export 'settings/date_format_type.dart';
export 'settings/user_settings.dart';
export 'transactions/ledger_transaction.dart';
export 'transactions/transaction_type.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iz2jf14v.Account>,
          _isc.getType<_iguutq5v.AccountType>,
          _isc.getType<_idtyoogy.Budget>,
          _isc.getType<_iwxpkdmg.Category>,
          _isc.getType<_igktowqs.CategoryType>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iirkz1c7.AppThemeMode>,
          _isc.getType<_iuc90dnx.DateFormatType>,
          _isc.getType<_i99f9doz.UserSettings>,
          _isc.getType<_im0kneb8.LedgerTransaction>,
          _isc.getType<_ijg0uxum.TransactionType>,
          _isc.getType<_iz2jf14v.Account?>,
          _isc.getType<_iguutq5v.AccountType?>,
          _isc.getType<_idtyoogy.Budget?>,
          _isc.getType<_iwxpkdmg.Category?>,
          _isc.getType<_igktowqs.CategoryType?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iirkz1c7.AppThemeMode?>,
          _isc.getType<_iuc90dnx.DateFormatType?>,
          _isc.getType<_i99f9doz.UserSettings?>,
          _isc.getType<_im0kneb8.LedgerTransaction?>,
          _isc.getType<_ijg0uxum.TransactionType?>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Account',
          'AccountType',
          'Budget',
          'Category',
          'CategoryType',
          'Greeting',
          'AppThemeMode',
          'DateFormatType',
          'UserSettings',
          'LedgerTransaction',
          'TransactionType',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iz2jf14v.Account) {
      return _iz2jf14v.Account.fromJson(data) as T;
    }
    if (t == _iguutq5v.AccountType) {
      return _iguutq5v.AccountType.fromJson(data) as T;
    }
    if (t == _idtyoogy.Budget) {
      return _idtyoogy.Budget.fromJson(data) as T;
    }
    if (t == _iwxpkdmg.Category) {
      return _iwxpkdmg.Category.fromJson(data) as T;
    }
    if (t == _igktowqs.CategoryType) {
      return _igktowqs.CategoryType.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iirkz1c7.AppThemeMode) {
      return _iirkz1c7.AppThemeMode.fromJson(data) as T;
    }
    if (t == _iuc90dnx.DateFormatType) {
      return _iuc90dnx.DateFormatType.fromJson(data) as T;
    }
    if (t == _i99f9doz.UserSettings) {
      return _i99f9doz.UserSettings.fromJson(data) as T;
    }
    if (t == _im0kneb8.LedgerTransaction) {
      return _im0kneb8.LedgerTransaction.fromJson(data) as T;
    }
    if (t == _ijg0uxum.TransactionType) {
      return _ijg0uxum.TransactionType.fromJson(data) as T;
    }
    if (t == _isc.getType<_iz2jf14v.Account?>()) {
      return (data != null ? _iz2jf14v.Account.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iguutq5v.AccountType?>()) {
      return (data != null ? _iguutq5v.AccountType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idtyoogy.Budget?>()) {
      return (data != null ? _idtyoogy.Budget.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwxpkdmg.Category?>()) {
      return (data != null ? _iwxpkdmg.Category.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igktowqs.CategoryType?>()) {
      return (data != null ? _igktowqs.CategoryType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iirkz1c7.AppThemeMode?>()) {
      return (data != null ? _iirkz1c7.AppThemeMode.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iuc90dnx.DateFormatType?>()) {
      return (data != null ? _iuc90dnx.DateFormatType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i99f9doz.UserSettings?>()) {
      return (data != null ? _i99f9doz.UserSettings.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_im0kneb8.LedgerTransaction?>()) {
      return (data != null ? _im0kneb8.LedgerTransaction.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijg0uxum.TransactionType?>()) {
      return (data != null ? _ijg0uxum.TransactionType.fromJson(data) : null)
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iz2jf14v.Account => 'Account',
      _iguutq5v.AccountType => 'AccountType',
      _idtyoogy.Budget => 'Budget',
      _iwxpkdmg.Category => 'Category',
      _igktowqs.CategoryType => 'CategoryType',
      _izw8z7ou.Greeting => 'Greeting',
      _iirkz1c7.AppThemeMode => 'AppThemeMode',
      _iuc90dnx.DateFormatType => 'DateFormatType',
      _i99f9doz.UserSettings => 'UserSettings',
      _im0kneb8.LedgerTransaction => 'LedgerTransaction',
      _ijg0uxum.TransactionType => 'TransactionType',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('ledger.', '');
    }

    switch (data) {
      case _iz2jf14v.Account():
        return 'Account';
      case _iguutq5v.AccountType():
        return 'AccountType';
      case _idtyoogy.Budget():
        return 'Budget';
      case _iwxpkdmg.Category():
        return 'Category';
      case _igktowqs.CategoryType():
        return 'CategoryType';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iirkz1c7.AppThemeMode():
        return 'AppThemeMode';
      case _iuc90dnx.DateFormatType():
        return 'DateFormatType';
      case _i99f9doz.UserSettings():
        return 'UserSettings';
      case _im0kneb8.LedgerTransaction():
        return 'LedgerTransaction';
      case _ijg0uxum.TransactionType():
        return 'TransactionType';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Account') {
      return deserialize<_iz2jf14v.Account>(data['data']);
    }
    if (dataClassName == 'AccountType') {
      return deserialize<_iguutq5v.AccountType>(data['data']);
    }
    if (dataClassName == 'Budget') {
      return deserialize<_idtyoogy.Budget>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_iwxpkdmg.Category>(data['data']);
    }
    if (dataClassName == 'CategoryType') {
      return deserialize<_igktowqs.CategoryType>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'AppThemeMode') {
      return deserialize<_iirkz1c7.AppThemeMode>(data['data']);
    }
    if (dataClassName == 'DateFormatType') {
      return deserialize<_iuc90dnx.DateFormatType>(data['data']);
    }
    if (dataClassName == 'UserSettings') {
      return deserialize<_i99f9doz.UserSettings>(data['data']);
    }
    if (dataClassName == 'LedgerTransaction') {
      return deserialize<_im0kneb8.LedgerTransaction>(data['data']);
    }
    if (dataClassName == 'TransactionType') {
      return deserialize<_ijg0uxum.TransactionType>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('ledger', this);
    _iacc.Protocol().registerHostProtocol('ledger', this);
  }

  @override
  String getModuleName() => 'ledger';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

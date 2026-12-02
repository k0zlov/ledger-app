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
import 'package:ledger_server/src/generated/accounts/account_summary.dart'
    as _i8tcmt5e;
import 'package:ledger_server/src/generated/budgets/budget_summary.dart'
    as _i0jdfl0p;
import 'package:ledger_server/src/generated/categories/category.dart'
    as _iuekr6k5;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'accounts/account.dart' as _iz2jf14v;
import 'accounts/account_error_reason.dart' as _ihzoxkw8;
import 'accounts/account_exception.dart' as _iszdxq74;
import 'accounts/account_summary.dart' as _iynaqfi3;
import 'accounts/account_type.dart' as _iguutq5v;
import 'accounts/create_account_request.dart' as _i71ys5zy;
import 'accounts/update_account_request.dart' as _i7xwh1x8;
import 'analytics/analytics_filter.dart' as _iorn2mdg;
import 'analytics/analytics_summary.dart' as _ifh551b1;
import 'analytics/financial_summary.dart' as _ivwe0ug5;
import 'analytics/monthly_cash_flow.dart' as _iig3e32c;
import 'analytics/reporting_error_reason.dart' as _ih1mw757;
import 'analytics/reporting_exception.dart' as _ij8nycpf;
import 'auth/user_profile_validation_exception.dart' as _i4turvlp;
import 'budgets/budget.dart' as _idtyoogy;
import 'budgets/budget_error_reason.dart' as _ipn9o8hc;
import 'budgets/budget_exception.dart' as _iz4bt9ax;
import 'budgets/budget_overview.dart' as _i7pzbe5r;
import 'budgets/budget_summary.dart' as _ivd4bwo9;
import 'budgets/category_breakdown.dart' as _imi1n8x6;
import 'budgets/create_budget_request.dart' as _ibc299yz;
import 'budgets/month_period.dart' as _i0e5e9cj;
import 'budgets/update_budget_request.dart' as _ik96xhks;
import 'categories/category.dart' as _iwxpkdmg;
import 'categories/category_error_reason.dart' as _i6vfxydh;
import 'categories/category_exception.dart' as _i4yqf20w;
import 'categories/category_type.dart' as _igktowqs;
import 'categories/create_category_request.dart' as _i3dwlhee;
import 'categories/update_category_request.dart' as _i77qdftr;
import 'dashboard/dashboard_summary.dart' as _i3wz8gxu;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'settings/app_theme_mode.dart' as _iirkz1c7;
import 'settings/date_format_type.dart' as _iuc90dnx;
import 'settings/update_user_settings_request.dart' as _i986niec;
import 'settings/user_settings.dart' as _i99f9doz;
import 'settings/user_settings_validation_exception.dart' as _irrlwz62;
import 'transactions/create_transaction_request.dart' as _iziv2wxx;
import 'transactions/ledger_transaction.dart' as _im0kneb8;
import 'transactions/transaction_details.dart' as _i82tuomv;
import 'transactions/transaction_error_reason.dart' as _i3eg20ro;
import 'transactions/transaction_exception.dart' as _i3bhqd34;
import 'transactions/transaction_filter.dart' as _ijbcfm27;
import 'transactions/transaction_page.dart' as _i7f3q91r;
import 'transactions/transaction_sort.dart' as _ixgg4036;
import 'transactions/transaction_type.dart' as _ijg0uxum;
import 'transactions/update_transaction_request.dart' as _ifdpkssm;
export 'accounts/account.dart';
export 'accounts/account_error_reason.dart';
export 'accounts/account_exception.dart';
export 'accounts/account_summary.dart';
export 'accounts/account_type.dart';
export 'accounts/create_account_request.dart';
export 'accounts/update_account_request.dart';
export 'analytics/analytics_filter.dart';
export 'analytics/analytics_summary.dart';
export 'analytics/financial_summary.dart';
export 'analytics/monthly_cash_flow.dart';
export 'analytics/reporting_error_reason.dart';
export 'analytics/reporting_exception.dart';
export 'auth/user_profile_validation_exception.dart';
export 'budgets/budget.dart';
export 'budgets/budget_error_reason.dart';
export 'budgets/budget_exception.dart';
export 'budgets/budget_overview.dart';
export 'budgets/budget_summary.dart';
export 'budgets/category_breakdown.dart';
export 'budgets/create_budget_request.dart';
export 'budgets/month_period.dart';
export 'budgets/update_budget_request.dart';
export 'categories/category.dart';
export 'categories/category_error_reason.dart';
export 'categories/category_exception.dart';
export 'categories/category_type.dart';
export 'categories/create_category_request.dart';
export 'categories/update_category_request.dart';
export 'dashboard/dashboard_summary.dart';
export 'greetings/greeting.dart';
export 'settings/app_theme_mode.dart';
export 'settings/date_format_type.dart';
export 'settings/update_user_settings_request.dart';
export 'settings/user_settings.dart';
export 'settings/user_settings_validation_exception.dart';
export 'transactions/create_transaction_request.dart';
export 'transactions/ledger_transaction.dart';
export 'transactions/transaction_details.dart';
export 'transactions/transaction_error_reason.dart';
export 'transactions/transaction_exception.dart';
export 'transactions/transaction_filter.dart';
export 'transactions/transaction_page.dart';
export 'transactions/transaction_sort.dart';
export 'transactions/transaction_type.dart';
export 'transactions/update_transaction_request.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_iz2jf14v.Account>,
          _is.getType<_ihzoxkw8.AccountErrorReason>,
          _is.getType<_iszdxq74.AccountException>,
          _is.getType<_iynaqfi3.AccountSummary>,
          _is.getType<_iguutq5v.AccountType>,
          _is.getType<_i71ys5zy.CreateAccountRequest>,
          _is.getType<_i7xwh1x8.UpdateAccountRequest>,
          _is.getType<_iorn2mdg.AnalyticsFilter>,
          _is.getType<_ifh551b1.AnalyticsSummary>,
          _is.getType<_ivwe0ug5.FinancialSummary>,
          _is.getType<_iig3e32c.MonthlyCashFlow>,
          _is.getType<_ih1mw757.ReportingErrorReason>,
          _is.getType<_ij8nycpf.ReportingException>,
          _is.getType<_i4turvlp.UserProfileValidationException>,
          _is.getType<_idtyoogy.Budget>,
          _is.getType<_ipn9o8hc.BudgetErrorReason>,
          _is.getType<_iz4bt9ax.BudgetException>,
          _is.getType<_i7pzbe5r.BudgetOverview>,
          _is.getType<_ivd4bwo9.BudgetSummary>,
          _is.getType<_imi1n8x6.CategoryBreakdown>,
          _is.getType<_ibc299yz.CreateBudgetRequest>,
          _is.getType<_i0e5e9cj.MonthPeriod>,
          _is.getType<_ik96xhks.UpdateBudgetRequest>,
          _is.getType<_iwxpkdmg.Category>,
          _is.getType<_i6vfxydh.CategoryErrorReason>,
          _is.getType<_i4yqf20w.CategoryException>,
          _is.getType<_igktowqs.CategoryType>,
          _is.getType<_i3dwlhee.CreateCategoryRequest>,
          _is.getType<_i77qdftr.UpdateCategoryRequest>,
          _is.getType<_i3wz8gxu.DashboardSummary>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_iirkz1c7.AppThemeMode>,
          _is.getType<_iuc90dnx.DateFormatType>,
          _is.getType<_i986niec.UpdateUserSettingsRequest>,
          _is.getType<_i99f9doz.UserSettings>,
          _is.getType<_irrlwz62.UserSettingsValidationException>,
          _is.getType<_iziv2wxx.CreateTransactionRequest>,
          _is.getType<_im0kneb8.LedgerTransaction>,
          _is.getType<_i82tuomv.TransactionDetails>,
          _is.getType<_i3eg20ro.TransactionErrorReason>,
          _is.getType<_i3bhqd34.TransactionException>,
          _is.getType<_ijbcfm27.TransactionFilter>,
          _is.getType<_i7f3q91r.TransactionPage>,
          _is.getType<_ixgg4036.TransactionSort>,
          _is.getType<_ijg0uxum.TransactionType>,
          _is.getType<_ifdpkssm.UpdateTransactionRequest>,
          _is.getType<_iz2jf14v.Account?>,
          _is.getType<_ihzoxkw8.AccountErrorReason?>,
          _is.getType<_iszdxq74.AccountException?>,
          _is.getType<_iynaqfi3.AccountSummary?>,
          _is.getType<_iguutq5v.AccountType?>,
          _is.getType<_i71ys5zy.CreateAccountRequest?>,
          _is.getType<_i7xwh1x8.UpdateAccountRequest?>,
          _is.getType<_iorn2mdg.AnalyticsFilter?>,
          _is.getType<_ifh551b1.AnalyticsSummary?>,
          _is.getType<_ivwe0ug5.FinancialSummary?>,
          _is.getType<_iig3e32c.MonthlyCashFlow?>,
          _is.getType<_ih1mw757.ReportingErrorReason?>,
          _is.getType<_ij8nycpf.ReportingException?>,
          _is.getType<_i4turvlp.UserProfileValidationException?>,
          _is.getType<_idtyoogy.Budget?>,
          _is.getType<_ipn9o8hc.BudgetErrorReason?>,
          _is.getType<_iz4bt9ax.BudgetException?>,
          _is.getType<_i7pzbe5r.BudgetOverview?>,
          _is.getType<_ivd4bwo9.BudgetSummary?>,
          _is.getType<_imi1n8x6.CategoryBreakdown?>,
          _is.getType<_ibc299yz.CreateBudgetRequest?>,
          _is.getType<_i0e5e9cj.MonthPeriod?>,
          _is.getType<_ik96xhks.UpdateBudgetRequest?>,
          _is.getType<_iwxpkdmg.Category?>,
          _is.getType<_i6vfxydh.CategoryErrorReason?>,
          _is.getType<_i4yqf20w.CategoryException?>,
          _is.getType<_igktowqs.CategoryType?>,
          _is.getType<_i3dwlhee.CreateCategoryRequest?>,
          _is.getType<_i77qdftr.UpdateCategoryRequest?>,
          _is.getType<_i3wz8gxu.DashboardSummary?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_iirkz1c7.AppThemeMode?>,
          _is.getType<_iuc90dnx.DateFormatType?>,
          _is.getType<_i986niec.UpdateUserSettingsRequest?>,
          _is.getType<_i99f9doz.UserSettings?>,
          _is.getType<_irrlwz62.UserSettingsValidationException?>,
          _is.getType<_iziv2wxx.CreateTransactionRequest?>,
          _is.getType<_im0kneb8.LedgerTransaction?>,
          _is.getType<_i82tuomv.TransactionDetails?>,
          _is.getType<_i3eg20ro.TransactionErrorReason?>,
          _is.getType<_i3bhqd34.TransactionException?>,
          _is.getType<_ijbcfm27.TransactionFilter?>,
          _is.getType<_i7f3q91r.TransactionPage?>,
          _is.getType<_ixgg4036.TransactionSort?>,
          _is.getType<_ijg0uxum.TransactionType?>,
          _is.getType<_ifdpkssm.UpdateTransactionRequest?>,
          _is.getType<List<_iig3e32c.MonthlyCashFlow>>,
          _is.getType<List<_imi1n8x6.CategoryBreakdown>>,
          _is.getType<List<_ivd4bwo9.BudgetSummary>>,
          _is.getType<List<_i82tuomv.TransactionDetails>>,
          _is.getType<List<_i8tcmt5e.AccountSummary>>,
          _is.getType<List<_i0jdfl0p.BudgetSummary>>,
          _is.getType<List<_iuekr6k5.Category>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Account',
          'AccountErrorReason',
          'AccountException',
          'AccountSummary',
          'AccountType',
          'CreateAccountRequest',
          'UpdateAccountRequest',
          'AnalyticsFilter',
          'AnalyticsSummary',
          'FinancialSummary',
          'MonthlyCashFlow',
          'ReportingErrorReason',
          'ReportingException',
          'UserProfileValidationException',
          'Budget',
          'BudgetErrorReason',
          'BudgetException',
          'BudgetOverview',
          'BudgetSummary',
          'CategoryBreakdown',
          'CreateBudgetRequest',
          'MonthPeriod',
          'UpdateBudgetRequest',
          'Category',
          'CategoryErrorReason',
          'CategoryException',
          'CategoryType',
          'CreateCategoryRequest',
          'UpdateCategoryRequest',
          'DashboardSummary',
          'Greeting',
          'AppThemeMode',
          'DateFormatType',
          'UpdateUserSettingsRequest',
          'UserSettings',
          'UserSettingsValidationException',
          'CreateTransactionRequest',
          'LedgerTransaction',
          'TransactionDetails',
          'TransactionErrorReason',
          'TransactionException',
          'TransactionFilter',
          'TransactionPage',
          'TransactionSort',
          'TransactionType',
          'UpdateTransactionRequest',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'accounts',
      dartName: 'Account',
      schema: 'public',
      module: 'ledger',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AccountType',
        ),
        _isp.ColumnDefinition(
          name: 'initialBalance',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'icon',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'color',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isArchived',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'accounts_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'accounts_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'budgets',
      dartName: 'Budget',
      schema: 'public',
      module: 'ledger',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'categoryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'amount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'month',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'year',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'budgets_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'budgets_fk_1',
          columns: ['categoryId'],
          referenceTable: 'categories',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'budgets_user_category_year_month_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'categoryId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'year',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'month',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'budgets_user_year_month_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'year',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'month',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'categories',
      dartName: 'Category',
      schema: 'public',
      module: 'ledger',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:CategoryType',
        ),
        _isp.ColumnDefinition(
          name: 'icon',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'color',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isArchived',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'categories_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'categories_user_type_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'type',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'transactions',
      dartName: 'LedgerTransaction',
      schema: 'public',
      module: 'ledger',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'accountId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'destinationAccountId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'categoryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:TransactionType',
        ),
        _isp.ColumnDefinition(
          name: 'amount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'date',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'transactions_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'transactions_fk_1',
          columns: ['accountId'],
          referenceTable: 'accounts',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'transactions_fk_2',
          columns: ['destinationAccountId'],
          referenceTable: 'accounts',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'transactions_fk_3',
          columns: ['categoryId'],
          referenceTable: 'categories',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'transactions_user_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'date',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'transactions_user_account_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'accountId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'date',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'transactions_user_destination_account_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'destinationAccountId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'date',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'transactions_user_category_date_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'categoryId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'date',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_settings',
      dartName: 'UserSettings',
      schema: 'public',
      module: 'ledger',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'currency',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'UAH\'',
        ),
        _isp.ColumnDefinition(
          name: 'locale',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'en\'',
        ),
        _isp.ColumnDefinition(
          name: 'theme',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AppThemeMode',
          columnDefault: '\'system\'',
        ),
        _isp.ColumnDefinition(
          name: 'dateFormat',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DateFormatType',
          columnDefault: '\'dayMonthYear\'',
        ),
        _isp.ColumnDefinition(
          name: 'budgetAlertsEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'monthlyReportsEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'user_settings_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'user_settings_user_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iz2jf14v.Account) {
      return _iz2jf14v.Account.fromJson(data) as T;
    }
    if (t == _ihzoxkw8.AccountErrorReason) {
      return _ihzoxkw8.AccountErrorReason.fromJson(data) as T;
    }
    if (t == _iszdxq74.AccountException) {
      return _iszdxq74.AccountException.fromJson(data) as T;
    }
    if (t == _iynaqfi3.AccountSummary) {
      return _iynaqfi3.AccountSummary.fromJson(data) as T;
    }
    if (t == _iguutq5v.AccountType) {
      return _iguutq5v.AccountType.fromJson(data) as T;
    }
    if (t == _i71ys5zy.CreateAccountRequest) {
      return _i71ys5zy.CreateAccountRequest.fromJson(data) as T;
    }
    if (t == _i7xwh1x8.UpdateAccountRequest) {
      return _i7xwh1x8.UpdateAccountRequest.fromJson(data) as T;
    }
    if (t == _iorn2mdg.AnalyticsFilter) {
      return _iorn2mdg.AnalyticsFilter.fromJson(data) as T;
    }
    if (t == _ifh551b1.AnalyticsSummary) {
      return _ifh551b1.AnalyticsSummary.fromJson(data) as T;
    }
    if (t == _ivwe0ug5.FinancialSummary) {
      return _ivwe0ug5.FinancialSummary.fromJson(data) as T;
    }
    if (t == _iig3e32c.MonthlyCashFlow) {
      return _iig3e32c.MonthlyCashFlow.fromJson(data) as T;
    }
    if (t == _ih1mw757.ReportingErrorReason) {
      return _ih1mw757.ReportingErrorReason.fromJson(data) as T;
    }
    if (t == _ij8nycpf.ReportingException) {
      return _ij8nycpf.ReportingException.fromJson(data) as T;
    }
    if (t == _i4turvlp.UserProfileValidationException) {
      return _i4turvlp.UserProfileValidationException.fromJson(data) as T;
    }
    if (t == _idtyoogy.Budget) {
      return _idtyoogy.Budget.fromJson(data) as T;
    }
    if (t == _ipn9o8hc.BudgetErrorReason) {
      return _ipn9o8hc.BudgetErrorReason.fromJson(data) as T;
    }
    if (t == _iz4bt9ax.BudgetException) {
      return _iz4bt9ax.BudgetException.fromJson(data) as T;
    }
    if (t == _i7pzbe5r.BudgetOverview) {
      return _i7pzbe5r.BudgetOverview.fromJson(data) as T;
    }
    if (t == _ivd4bwo9.BudgetSummary) {
      return _ivd4bwo9.BudgetSummary.fromJson(data) as T;
    }
    if (t == _imi1n8x6.CategoryBreakdown) {
      return _imi1n8x6.CategoryBreakdown.fromJson(data) as T;
    }
    if (t == _ibc299yz.CreateBudgetRequest) {
      return _ibc299yz.CreateBudgetRequest.fromJson(data) as T;
    }
    if (t == _i0e5e9cj.MonthPeriod) {
      return _i0e5e9cj.MonthPeriod.fromJson(data) as T;
    }
    if (t == _ik96xhks.UpdateBudgetRequest) {
      return _ik96xhks.UpdateBudgetRequest.fromJson(data) as T;
    }
    if (t == _iwxpkdmg.Category) {
      return _iwxpkdmg.Category.fromJson(data) as T;
    }
    if (t == _i6vfxydh.CategoryErrorReason) {
      return _i6vfxydh.CategoryErrorReason.fromJson(data) as T;
    }
    if (t == _i4yqf20w.CategoryException) {
      return _i4yqf20w.CategoryException.fromJson(data) as T;
    }
    if (t == _igktowqs.CategoryType) {
      return _igktowqs.CategoryType.fromJson(data) as T;
    }
    if (t == _i3dwlhee.CreateCategoryRequest) {
      return _i3dwlhee.CreateCategoryRequest.fromJson(data) as T;
    }
    if (t == _i77qdftr.UpdateCategoryRequest) {
      return _i77qdftr.UpdateCategoryRequest.fromJson(data) as T;
    }
    if (t == _i3wz8gxu.DashboardSummary) {
      return _i3wz8gxu.DashboardSummary.fromJson(data) as T;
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
    if (t == _i986niec.UpdateUserSettingsRequest) {
      return _i986niec.UpdateUserSettingsRequest.fromJson(data) as T;
    }
    if (t == _i99f9doz.UserSettings) {
      return _i99f9doz.UserSettings.fromJson(data) as T;
    }
    if (t == _irrlwz62.UserSettingsValidationException) {
      return _irrlwz62.UserSettingsValidationException.fromJson(data) as T;
    }
    if (t == _iziv2wxx.CreateTransactionRequest) {
      return _iziv2wxx.CreateTransactionRequest.fromJson(data) as T;
    }
    if (t == _im0kneb8.LedgerTransaction) {
      return _im0kneb8.LedgerTransaction.fromJson(data) as T;
    }
    if (t == _i82tuomv.TransactionDetails) {
      return _i82tuomv.TransactionDetails.fromJson(data) as T;
    }
    if (t == _i3eg20ro.TransactionErrorReason) {
      return _i3eg20ro.TransactionErrorReason.fromJson(data) as T;
    }
    if (t == _i3bhqd34.TransactionException) {
      return _i3bhqd34.TransactionException.fromJson(data) as T;
    }
    if (t == _ijbcfm27.TransactionFilter) {
      return _ijbcfm27.TransactionFilter.fromJson(data) as T;
    }
    if (t == _i7f3q91r.TransactionPage) {
      return _i7f3q91r.TransactionPage.fromJson(data) as T;
    }
    if (t == _ixgg4036.TransactionSort) {
      return _ixgg4036.TransactionSort.fromJson(data) as T;
    }
    if (t == _ijg0uxum.TransactionType) {
      return _ijg0uxum.TransactionType.fromJson(data) as T;
    }
    if (t == _ifdpkssm.UpdateTransactionRequest) {
      return _ifdpkssm.UpdateTransactionRequest.fromJson(data) as T;
    }
    if (t == _is.getType<_iz2jf14v.Account?>()) {
      return (data != null ? _iz2jf14v.Account.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihzoxkw8.AccountErrorReason?>()) {
      return (data != null ? _ihzoxkw8.AccountErrorReason.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iszdxq74.AccountException?>()) {
      return (data != null ? _iszdxq74.AccountException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iynaqfi3.AccountSummary?>()) {
      return (data != null ? _iynaqfi3.AccountSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iguutq5v.AccountType?>()) {
      return (data != null ? _iguutq5v.AccountType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i71ys5zy.CreateAccountRequest?>()) {
      return (data != null
              ? _i71ys5zy.CreateAccountRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i7xwh1x8.UpdateAccountRequest?>()) {
      return (data != null
              ? _i7xwh1x8.UpdateAccountRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iorn2mdg.AnalyticsFilter?>()) {
      return (data != null ? _iorn2mdg.AnalyticsFilter.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ifh551b1.AnalyticsSummary?>()) {
      return (data != null ? _ifh551b1.AnalyticsSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivwe0ug5.FinancialSummary?>()) {
      return (data != null ? _ivwe0ug5.FinancialSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iig3e32c.MonthlyCashFlow?>()) {
      return (data != null ? _iig3e32c.MonthlyCashFlow.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ih1mw757.ReportingErrorReason?>()) {
      return (data != null
              ? _ih1mw757.ReportingErrorReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ij8nycpf.ReportingException?>()) {
      return (data != null ? _ij8nycpf.ReportingException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4turvlp.UserProfileValidationException?>()) {
      return (data != null
              ? _i4turvlp.UserProfileValidationException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_idtyoogy.Budget?>()) {
      return (data != null ? _idtyoogy.Budget.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipn9o8hc.BudgetErrorReason?>()) {
      return (data != null ? _ipn9o8hc.BudgetErrorReason.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz4bt9ax.BudgetException?>()) {
      return (data != null ? _iz4bt9ax.BudgetException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7pzbe5r.BudgetOverview?>()) {
      return (data != null ? _i7pzbe5r.BudgetOverview.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivd4bwo9.BudgetSummary?>()) {
      return (data != null ? _ivd4bwo9.BudgetSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_imi1n8x6.CategoryBreakdown?>()) {
      return (data != null ? _imi1n8x6.CategoryBreakdown.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ibc299yz.CreateBudgetRequest?>()) {
      return (data != null
              ? _ibc299yz.CreateBudgetRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i0e5e9cj.MonthPeriod?>()) {
      return (data != null ? _i0e5e9cj.MonthPeriod.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ik96xhks.UpdateBudgetRequest?>()) {
      return (data != null
              ? _ik96xhks.UpdateBudgetRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iwxpkdmg.Category?>()) {
      return (data != null ? _iwxpkdmg.Category.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i6vfxydh.CategoryErrorReason?>()) {
      return (data != null
              ? _i6vfxydh.CategoryErrorReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i4yqf20w.CategoryException?>()) {
      return (data != null ? _i4yqf20w.CategoryException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_igktowqs.CategoryType?>()) {
      return (data != null ? _igktowqs.CategoryType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3dwlhee.CreateCategoryRequest?>()) {
      return (data != null
              ? _i3dwlhee.CreateCategoryRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i77qdftr.UpdateCategoryRequest?>()) {
      return (data != null
              ? _i77qdftr.UpdateCategoryRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i3wz8gxu.DashboardSummary?>()) {
      return (data != null ? _i3wz8gxu.DashboardSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iirkz1c7.AppThemeMode?>()) {
      return (data != null ? _iirkz1c7.AppThemeMode.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iuc90dnx.DateFormatType?>()) {
      return (data != null ? _iuc90dnx.DateFormatType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i986niec.UpdateUserSettingsRequest?>()) {
      return (data != null
              ? _i986niec.UpdateUserSettingsRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i99f9doz.UserSettings?>()) {
      return (data != null ? _i99f9doz.UserSettings.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irrlwz62.UserSettingsValidationException?>()) {
      return (data != null
              ? _irrlwz62.UserSettingsValidationException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iziv2wxx.CreateTransactionRequest?>()) {
      return (data != null
              ? _iziv2wxx.CreateTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_im0kneb8.LedgerTransaction?>()) {
      return (data != null ? _im0kneb8.LedgerTransaction.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i82tuomv.TransactionDetails?>()) {
      return (data != null ? _i82tuomv.TransactionDetails.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i3eg20ro.TransactionErrorReason?>()) {
      return (data != null
              ? _i3eg20ro.TransactionErrorReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i3bhqd34.TransactionException?>()) {
      return (data != null
              ? _i3bhqd34.TransactionException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ijbcfm27.TransactionFilter?>()) {
      return (data != null ? _ijbcfm27.TransactionFilter.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7f3q91r.TransactionPage?>()) {
      return (data != null ? _i7f3q91r.TransactionPage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixgg4036.TransactionSort?>()) {
      return (data != null ? _ixgg4036.TransactionSort.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijg0uxum.TransactionType?>()) {
      return (data != null ? _ijg0uxum.TransactionType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ifdpkssm.UpdateTransactionRequest?>()) {
      return (data != null
              ? _ifdpkssm.UpdateTransactionRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == List<_iig3e32c.MonthlyCashFlow>) {
      return (data as List)
              .map((e) => deserialize<_iig3e32c.MonthlyCashFlow>(e))
              .toList()
          as T;
    }
    if (t == List<_imi1n8x6.CategoryBreakdown>) {
      return (data as List)
              .map((e) => deserialize<_imi1n8x6.CategoryBreakdown>(e))
              .toList()
          as T;
    }
    if (t == List<_ivd4bwo9.BudgetSummary>) {
      return (data as List)
              .map((e) => deserialize<_ivd4bwo9.BudgetSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i82tuomv.TransactionDetails>) {
      return (data as List)
              .map((e) => deserialize<_i82tuomv.TransactionDetails>(e))
              .toList()
          as T;
    }
    if (t == List<_i8tcmt5e.AccountSummary>) {
      return (data as List)
              .map((e) => deserialize<_i8tcmt5e.AccountSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i0jdfl0p.BudgetSummary>) {
      return (data as List)
              .map((e) => deserialize<_i0jdfl0p.BudgetSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_iuekr6k5.Category>) {
      return (data as List)
              .map((e) => deserialize<_iuekr6k5.Category>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iz2jf14v.Account => 'Account',
      _ihzoxkw8.AccountErrorReason => 'AccountErrorReason',
      _iszdxq74.AccountException => 'AccountException',
      _iynaqfi3.AccountSummary => 'AccountSummary',
      _iguutq5v.AccountType => 'AccountType',
      _i71ys5zy.CreateAccountRequest => 'CreateAccountRequest',
      _i7xwh1x8.UpdateAccountRequest => 'UpdateAccountRequest',
      _iorn2mdg.AnalyticsFilter => 'AnalyticsFilter',
      _ifh551b1.AnalyticsSummary => 'AnalyticsSummary',
      _ivwe0ug5.FinancialSummary => 'FinancialSummary',
      _iig3e32c.MonthlyCashFlow => 'MonthlyCashFlow',
      _ih1mw757.ReportingErrorReason => 'ReportingErrorReason',
      _ij8nycpf.ReportingException => 'ReportingException',
      _i4turvlp.UserProfileValidationException =>
        'UserProfileValidationException',
      _idtyoogy.Budget => 'Budget',
      _ipn9o8hc.BudgetErrorReason => 'BudgetErrorReason',
      _iz4bt9ax.BudgetException => 'BudgetException',
      _i7pzbe5r.BudgetOverview => 'BudgetOverview',
      _ivd4bwo9.BudgetSummary => 'BudgetSummary',
      _imi1n8x6.CategoryBreakdown => 'CategoryBreakdown',
      _ibc299yz.CreateBudgetRequest => 'CreateBudgetRequest',
      _i0e5e9cj.MonthPeriod => 'MonthPeriod',
      _ik96xhks.UpdateBudgetRequest => 'UpdateBudgetRequest',
      _iwxpkdmg.Category => 'Category',
      _i6vfxydh.CategoryErrorReason => 'CategoryErrorReason',
      _i4yqf20w.CategoryException => 'CategoryException',
      _igktowqs.CategoryType => 'CategoryType',
      _i3dwlhee.CreateCategoryRequest => 'CreateCategoryRequest',
      _i77qdftr.UpdateCategoryRequest => 'UpdateCategoryRequest',
      _i3wz8gxu.DashboardSummary => 'DashboardSummary',
      _izw8z7ou.Greeting => 'Greeting',
      _iirkz1c7.AppThemeMode => 'AppThemeMode',
      _iuc90dnx.DateFormatType => 'DateFormatType',
      _i986niec.UpdateUserSettingsRequest => 'UpdateUserSettingsRequest',
      _i99f9doz.UserSettings => 'UserSettings',
      _irrlwz62.UserSettingsValidationException =>
        'UserSettingsValidationException',
      _iziv2wxx.CreateTransactionRequest => 'CreateTransactionRequest',
      _im0kneb8.LedgerTransaction => 'LedgerTransaction',
      _i82tuomv.TransactionDetails => 'TransactionDetails',
      _i3eg20ro.TransactionErrorReason => 'TransactionErrorReason',
      _i3bhqd34.TransactionException => 'TransactionException',
      _ijbcfm27.TransactionFilter => 'TransactionFilter',
      _i7f3q91r.TransactionPage => 'TransactionPage',
      _ixgg4036.TransactionSort => 'TransactionSort',
      _ijg0uxum.TransactionType => 'TransactionType',
      _ifdpkssm.UpdateTransactionRequest => 'UpdateTransactionRequest',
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
      case _ihzoxkw8.AccountErrorReason():
        return 'AccountErrorReason';
      case _iszdxq74.AccountException():
        return 'AccountException';
      case _iynaqfi3.AccountSummary():
        return 'AccountSummary';
      case _iguutq5v.AccountType():
        return 'AccountType';
      case _i71ys5zy.CreateAccountRequest():
        return 'CreateAccountRequest';
      case _i7xwh1x8.UpdateAccountRequest():
        return 'UpdateAccountRequest';
      case _iorn2mdg.AnalyticsFilter():
        return 'AnalyticsFilter';
      case _ifh551b1.AnalyticsSummary():
        return 'AnalyticsSummary';
      case _ivwe0ug5.FinancialSummary():
        return 'FinancialSummary';
      case _iig3e32c.MonthlyCashFlow():
        return 'MonthlyCashFlow';
      case _ih1mw757.ReportingErrorReason():
        return 'ReportingErrorReason';
      case _ij8nycpf.ReportingException():
        return 'ReportingException';
      case _i4turvlp.UserProfileValidationException():
        return 'UserProfileValidationException';
      case _idtyoogy.Budget():
        return 'Budget';
      case _ipn9o8hc.BudgetErrorReason():
        return 'BudgetErrorReason';
      case _iz4bt9ax.BudgetException():
        return 'BudgetException';
      case _i7pzbe5r.BudgetOverview():
        return 'BudgetOverview';
      case _ivd4bwo9.BudgetSummary():
        return 'BudgetSummary';
      case _imi1n8x6.CategoryBreakdown():
        return 'CategoryBreakdown';
      case _ibc299yz.CreateBudgetRequest():
        return 'CreateBudgetRequest';
      case _i0e5e9cj.MonthPeriod():
        return 'MonthPeriod';
      case _ik96xhks.UpdateBudgetRequest():
        return 'UpdateBudgetRequest';
      case _iwxpkdmg.Category():
        return 'Category';
      case _i6vfxydh.CategoryErrorReason():
        return 'CategoryErrorReason';
      case _i4yqf20w.CategoryException():
        return 'CategoryException';
      case _igktowqs.CategoryType():
        return 'CategoryType';
      case _i3dwlhee.CreateCategoryRequest():
        return 'CreateCategoryRequest';
      case _i77qdftr.UpdateCategoryRequest():
        return 'UpdateCategoryRequest';
      case _i3wz8gxu.DashboardSummary():
        return 'DashboardSummary';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iirkz1c7.AppThemeMode():
        return 'AppThemeMode';
      case _iuc90dnx.DateFormatType():
        return 'DateFormatType';
      case _i986niec.UpdateUserSettingsRequest():
        return 'UpdateUserSettingsRequest';
      case _i99f9doz.UserSettings():
        return 'UserSettings';
      case _irrlwz62.UserSettingsValidationException():
        return 'UserSettingsValidationException';
      case _iziv2wxx.CreateTransactionRequest():
        return 'CreateTransactionRequest';
      case _im0kneb8.LedgerTransaction():
        return 'LedgerTransaction';
      case _i82tuomv.TransactionDetails():
        return 'TransactionDetails';
      case _i3eg20ro.TransactionErrorReason():
        return 'TransactionErrorReason';
      case _i3bhqd34.TransactionException():
        return 'TransactionException';
      case _ijbcfm27.TransactionFilter():
        return 'TransactionFilter';
      case _i7f3q91r.TransactionPage():
        return 'TransactionPage';
      case _ixgg4036.TransactionSort():
        return 'TransactionSort';
      case _ijg0uxum.TransactionType():
        return 'TransactionType';
      case _ifdpkssm.UpdateTransactionRequest():
        return 'UpdateTransactionRequest';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'AccountErrorReason') {
      return deserialize<_ihzoxkw8.AccountErrorReason>(data['data']);
    }
    if (dataClassName == 'AccountException') {
      return deserialize<_iszdxq74.AccountException>(data['data']);
    }
    if (dataClassName == 'AccountSummary') {
      return deserialize<_iynaqfi3.AccountSummary>(data['data']);
    }
    if (dataClassName == 'AccountType') {
      return deserialize<_iguutq5v.AccountType>(data['data']);
    }
    if (dataClassName == 'CreateAccountRequest') {
      return deserialize<_i71ys5zy.CreateAccountRequest>(data['data']);
    }
    if (dataClassName == 'UpdateAccountRequest') {
      return deserialize<_i7xwh1x8.UpdateAccountRequest>(data['data']);
    }
    if (dataClassName == 'AnalyticsFilter') {
      return deserialize<_iorn2mdg.AnalyticsFilter>(data['data']);
    }
    if (dataClassName == 'AnalyticsSummary') {
      return deserialize<_ifh551b1.AnalyticsSummary>(data['data']);
    }
    if (dataClassName == 'FinancialSummary') {
      return deserialize<_ivwe0ug5.FinancialSummary>(data['data']);
    }
    if (dataClassName == 'MonthlyCashFlow') {
      return deserialize<_iig3e32c.MonthlyCashFlow>(data['data']);
    }
    if (dataClassName == 'ReportingErrorReason') {
      return deserialize<_ih1mw757.ReportingErrorReason>(data['data']);
    }
    if (dataClassName == 'ReportingException') {
      return deserialize<_ij8nycpf.ReportingException>(data['data']);
    }
    if (dataClassName == 'UserProfileValidationException') {
      return deserialize<_i4turvlp.UserProfileValidationException>(
        data['data'],
      );
    }
    if (dataClassName == 'Budget') {
      return deserialize<_idtyoogy.Budget>(data['data']);
    }
    if (dataClassName == 'BudgetErrorReason') {
      return deserialize<_ipn9o8hc.BudgetErrorReason>(data['data']);
    }
    if (dataClassName == 'BudgetException') {
      return deserialize<_iz4bt9ax.BudgetException>(data['data']);
    }
    if (dataClassName == 'BudgetOverview') {
      return deserialize<_i7pzbe5r.BudgetOverview>(data['data']);
    }
    if (dataClassName == 'BudgetSummary') {
      return deserialize<_ivd4bwo9.BudgetSummary>(data['data']);
    }
    if (dataClassName == 'CategoryBreakdown') {
      return deserialize<_imi1n8x6.CategoryBreakdown>(data['data']);
    }
    if (dataClassName == 'CreateBudgetRequest') {
      return deserialize<_ibc299yz.CreateBudgetRequest>(data['data']);
    }
    if (dataClassName == 'MonthPeriod') {
      return deserialize<_i0e5e9cj.MonthPeriod>(data['data']);
    }
    if (dataClassName == 'UpdateBudgetRequest') {
      return deserialize<_ik96xhks.UpdateBudgetRequest>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_iwxpkdmg.Category>(data['data']);
    }
    if (dataClassName == 'CategoryErrorReason') {
      return deserialize<_i6vfxydh.CategoryErrorReason>(data['data']);
    }
    if (dataClassName == 'CategoryException') {
      return deserialize<_i4yqf20w.CategoryException>(data['data']);
    }
    if (dataClassName == 'CategoryType') {
      return deserialize<_igktowqs.CategoryType>(data['data']);
    }
    if (dataClassName == 'CreateCategoryRequest') {
      return deserialize<_i3dwlhee.CreateCategoryRequest>(data['data']);
    }
    if (dataClassName == 'UpdateCategoryRequest') {
      return deserialize<_i77qdftr.UpdateCategoryRequest>(data['data']);
    }
    if (dataClassName == 'DashboardSummary') {
      return deserialize<_i3wz8gxu.DashboardSummary>(data['data']);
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
    if (dataClassName == 'UpdateUserSettingsRequest') {
      return deserialize<_i986niec.UpdateUserSettingsRequest>(data['data']);
    }
    if (dataClassName == 'UserSettings') {
      return deserialize<_i99f9doz.UserSettings>(data['data']);
    }
    if (dataClassName == 'UserSettingsValidationException') {
      return deserialize<_irrlwz62.UserSettingsValidationException>(
        data['data'],
      );
    }
    if (dataClassName == 'CreateTransactionRequest') {
      return deserialize<_iziv2wxx.CreateTransactionRequest>(data['data']);
    }
    if (dataClassName == 'LedgerTransaction') {
      return deserialize<_im0kneb8.LedgerTransaction>(data['data']);
    }
    if (dataClassName == 'TransactionDetails') {
      return deserialize<_i82tuomv.TransactionDetails>(data['data']);
    }
    if (dataClassName == 'TransactionErrorReason') {
      return deserialize<_i3eg20ro.TransactionErrorReason>(data['data']);
    }
    if (dataClassName == 'TransactionException') {
      return deserialize<_i3bhqd34.TransactionException>(data['data']);
    }
    if (dataClassName == 'TransactionFilter') {
      return deserialize<_ijbcfm27.TransactionFilter>(data['data']);
    }
    if (dataClassName == 'TransactionPage') {
      return deserialize<_i7f3q91r.TransactionPage>(data['data']);
    }
    if (dataClassName == 'TransactionSort') {
      return deserialize<_ixgg4036.TransactionSort>(data['data']);
    }
    if (dataClassName == 'TransactionType') {
      return deserialize<_ijg0uxum.TransactionType>(data['data']);
    }
    if (dataClassName == 'UpdateTransactionRequest') {
      return deserialize<_ifdpkssm.UpdateTransactionRequest>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('ledger', this);
    _iacs.Protocol().registerHostProtocol('ledger', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iz2jf14v.Account:
        return _iz2jf14v.Account.t;
      case _idtyoogy.Budget:
        return _idtyoogy.Budget.t;
      case _iwxpkdmg.Category:
        return _iwxpkdmg.Category.t;
      case _i99f9doz.UserSettings:
        return _i99f9doz.UserSettings.t;
      case _im0kneb8.LedgerTransaction:
        return _im0kneb8.LedgerTransaction.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

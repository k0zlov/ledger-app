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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:ledger_client/src/protocol/accounts/account_summary.dart'
    as _imnncr04;
import 'package:ledger_client/src/protocol/accounts/create_account_request.dart'
    as _i3c2h1te;
import 'package:ledger_client/src/protocol/accounts/update_account_request.dart'
    as _iklamkid;
import 'package:ledger_client/src/protocol/analytics/analytics_filter.dart'
    as _i1u97owm;
import 'package:ledger_client/src/protocol/analytics/analytics_summary.dart'
    as _i8z74lrc;
import 'package:ledger_client/src/protocol/budgets/budget_overview.dart'
    as _if4rzp37;
import 'package:ledger_client/src/protocol/budgets/budget_summary.dart'
    as _ivaye6zi;
import 'package:ledger_client/src/protocol/budgets/create_budget_request.dart'
    as _ijd9gjno;
import 'package:ledger_client/src/protocol/budgets/month_period.dart'
    as _i0djn3ut;
import 'package:ledger_client/src/protocol/budgets/update_budget_request.dart'
    as _i8yn8833;
import 'package:ledger_client/src/protocol/categories/category.dart'
    as _iouonsa3;
import 'package:ledger_client/src/protocol/categories/category_type.dart'
    as _iglkzhev;
import 'package:ledger_client/src/protocol/categories/create_category_request.dart'
    as _izwpu3f8;
import 'package:ledger_client/src/protocol/categories/update_category_request.dart'
    as _iphqeyvh;
import 'package:ledger_client/src/protocol/dashboard/dashboard_summary.dart'
    as _io58tv8z;
import 'package:ledger_client/src/protocol/greetings/greeting.dart'
    as _i26b0r9t;
import 'package:ledger_client/src/protocol/settings/update_user_settings_request.dart'
    as _il433dm5;
import 'package:ledger_client/src/protocol/settings/user_settings.dart'
    as _i6qh69q6;
import 'package:ledger_client/src/protocol/transactions/create_transaction_request.dart'
    as _ixghh9kt;
import 'package:ledger_client/src/protocol/transactions/transaction_details.dart'
    as _i4c6bfw8;
import 'package:ledger_client/src/protocol/transactions/transaction_filter.dart'
    as _i7a64n3l;
import 'package:ledger_client/src/protocol/transactions/transaction_page.dart'
    as _i9mu6z2t;
import 'package:ledger_client/src/protocol/transactions/update_transaction_request.dart'
    as _iwp3b3ue;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// {@category Endpoint}
class EndpointAccount extends _isc.EndpointRef {
  EndpointAccount(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'account';

  _ida.Future<List<_imnncr04.AccountSummary>> getAll({bool? includeArchived}) =>
      caller.callServerEndpoint<List<_imnncr04.AccountSummary>>(
        'account',
        'getAll',
        {'includeArchived': includeArchived},
      );

  _ida.Future<_imnncr04.AccountSummary> get(int id) =>
      caller.callServerEndpoint<_imnncr04.AccountSummary>(
        'account',
        'get',
        {'id': id},
      );

  _ida.Future<_imnncr04.AccountSummary> create(
    _i3c2h1te.CreateAccountRequest request,
  ) => caller.callServerEndpoint<_imnncr04.AccountSummary>(
    'account',
    'create',
    {'request': request},
  );

  _ida.Future<_imnncr04.AccountSummary> update(
    int id,
    _iklamkid.UpdateAccountRequest request,
  ) => caller.callServerEndpoint<_imnncr04.AccountSummary>(
    'account',
    'update',
    {
      'id': id,
      'request': request,
    },
  );

  _ida.Future<_imnncr04.AccountSummary> archive(int id) =>
      caller.callServerEndpoint<_imnncr04.AccountSummary>(
        'account',
        'archive',
        {'id': id},
      );

  _ida.Future<_imnncr04.AccountSummary> restore(int id) =>
      caller.callServerEndpoint<_imnncr04.AccountSummary>(
        'account',
        'restore',
        {'id': id},
      );
}

/// {@category Endpoint}
class EndpointAnalytics extends _isc.EndpointRef {
  EndpointAnalytics(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'analytics';

  _ida.Future<_i8z74lrc.AnalyticsSummary> getOverview(
    _i1u97owm.AnalyticsFilter filter,
  ) => caller.callServerEndpoint<_i8z74lrc.AnalyticsSummary>(
    'analytics',
    'getOverview',
    {'filter': filter},
  );
}

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
    String? fullName,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
      'fullName': fullName,
    },
  );

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Always returns a account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// {@category Endpoint}
class EndpointUserInitialization extends _isc.EndpointRef {
  EndpointUserInitialization(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userInitialization';

  /// Creates the signed-in user's Ledger data on first use.
  _ida.Future<_i6qh69q6.UserSettings> ensureInitialized() =>
      caller.callServerEndpoint<_i6qh69q6.UserSettings>(
        'userInitialization',
        'ensureInitialized',
        {},
      );
}

/// {@category Endpoint}
class EndpointUserProfile extends _isc.EndpointRef {
  EndpointUserProfile(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userProfile';

  _ida.Future<_iacc.UserProfileModel> setFullName(String fullName) =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'setFullName',
        {'fullName': fullName},
      );
}

/// {@category Endpoint}
class EndpointBudget extends _isc.EndpointRef {
  EndpointBudget(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'budget';

  _ida.Future<_if4rzp37.BudgetOverview> getOverview(
    _i0djn3ut.MonthPeriod period,
  ) => caller.callServerEndpoint<_if4rzp37.BudgetOverview>(
    'budget',
    'getOverview',
    {'period': period},
  );

  _ida.Future<List<_ivaye6zi.BudgetSummary>> getAll(
    _i0djn3ut.MonthPeriod period,
  ) => caller.callServerEndpoint<List<_ivaye6zi.BudgetSummary>>(
    'budget',
    'getAll',
    {'period': period},
  );

  _ida.Future<_ivaye6zi.BudgetSummary> get(int id) =>
      caller.callServerEndpoint<_ivaye6zi.BudgetSummary>(
        'budget',
        'get',
        {'id': id},
      );

  _ida.Future<_ivaye6zi.BudgetSummary> create(
    _ijd9gjno.CreateBudgetRequest request,
  ) => caller.callServerEndpoint<_ivaye6zi.BudgetSummary>(
    'budget',
    'create',
    {'request': request},
  );

  _ida.Future<_ivaye6zi.BudgetSummary> update(
    int id,
    _i8yn8833.UpdateBudgetRequest request,
  ) => caller.callServerEndpoint<_ivaye6zi.BudgetSummary>(
    'budget',
    'update',
    {
      'id': id,
      'request': request,
    },
  );

  _ida.Future<void> delete(int id) => caller.callServerEndpoint<void>(
    'budget',
    'delete',
    {'id': id},
  );
}

/// {@category Endpoint}
class EndpointCategory extends _isc.EndpointRef {
  EndpointCategory(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'category';

  _ida.Future<List<_iouonsa3.Category>> getAll({
    _iglkzhev.CategoryType? type,
    bool? includeArchived,
  }) => caller.callServerEndpoint<List<_iouonsa3.Category>>(
    'category',
    'getAll',
    {
      'type': type,
      'includeArchived': includeArchived,
    },
  );

  _ida.Future<_iouonsa3.Category> get(int id) =>
      caller.callServerEndpoint<_iouonsa3.Category>(
        'category',
        'get',
        {'id': id},
      );

  _ida.Future<_iouonsa3.Category> create(
    _izwpu3f8.CreateCategoryRequest request,
  ) => caller.callServerEndpoint<_iouonsa3.Category>(
    'category',
    'create',
    {'request': request},
  );

  _ida.Future<_iouonsa3.Category> update(
    int id,
    _iphqeyvh.UpdateCategoryRequest request,
  ) => caller.callServerEndpoint<_iouonsa3.Category>(
    'category',
    'update',
    {
      'id': id,
      'request': request,
    },
  );

  _ida.Future<_iouonsa3.Category> archive(int id) =>
      caller.callServerEndpoint<_iouonsa3.Category>(
        'category',
        'archive',
        {'id': id},
      );

  _ida.Future<_iouonsa3.Category> restore(int id) =>
      caller.callServerEndpoint<_iouonsa3.Category>(
        'category',
        'restore',
        {'id': id},
      );
}

/// {@category Endpoint}
class EndpointDashboard extends _isc.EndpointRef {
  EndpointDashboard(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'dashboard';

  _ida.Future<_io58tv8z.DashboardSummary> getOverview(
    _i0djn3ut.MonthPeriod period,
  ) => caller.callServerEndpoint<_io58tv8z.DashboardSummary>(
    'dashboard',
    'getOverview',
    {'period': period},
  );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_i26b0r9t.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i26b0r9t.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

/// {@category Endpoint}
class EndpointUserSettings extends _isc.EndpointRef {
  EndpointUserSettings(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userSettings';

  _ida.Future<_i6qh69q6.UserSettings> get() =>
      caller.callServerEndpoint<_i6qh69q6.UserSettings>(
        'userSettings',
        'get',
        {},
      );

  _ida.Future<_i6qh69q6.UserSettings> update(
    _il433dm5.UpdateUserSettingsRequest request,
  ) => caller.callServerEndpoint<_i6qh69q6.UserSettings>(
    'userSettings',
    'update',
    {'request': request},
  );
}

/// {@category Endpoint}
class EndpointTransaction extends _isc.EndpointRef {
  EndpointTransaction(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'transaction';

  _ida.Future<_i9mu6z2t.TransactionPage> getAll(
    _i7a64n3l.TransactionFilter filter,
  ) => caller.callServerEndpoint<_i9mu6z2t.TransactionPage>(
    'transaction',
    'getAll',
    {'filter': filter},
  );

  _ida.Future<_i4c6bfw8.TransactionDetails> get(int id) =>
      caller.callServerEndpoint<_i4c6bfw8.TransactionDetails>(
        'transaction',
        'get',
        {'id': id},
      );

  _ida.Future<_i4c6bfw8.TransactionDetails> create(
    _ixghh9kt.CreateTransactionRequest request,
  ) => caller.callServerEndpoint<_i4c6bfw8.TransactionDetails>(
    'transaction',
    'create',
    {'request': request},
  );

  _ida.Future<_i4c6bfw8.TransactionDetails> update(
    int id,
    _iwp3b3ue.UpdateTransactionRequest request,
  ) => caller.callServerEndpoint<_i4c6bfw8.TransactionDetails>(
    'transaction',
    'update',
    {
      'id': id,
      'request': request,
    },
  );

  _ida.Future<void> delete(int id) => caller.callServerEndpoint<void>(
    'transaction',
    'delete',
    {'id': id},
  );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _iaic.Caller(client);
    serverpod_auth_core = _iacc.Caller(client);
  }

  late final _iaic.Caller serverpod_auth_idp;

  late final _iacc.Caller serverpod_auth_core;
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       ) {
    account = EndpointAccount(this);
    analytics = EndpointAnalytics(this);
    emailIdp = EndpointEmailIdp(this);
    jwtRefresh = EndpointJwtRefresh(this);
    userInitialization = EndpointUserInitialization(this);
    userProfile = EndpointUserProfile(this);
    budget = EndpointBudget(this);
    category = EndpointCategory(this);
    dashboard = EndpointDashboard(this);
    greeting = EndpointGreeting(this);
    userSettings = EndpointUserSettings(this);
    transaction = EndpointTransaction(this);
    modules = Modules(this);
  }

  late final EndpointAccount account;

  late final EndpointAnalytics analytics;

  late final EndpointEmailIdp emailIdp;

  late final EndpointJwtRefresh jwtRefresh;

  late final EndpointUserInitialization userInitialization;

  late final EndpointUserProfile userProfile;

  late final EndpointBudget budget;

  late final EndpointCategory category;

  late final EndpointDashboard dashboard;

  late final EndpointGreeting greeting;

  late final EndpointUserSettings userSettings;

  late final EndpointTransaction transaction;

  late final Modules modules;

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'account': account,
    'analytics': analytics,
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'userInitialization': userInitialization,
    'userProfile': userProfile,
    'budget': budget,
    'category': category,
    'dashboard': dashboard,
    'greeting': greeting,
    'userSettings': userSettings,
    'transaction': transaction,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}

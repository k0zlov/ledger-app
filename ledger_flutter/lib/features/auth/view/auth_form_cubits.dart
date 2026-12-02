import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/auth/domain/auth_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';

enum AuthField { name, email, password, confirmation, code }

enum AuthFormStep { form, code, password, complete }

@immutable
final class AuthFormState {
  const AuthFormState({
    this.step = AuthFormStep.form,
    this.loading = false,
    this.errors = const {},
    this.failure,
    this.codeSent = false,
  });

  final AuthFormStep step;
  final bool loading;
  final Map<AuthField, String> errors;
  final Failure? failure;
  final bool codeSent;
}

abstract class _AuthFormCubit extends Cubit<AuthFormState> {
  _AuthFormCubit() : super(const AuthFormState());

  bool _validate(Map<AuthField, String?> checks) {
    final errors = <AuthField, String>{
      for (final MapEntry(:key, :value) in checks.entries) key: ?value,
    };
    if (errors.isEmpty) return true;
    emit(AuthFormState(step: state.step, errors: Map.unmodifiable(errors)));
    return false;
  }

  Future<void> _request<T>(
    Future<Either<Failure, T>> Function() execute,
    void Function(T) onSuccess, {
    AuthField? invalidField,
  }) async {
    final step = state.step;
    emit(AuthFormState(step: step, loading: true));
    final result = await execute();
    if (isClosed) return;
    result.match((failure) {
      final fieldFailure =
          invalidField != null &&
          const {
            'auth.invalidCredentials',
            'auth.invalidCode',
            'auth.codeExpired',
          }.contains(failure.reason);
      emit(
        AuthFormState(
          step: step,
          errors: fieldFailure
              ? Map.unmodifiable({invalidField: failure.message})
              : const {},
          failure: fieldFailure ? null : failure,
        ),
      );
    }, onSuccess);
  }
}

final class SignInCubit extends _AuthFormCubit {
  SignInCubit(this._signIn);

  final SignIn _signIn;

  Future<void> submit({
    required String email,
    required String password,
    required bool remember,
  }) async {
    if (state.loading) return;
    final normalizedEmail = _normalizeEmail(email);
    if (!_validate({
      AuthField.email: _emailError(normalizedEmail),
      AuthField.password: password.isEmpty ? 'Enter your password.' : null,
    })) {
      return;
    }
    await _request(
      () => _signIn((
        email: normalizedEmail,
        password: password,
        remember: remember,
      )),
      (_) =>
          emit(const AuthFormState(step: AuthFormStep.complete, loading: true)),
      invalidField: AuthField.password,
    );
  }
}

final class RegistrationCubit extends _AuthFormCubit {
  RegistrationCubit(this._start, this._verify, this._finish);

  final StartRegistration _start;
  final VerifyRegistration _verify;
  final FinishRegistration _finish;

  String? _email;
  ({String name, String password})? _signup;
  UuidValue? _requestId;
  String? _verifiedToken;
  bool get codeVerified => _verifiedToken != null;

  Future<void> submit({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    if (state.loading || state.step != AuthFormStep.form) return;
    final fullName = name.trim();
    final normalizedEmail = _normalizeEmail(email);
    if (!_validate({
      AuthField.name: fullName.isEmpty || fullName.length > 100
          ? 'Enter a name of 1 to 100 characters.'
          : null,
      AuthField.email: _emailError(normalizedEmail),
      AuthField.password: _passwordError(password),
      AuthField.confirmation: _confirmationError(password, confirmation),
    })) {
      return;
    }
    await _request(() => _start(normalizedEmail), (id) {
      _email = normalizedEmail;
      _signup = (name: fullName, password: password);
      _requestId = id;
      emit(const AuthFormState(step: AuthFormStep.code));
    });
  }

  Future<void> resend() async {
    final email = _email;
    if (state.loading || state.step != AuthFormStep.code || email == null) {
      return;
    }
    await _request(() => _start(email), (id) {
      _requestId = id;
      _verifiedToken = null;
      emit(const AuthFormState(step: AuthFormStep.code, codeSent: true));
    });
  }

  Future<void> verify(String code) async {
    final id = _requestId;
    final signup = _signup;
    if (state.loading ||
        state.step != AuthFormStep.code ||
        id == null ||
        signup == null) {
      return;
    }
    final normalizedCode = code.trim();
    if (_verifiedToken == null &&
        !_validate({AuthField.code: _codeError(normalizedCode)})) {
      return;
    }
    await _request(
      () async {
        var token = _verifiedToken;
        if (token == null) {
          final result = await _verify((id: id, code: normalizedCode));
          if (isClosed) return result.map((_) => unit);
          final failure = result.getLeft().toNullable();
          if (failure != null) return left<Failure, Unit>(failure);
          token = result.getRight().toNullable()!;
          _verifiedToken = token;
        }
        return _finish((
          token: token,
          password: signup.password,
          name: signup.name,
        ));
      },
      (_) {
        _clear();
        emit(const AuthFormState(step: AuthFormStep.complete, loading: true));
      },
      invalidField: AuthField.code,
    );
  }

  void _clear() {
    _email = null;
    _signup = null;
    _requestId = null;
    _verifiedToken = null;
  }

  @override
  Future<void> close() {
    _clear();
    return super.close();
  }
}

final class RecoveryCubit extends _AuthFormCubit {
  RecoveryCubit(this._start, this._verify, this._reset);

  final StartRecovery _start;
  final VerifyRecovery _verify;
  final ResetPassword _reset;

  String? _email;
  UuidValue? _requestId;
  String? _resetToken;

  Future<void> submitEmail(String email) async {
    if (state.loading || state.step != AuthFormStep.form) return;
    final normalized = _normalizeEmail(email);
    if (!_validate({AuthField.email: _emailError(normalized)})) return;
    await _send(normalized, resent: false);
  }

  Future<void> resend() async {
    final email = _email;
    if (state.loading || state.step != AuthFormStep.code || email == null) {
      return;
    }
    await _send(email, resent: true);
  }

  Future<void> _send(String email, {required bool resent}) =>
      _request(() => _start(email), (id) {
        _email = email;
        _requestId = id;
        emit(AuthFormState(step: AuthFormStep.code, codeSent: resent));
      });

  Future<void> verify(String code) async {
    final id = _requestId;
    if (state.loading || state.step != AuthFormStep.code || id == null) return;
    final normalized = code.trim();
    if (!_validate({AuthField.code: _codeError(normalized)})) return;
    await _request(
      () => _verify((id: id, code: normalized)),
      (token) {
        _resetToken = token;
        emit(const AuthFormState(step: AuthFormStep.password));
      },
      invalidField: AuthField.code,
    );
  }

  Future<void> reset({
    required String password,
    required String confirmation,
  }) async {
    final token = _resetToken;
    if (state.loading || state.step != AuthFormStep.password || token == null) {
      return;
    }
    if (!_validate({
      AuthField.password: _passwordError(password),
      AuthField.confirmation: _confirmationError(password, confirmation),
    })) {
      return;
    }
    await _request(() => _reset((token: token, password: password)), (_) {
      _clear();
      emit(const AuthFormState(step: AuthFormStep.complete));
    });
    if (!isClosed && state.failure?.reason == 'auth.codeExpired') {
      final failure = state.failure;
      _resetToken = null;
      emit(AuthFormState(step: AuthFormStep.code, failure: failure));
    }
  }

  void _clear() {
    _email = null;
    _requestId = null;
    _resetToken = null;
  }

  @override
  Future<void> close() {
    _clear();
    return super.close();
  }
}

String _normalizeEmail(String email) => email.trim().toLowerCase();

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? _emailError(String email) =>
    email.length > 254 || !_emailPattern.hasMatch(email)
    ? 'Enter a valid email address.'
    : null;

String? _passwordError(String password) {
  if (password.length < 8) return 'Use at least 8 characters.';
  if (password.trim() != password) {
    return 'Remove spaces at the beginning and end.';
  }
  return null;
}

String? _confirmationError(String password, String confirmation) =>
    password == confirmation ? null : 'Passwords do not match.';

String? _codeError(String code) =>
    code.isEmpty ? 'Enter the verification code.' : null;

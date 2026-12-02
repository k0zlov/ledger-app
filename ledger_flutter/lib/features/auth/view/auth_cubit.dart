import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/auth/domain/auth_use_cases.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger/features/settings/domain/settings_changes.dart';
import 'package:ledger/features/settings/domain/settings_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';

final class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._repository,
    required this._restoreSession,
    required this._initializeUser,
    required this._signOut,
    required this._getSettings,
    required this._updateSettings,
  }) : super(const AuthRestoring()) {
    _sessionSubscription = _repository.sessionChanges.listen(_sessionChanged);
    _rejectedSubscription = _repository.rejectedSessions.listen((owner) {
      if (_signingOut || owner != _repository.userId) return;
      if (_restoring) {
        _rejectedWhileRestoring = owner;
        return;
      }
      unawaited(_endSession(notice: _expiredSession));
    });
  }

  final AuthRepository _repository;
  final RestoreSession _restoreSession;
  final InitializeUser _initializeUser;
  final SignOut _signOut;
  final GetUserSettingsUseCase _getSettings;
  final UpdateUserSettingsUseCase _updateSettings;
  late final StreamSubscription<UuidValue?> _sessionSubscription;
  late final StreamSubscription<UuidValue> _rejectedSubscription;
  final _routerRefresh = ValueNotifier<AuthState>(const AuthRestoring());
  Listenable get routerRefresh => _routerRefresh;

  bool _started = false;
  bool _restoring = false;
  bool _signingOut = false;
  UuidValue? _owner;
  UuidValue? _rejectedWhileRestoring;
  int _revision = 0;
  int _pendingSettings = 0;
  Future<void> _settingsQueue = Future.value();

  Future<void> initialize() async {
    if (_started) return;
    _started = true;
    await _restore();
  }

  Future<void> retry() async {
    if (state case AuthUnavailable(:final retry)) {
      switch (retry) {
        case AuthRetry.restore:
          await _restore();
        case AuthRetry.initializeUser:
          await _prepare(_repository.userId);
        case AuthRetry.signOut:
          await _endSession();
      }
    }
  }

  Future<void> _restore() async {
    _restoring = true;
    _rejectedWhileRestoring = null;
    _publish(const AuthRestoring());
    final result = await _restoreSession(NoParams());
    _restoring = false;
    if (isClosed || _signingOut) return;
    if (_rejectedWhileRestoring case final rejected?
        when rejected == _repository.userId) {
      await _endSession(notice: _expiredSession);
      return;
    }
    await result.match(
      (failure) async => _publish(AuthUnavailable(failure, AuthRetry.restore)),
      (_) => _prepare(_repository.userId),
    );
  }

  void _sessionChanged(UuidValue? owner) {
    if (!_started ||
        _restoring ||
        _signingOut ||
        owner != _repository.userId ||
        owner == _owner) {
      return;
    }
    unawaited(_prepare(owner));
  }

  Future<void> _prepare(UuidValue? owner) async {
    final revision = ++_revision;
    _resetSettingsQueue();
    _owner = owner;
    if (owner == null) {
      _publish(const AuthSignedOut());
      return;
    }

    _publish(const AuthPreparing());
    final result = await _initializeUser(NoParams());
    if (isClosed || revision != _revision || owner != _repository.userId) {
      return;
    }
    await result.match(
      (failure) async {
        if (failure.reason == 'auth.unauthorized' ||
            failure.reason == 'auth.sessionExpired') {
          await _endSession(notice: _expiredSession);
        } else {
          _publish(AuthUnavailable(failure, AuthRetry.initializeUser));
        }
      },
      (user) async => _publish(AuthReady(user)),
    );
  }

  Future<void> refreshSettings() =>
      _queueSettings((_) => _getSettings(NoParams()));

  Future<void> updateSettings(UpdateUserSettingsRequest request) =>
      _queueSettings((current) {
        final changes = settingsChanges(current, request);
        return changes == null
            ? Future.value(right(current))
            : _updateSettings(changes);
      });

  Future<void> _queueSettings(
    Future<Either<Failure, UserSettings>> Function(UserSettings) operation,
  ) async {
    final ready = state;
    if (isClosed || ready is! AuthReady) return;
    final revision = _revision;
    final owner = ready.user.settings.authUserId;
    bool currentSession() =>
        !isClosed && revision == _revision && owner == _repository.userId;
    if (!currentSession()) return;

    _pendingSettings++;
    emit(AuthReady(ready.user, savingSettings: true));
    final pending = _settingsQueue.then((_) async {
      final active = state;
      if (!currentSession() || active is! AuthReady) return;
      final result = await operation(active.user.settings);
      if (!currentSession()) return;
      _pendingSettings--;
      final updated = result.getRight().toNullable();
      final owned = updated != null && updated.authUserId == owner;
      final user = (
        profile: active.user.profile,
        settings: owned ? updated : active.user.settings,
      );
      // Settings are presentation state. Only authentication transitions
      // notify the router.
      emit(
        AuthReady(
          user,
          savingSettings: _pendingSettings > 0,
          settingsFailure: owned
              ? null
              : result.getLeft().toNullable() ??
                    const ServerFailure(
                      'Ledger returned preferences for a different session.',
                      reason: 'settings.sessionMismatch',
                    ),
        ),
      );
    });
    _settingsQueue = pending;
    await pending;
  }

  void _resetSettingsQueue() {
    _settingsQueue = Future.value();
    _pendingSettings = 0;
  }

  Future<void> signOut() => _endSession();

  Future<void> _endSession({Failure? notice}) async {
    if (isClosed || _signingOut) return;
    _signingOut = true;
    _owner = null;
    _revision++;
    _resetSettingsQueue();
    _publish(const AuthSigningOut());
    final result = await _signOut(NoParams());
    _signingOut = false;
    if (isClosed) return;
    result.match(
      (failure) {
        if (_repository.userId == null) {
          _publish(AuthSignedOut(notice: notice ?? failure));
        } else {
          _publish(AuthUnavailable(failure, AuthRetry.signOut));
        }
      },
      (_) => _publish(AuthSignedOut(notice: notice)),
    );
  }

  void _publish(AuthState state) {
    if (isClosed) return;
    emit(state);
    _routerRefresh.value = state;
  }

  @override
  Future<void> close() async {
    await _sessionSubscription.cancel();
    await _rejectedSubscription.cancel();
    _routerRefresh.dispose();
    await super.close();
  }
}

const _expiredSession = AuthenticationFailure(
  'Your session has expired. Sign in again.',
  reason: 'auth.sessionExpired',
);

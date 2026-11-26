// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/bloc/auth_cubit.dart - Firebase Authentication state.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Authentication state for the app.
class AuthState {
  /// The signed-in user's email, or null when signed out.
  final String? email;

  /// True while a sign-in / sign-up request is in flight.
  final bool busy;

  /// A user-friendly error from the last attempt, if any.
  final String? error;

  const AuthState({this.email, this.busy = false, this.error});
}

/// Wraps Firebase Auth email/password sign-in.
///
/// Firebase persists the session on the device, so the user stays signed in
/// between launches; [authStateChanges] restores the session at startup.
class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth;
  StreamSubscription<User?>? _sub;

  AuthCubit({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(const AuthState()) {
    _sub = _auth.authStateChanges().listen((user) {
      emit(AuthState(email: user?.email));
    });
  }

  Future<void> login(String email, String password) =>
      _run(() => _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          ));

  Future<void> register(String email, String password) =>
      _run(() => _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ));

  Future<void> _run(
      Future<UserCredential> Function() action) async {
    emit(AuthState(email: state.email, busy: true));
    try {
      await action();
      // authStateChanges emits the signed-in user.
    } on FirebaseAuthException catch (e) {
      emit(AuthState(email: state.email, error: _messageFor(e)));
    } catch (_) {
      emit(const AuthState(error: 'Something went wrong. Try again.'));
    }
  }

  Future<void> logout() => _auth.signOut();

  static String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'This email already has an account. Log in instead.';
      case 'weak-password':
        return 'Password too weak - use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a minute and try again.';
      case 'network-request-failed':
        return 'No connection. Check your internet and try again.';
      default:
        return 'Authentication failed (${e.code}).';
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

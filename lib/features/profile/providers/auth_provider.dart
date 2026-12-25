import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:earnjoy/data/remote/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabase;
  StreamSubscription<AuthState>? _authSub;

  bool _isLoading = false;
  String? _error;

  AuthProvider(this._supabase) {
    _authSub = _supabase.onAuthStateChange?.listen((_) {
      notifyListeners();
    });
  }

  User? get authUser => _supabase.currentAuthUser;
  bool get isSignedIn => _supabase.isSignedIn;
  bool get isAnonymous => _supabase.isAnonymous;
  String? get email => authUser?.email;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> signInAnonymous() async {
    return _runAuthAction(() => _supabase.signInAnonymous());
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    return _runAuthAction(() => _supabase.signUpWithEmail(email, password));
  }

  Future<bool> signInWithEmail(String email, String password) async {
    return _runAuthAction(() => _supabase.signInWithEmail(email, password));
  }

  Future<void> signOut() async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      await _supabase.signOut();
    } on AuthException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<dynamic> Function() action) async {
    _error = null;
    _isLoading = true;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

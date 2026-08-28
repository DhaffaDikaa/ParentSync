import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/auth_repository.dart';
import '../../../core/services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _authRepository.currentUser;

  AuthProvider() {
    _authRepository.authStateChanges.listen((event) {
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String?> signInAndCheckRoom(String email, String password) async {
    _setLoading(true);
    try {
      await _authRepository.signIn(email: email, password: password);
      _errorMessage = null;

      await NotificationService.initializeAndSaveToken();

      final userId = _authRepository.currentUser!.id;
      final roomData = await Supabase.instance.client
          .from('rooms')
          .select('id')
          .or('creator_id.eq.$userId,partner_id.eq.$userId')
          .limit(1)
          .maybeSingle();

      if (roomData != null) {
        return '/home';
      } else {
        return '/room-selection';
      }
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e) {
      _errorMessage = "Terjadi kesalahan saat login.";
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp(
    String email,
    String password,
    String username, {
    String role = 'Mom',
  }) async {
    _setLoading(true);
    try {
      await _authRepository.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );
      _errorMessage = null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = "Gagal membuat profil pengguna.";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _authRepository.signOut();
    _setLoading(false);
  }
}

import 'package:flutter/material.dart';
import 'package:qr_reader/providers/db_provider1.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String username, String password) async {
    final user = await DBProvider1.db.loginUsuario(username, password);
    
    if (user != null) {
      _currentUser = user;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  Future<bool> register(String username, String password) async {
    final newUser = UserModel(username: username, password: password);
    final res = await DBProvider1.db.nuevoUsuario(newUser);
    
    if (res > 0) {
      _currentUser = newUser;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  void logout() {
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }
}
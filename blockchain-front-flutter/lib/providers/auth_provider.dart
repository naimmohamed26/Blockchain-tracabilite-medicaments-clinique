import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/jwt_decoder.dart';

class AuthProvider with ChangeNotifier {
  final ApiService apiService;
  final SharedPreferences prefs;

  User? _user;
  String? _token;
  bool _isLoading = false;

  AuthProvider({
    required this.apiService,
    required this.prefs,
  }) {
    _loadStoredAuth();
  }

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isLoading => _isLoading;

  void _loadStoredAuth() {
    _token = prefs.getString('token');
    final userJson = prefs.getString('user');
    if (_token != null) {
      try {
        // Si on a un token, essayer de décoder le JWT pour mettre à jour les infos
        final jwtPayload = JwtDecoder.decode(_token!);
        if (jwtPayload != null) {
          final jwtUsername = JwtDecoder.getUsername(_token!);
          final roles = JwtDecoder.getRoles(_token!);
          final userRole = roles?.isNotEmpty == true
              ? roles!.first.toUpperCase().replaceAll('ROLE_', '')
              : 'USER';

          _user = User(
            id: jwtPayload['id'] as int? ?? 0,
            username: jwtUsername ?? '',
            nomComplet:
                jwtPayload['nomComplet'] as String? ?? jwtUsername ?? '',
            email: jwtPayload['email'] as String? ?? '',
            role: userRole,
          );
        } else if (userJson != null) {
          // Fallback sur les données stockées
          _user = User.fromJson(
            Map<String, dynamic>.from(
              const JsonDecoder().convert(userJson),
            ),
          );
        }
        apiService.setToken(_token!);
      } catch (e) {
        // Erreur de parsing, on nettoie
        prefs.remove('token');
        prefs.remove('user');
      }
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.login(username, password);
      _token = response['token'] as String;
      apiService.setToken(_token!);

      // Sauvegarder le token
      await prefs.setString('token', _token!);

      // Décoder le JWT pour obtenir les informations utilisateur
      final jwtPayload = JwtDecoder.decode(_token!);
      final jwtUsername = JwtDecoder.getUsername(_token!) ?? username;
      final roles = JwtDecoder.getRoles(_token!);
      final userRole = roles?.isNotEmpty == true
          ? roles!.first.toUpperCase().replaceAll('ROLE_', '')
          : 'USER';

      // Créer l'utilisateur avec les informations du JWT
      _user = User(
        id: jwtPayload?['id'] as int? ?? 0,
        username: jwtUsername,
        nomComplet: jwtPayload?['nomComplet'] as String? ?? jwtUsername,
        email: jwtPayload?['email'] as String? ?? '',
        role: userRole,
      );
      await prefs.setString(
          'user', const JsonEncoder().convert(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await apiService.register(data);
      _token = response['token'] as String;
      apiService.setToken(_token!);

      await prefs.setString('token', _token!);

      _user = User(
        id: 0,
        username: data['username'] as String,
        nomComplet: data['nomComplet'] as String,
        email: data['email'] as String,
        role: data['role'] as String,
      );
      await prefs.setString(
          'user', const JsonEncoder().convert(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _user = null;
    _token = null;
    prefs.remove('token');
    prefs.remove('user');
    notifyListeners();
  }
}

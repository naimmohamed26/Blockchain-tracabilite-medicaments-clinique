import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/colis.dart';
import '../models/transfert.dart';
import '../models/historique.dart';
import '../models/audit.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';
  late Dio _dio;
  final SharedPreferences? prefs;

  ApiService({this.prefs}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Intercepteur pour ajouter le token JWT
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (prefs != null) {
          final token = prefs!.getString('token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expiré ou invalide
          prefs?.remove('token');
          prefs?.remove('user');
        }
        return handler.next(error);
      },
    ));
  }

  void setToken(String token) {
    prefs?.setString('token', token);
  }

  // Auth
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await _dio.post('/auth/register', data: data);
    return response.data;
  }

  // Users
  Future<List<User>> getUsers() async {
    final response = await _dio.get('/users');
    return (response.data as List)
        .map((e) => User.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Organisations
  Future<List<Organisation>> getOrganisations() async {
    final response = await _dio.get('/organisations');
    return (response.data as List)
        .map((e) => Organisation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Organisation> createOrganisation(Map<String, dynamic> data) async {
    final response = await _dio.post('/organisations', data: data);
    return Organisation.fromJson(response.data);
  }

  Future<Organisation> updateOrganisation(
      int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/organisations/$id', data: data);
    return Organisation.fromJson(response.data);
  }

  Future<void> deleteOrganisation(int id) async {
    await _dio.delete('/organisations/$id');
  }

  // Médicaments
  Future<List<MedicamentInfo>> getMedicaments() async {
    final response = await _dio.get('/medicaments');
    return (response.data as List)
        .map((e) => MedicamentInfo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MedicamentInfo> createMedicament(Map<String, dynamic> data) async {
    final response = await _dio.post('/medicaments', data: data);
    return MedicamentInfo.fromJson(response.data);
  }

  Future<MedicamentInfo> updateMedicament(
      int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/medicaments/$id', data: data);
    return MedicamentInfo.fromJson(response.data);
  }

  Future<void> deleteMedicament(int id) async {
    await _dio.delete('/medicaments/$id');
  }

  // Lots
  Future<List<dynamic>> getLots() async {
    final response = await _dio.get('/lots');
    return response.data as List;
  }

  Future<dynamic> createLot(Map<String, dynamic> data) async {
    final response = await _dio.post('/lots', data: data);
    return response.data;
  }

  Future<dynamic> updateLot(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/lots/$id', data: data);
    return response.data;
  }

  Future<void> deleteLot(int id) async {
    await _dio.delete('/lots/$id');
  }

  // Users
  Future<void> deleteUser(int id) async {
    await _dio.delete('/users/$id');
  }

  Future<User> updateUser(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/users/$id', data: data);
    return User.fromJson(response.data);
  }

  // Colis
  Future<List<ColisPhysique>> getColis() async {
    final response = await _dio.get('/colis');
    return (response.data as List)
        .map((e) => ColisPhysique.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ColisPhysique> getColisByIdentifiant(String identifiant) async {
    final response = await _dio.get('/colis/$identifiant');
    return ColisPhysique.fromJson(response.data);
  }

  Future<ColisPhysique> createColis(Map<String, dynamic> data) async {
    final response = await _dio.post('/colis', data: data);
    return ColisPhysique.fromJson(response.data);
  }

  Future<ColisPhysique> receptionColis(
      String identifiant, String username) async {
    final response = await _dio.post(
      '/colis/reception',
      queryParameters: {
        'identifiant': identifiant,
        'username': username,
      },
    );
    return ColisPhysique.fromJson(response.data);
  }

  // Historique
  Future<ColisHistoriqueDto> getHistorique(String identifiant) async {
    final response = await _dio.get('/colis/$identifiant/historique');
    return ColisHistoriqueDto.fromJson(response.data);
  }

  // Transferts
  Future<List<DemandeTransfert>> getTransferts({
    String? status,
    String? demandeur,
    int? orgSourceId,
    int? orgDestId,
  }) async {
    final response = await _dio.get('/transferts', queryParameters: {
      if (status != null) 'status': status,
      if (demandeur != null) 'demandeur': demandeur,
      if (orgSourceId != null) 'orgSourceId': orgSourceId,
      if (orgDestId != null) 'orgDestId': orgDestId,
    });
    return (response.data as List)
        .map((e) => DemandeTransfert.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DemandeTransfert> createTransfert(Map<String, dynamic> data) async {
    final response = await _dio.post('/transferts', data: data);
    return DemandeTransfert.fromJson(response.data);
  }

  Future<DemandeTransfert> approveTransfert(int id, String username) async {
    final response = await _dio.post(
      '/transferts/$id/approve',
      queryParameters: {'username': username},
    );
    return DemandeTransfert.fromJson(response.data);
  }

  Future<DemandeTransfert> cancelTransfert(int id, String username) async {
    final response = await _dio.post(
      '/transferts/$id/cancel',
      queryParameters: {'username': username},
    );
    return DemandeTransfert.fromJson(response.data);
  }

  // Audit
  Future<AuditResultDto> auditColis(String identifiantColis) async {
    final response = await _dio.get('/audit/$identifiantColis');
    return AuditResultDto.fromJson(response.data);
  }
}

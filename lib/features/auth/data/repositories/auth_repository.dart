import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/api_service.dart';
import '../models/auth_models.dart';

/// AuthRepository — Couche d'accès aux données d'authentification
///
/// Responsable de :
/// - Appels API login/register/logout
/// - Stockage sécurisé du token (FlutterSecureStorage)
/// - Lecture du profil en cache
class AuthRepository {
  final ApiService _apiService;
  final FlutterSecureStorage _secureStorage;

  AuthRepository({
    required ApiService apiService,
    required FlutterSecureStorage secureStorage,
  })  : _apiService = apiService,
        _secureStorage = secureStorage;

  // =========================================================
  // Méthodes publiques
  // =========================================================

  /// Connexion avec numéro de téléphone algérien et mot de passe.
  Future<AuthResponse> login({
    required String telephone,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _apiService.dio.post(
        ApiConstants.login,
        data: {
          'telephone': _normalizePhone(telephone),
          'password': password,
          'remember_me': rememberMe,
        },
      );

      try {
        final authResponse = AuthResponse.fromJson(response.data);
        await _secureStorage.write(
          key: ApiConstants.tokenKey,
          value: authResponse.token,
        );
        return authResponse;
      } catch (e) {
        throw Exception('Réponse inattendue du serveur: ${response.data}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Inscription d'un nouvel agriculteur.
  Future<AuthResponse> register({
    required String nom,
    required String prenom,
    required String telephone,
    required String password,
    required String passwordConfirmation,
    required String nomExploitation,
    required String wilaya,
    required String commune,
    required double surfaceTotale,
    required String typeCulture,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiService.dio.post(
        ApiConstants.register,
        data: {
          'nom': nom.trim(),
          'prenom': prenom.trim(),
          'telephone': _normalizePhone(telephone),
          'password': password,
          'password_confirmation': passwordConfirmation,
          'nom_exploitation': nomExploitation.trim(),
          'wilaya': wilaya.trim(),
          'commune': commune.trim(),
          'surface_totale': surfaceTotale,
          'type_culture': typeCulture.trim(),
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );

      try {
        final authResponse = AuthResponse.fromJson(response.data);
        await _secureStorage.write(
          key: ApiConstants.tokenKey,
          value: authResponse.token,
        );
        return authResponse;
      } catch (e) {
        throw Exception('Réponse inattendue du serveur: ${response.data}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Déconnexion : révocation du token côté serveur.
  Future<void> logout() async {
    try {
      await _apiService.dio.post(ApiConstants.logout);
    } finally {
      // Toujours supprimer le token local, même si l'API échoue
      await _secureStorage.delete(key: ApiConstants.tokenKey);
    }
  }

  /// Récupérer le profil de l'utilisateur connecté.
  Future<UserModel> getProfile() async {
    try {
      final response = await _apiService.dio.get(ApiConstants.me);
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Vérifier si un token valide existe localement.
  Future<bool> hasValidToken() async {
    final token = await _secureStorage.read(key: ApiConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  /// Lire le token stocké.
  Future<String?> getStoredToken() async {
    return _secureStorage.read(key: ApiConstants.tokenKey);
  }

  // =========================================================
  // Utilitaires privés
  // =========================================================

  /// Normalise le numéro de téléphone (supprime espaces et tirets)
  String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[\s\-\+]'), '');
  }

  /// Transforme les erreurs Dio en exceptions claires
  Exception _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return Exception('La connexion a expiré. Vérifiez votre réseau.');
    }

    if (e.type == DioExceptionType.connectionError) {
      return Exception('Impossible de contacter le serveur. Vérifiez votre connexion.');
    }

    // Erreur avec réponse du serveur
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (statusCode == 422) {
      // Erreurs de validation Laravel
      final errors = data['errors'] as Map<String, dynamic>?;
      final firstError = errors?.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return Exception(firstError.first.toString());
      }
      return Exception(data['message'] ?? 'Données invalides.');
    }

    if (statusCode == 401) {
      return Exception('Numéro de téléphone ou mot de passe incorrect.');
    }

    if (statusCode == 429) {
      return Exception('Trop de tentatives. Réessayez dans quelques minutes.');
    }

    return Exception(
      data?['message'] ?? 'Une erreur inattendue est survenue.',
    );
  }
}

/// Provider du repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Ces providers doivent être définis dans core/providers/
  return AuthRepository(
    apiService: ref.read(apiServiceProvider),
    secureStorage: ref.read(secureStorageProvider),
  );
});

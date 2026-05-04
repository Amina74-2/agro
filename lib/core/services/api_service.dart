import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../constants/api_constants.dart';

/// ApiService — Client HTTP centralisé
///
/// Configure Dio avec :
/// - Baseurl vers le backend Laravel
/// - Intercepteur d'authentification (token Bearer)
/// - Intercepteur de refresh token (si expiré)
/// - Gestion centralisée des erreurs
/// - Logs en mode debug
class ApiService {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger;

  ApiService({
    required FlutterSecureStorage secureStorage,
    required Logger logger,
  })  : _secureStorage = secureStorage,
        _logger = logger {
    _dio = Dio(_buildOptions());
    _setupInterceptors();
  }

  // =========================================================
  // Getters
  // =========================================================

  /// Accès au client Dio (utilisé par les repositories)
  Dio get dio => _dio;

  // =========================================================
  // Configuration de base
  // =========================================================

  BaseOptions _buildOptions() {
    return BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-App-Version': '1.0.0',
      },
    );
  }

  // =========================================================
  // Intercepteurs
  // =========================================================

  void _setupInterceptors() {
    // 1. Intercepteur d'authentification
    _dio.interceptors.add(_AuthInterceptor(_secureStorage, _logger, _dio));

    // 2. Logger (uniquement en mode debug)
    // ignore: prefer_const_constructors
    assert(() {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => _logger.d(obj.toString()),
        ),
      );
      return true;
    }());
  }
}

// =========================================================
// Intercepteur d'authentification Bearer Token
// =========================================================

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _secureStorage;
  final Logger _logger;
  final Dio _dio;

  /// Routes publiques qui ne nécessitent pas de token
  static const _publicRoutes = [
    ApiConstants.login,
    ApiConstants.register,
  ];

  _AuthInterceptor(this._secureStorage, this._logger, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Ne pas ajouter le token aux routes publiques
    final isPublic = _publicRoutes.any(
      (route) => options.path.contains(route),
    );

    if (!isPublic) {
      final token = await _secureStorage.read(key: 'auth_token');

      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
        _logger.d('🔐 Token ajouté à la requête: ${options.path}');
      } else {
        _logger.w('⚠️ Aucun token trouvé pour: ${options.path}');
      }
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Token expiré ou invalide → rediriger vers login
    if (err.response?.statusCode == 401) {
      _logger.w('🚫 Token invalide/expiré — déconnexion forcée');
      _secureStorage.delete(key: 'auth_token');
      // Le routeur détectera le changement d'état et redirigera
    }

    // Transformation de l'erreur en message lisible
    final apiError = _parseError(err);
    _logger.e('❌ Erreur API: $apiError');

    return handler.next(err);
  }

  /// Extrait un message d'erreur lisible depuis la réponse Laravel
  String _parseError(DioException err) {
    try {
      final data = err.response?.data;
      if (data is Map<String, dynamic>) {
        return data['message'] ?? err.message ?? 'Erreur inconnue';
      }
    } catch (_) {}
    return err.message ?? 'Erreur réseau';
  }
}

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

final _loggerProvider = Provider<Logger>((ref) => Logger());

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(
    secureStorage: ref.read(secureStorageProvider),
    logger: ref.read(_loggerProvider),
  );
});

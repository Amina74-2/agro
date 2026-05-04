/// ApiConstants — URLs et endpoints de l'API AgroVision
///
/// Centralisation de toutes les constantes réseau.
/// Modifier uniquement ici pour changer l'URL de base.
class ApiConstants {
  ApiConstants._(); // Classe non-instanciable

  // =========================================================
  // URL de base
  // =========================================================

  /// URL de l'API en développement
  /// - Émulateur Android : 10.0.2.2
  /// - Téléphone physique : IP locale de la machine (ex: 192.168.1.15)
  static const String _devBaseUrl = 'http://127.0.0.1:8000/api';

  /// URL de l'API en production
  static const String _prodBaseUrl = 'https://api.agrovision.dz/api';

  /// URL active (changer ici pour passer en prod)
  static const String baseUrl = _devBaseUrl;

  // =========================================================
  // Endpoints Auth
  // =========================================================

  static const String login     = '/auth/login';
  static const String register  = '/auth/register';
  static const String logout    = '/auth/logout';
  static const String me        = '/auth/me';
  static const String profile   = '/auth/profile';

  // =========================================================
  // Endpoints Métier
  // =========================================================

  static const String dashboard = '/dashboard';
  static const String parcelles = '/parcelles';
  static const String drones    = '/drones';
  static const String scans     = '/scans';

  // =========================================================
  // Clés de stockage sécurisé
  // =========================================================

  static const String tokenKey      = 'auth_token';
  static const String userDataKey   = 'user_data';

  // =========================================================
  // Timeouts
  // =========================================================

  static const int connectTimeoutSec = 30;
  static const int receiveTimeoutSec = 60;
}

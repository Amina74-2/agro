import 'package:flutter/foundation.dart';

/// UserModel — Représente un agriculteur authentifié
///
/// Correspond au UserResource Laravel.
@immutable
class UserModel {
  final int id;
  final String nom;
  final String prenom;
  final String nomComplet;
  final String telephone;
  final ExploitationModel exploitation;
  final String membreDepuis;

  const UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.nomComplet,
    required this.telephone,
    required this.exploitation,
    required this.membreDepuis,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final exploitationJson = json['exploitation'] as Map<String, dynamic>?;
    return UserModel(
      id: json['id'] as int,
      nom: (json['nom'] ?? '') as String,
      prenom: (json['prenom'] ?? '') as String,
      nomComplet: (json['nom_complet'] ?? '${json['prenom'] ?? ''} ${json['nom'] ?? ''}').toString().trim(),
      telephone: (json['telephone'] ?? '') as String,
      exploitation: exploitationJson != null
          ? ExploitationModel.fromJson(exploitationJson)
          : const ExploitationModel(
              nom: '', wilaya: '', commune: '',
              surface: 0, typeCulture: '',
            ),
      membreDepuis: json['membre_depuis'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'nom_complet': nomComplet,
        'telephone': telephone,
        'exploitation': exploitation.toJson(),
        'membre_depuis': membreDepuis,
      };

  /// Initiales pour l'avatar (ex: "KB" pour Karim Benali)
  String get initiales {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }
}

/// ExploitationModel — Informations de l'exploitation agricole
@immutable
class ExploitationModel {
  final String nom;
  final String wilaya;
  final String commune;
  final double surface;        // en hectares
  final String typeCulture;
  final double? latitude;
  final double? longitude;

  const ExploitationModel({
    required this.nom,
    required this.wilaya,
    required this.commune,
    required this.surface,
    required this.typeCulture,
    this.latitude,
    this.longitude,
  });

  factory ExploitationModel.fromJson(Map<String, dynamic> json) {
    final coords = json['coordonnees'] as Map<String, dynamic>?;
    // Support surface/surface_totale pour compatibilité backend
    final surfaceRaw = json['surface'] ?? json['surface_totale'];
    return ExploitationModel(
      nom: (json['nom'] ?? json['nom_exploitation'] ?? '') as String,
      wilaya: (json['wilaya'] ?? '') as String,
      commune: (json['commune'] ?? '') as String,
      surface: surfaceRaw != null ? (surfaceRaw as num).toDouble() : 0.0,
      typeCulture: (json['type_culture'] ?? '') as String,
      latitude: coords?['lat'] != null ? (coords!['lat'] as num).toDouble() : null,
      longitude: coords?['lng'] != null ? (coords!['lng'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'wilaya': wilaya,
        'commune': commune,
        'surface': surface,
        'type_culture': typeCulture,
      };

  String get localisation => '$commune, $wilaya';
}

// =========================================================
// AuthResponse — Réponse combinée user + token
// =========================================================

@immutable
class AuthResponse {
  final bool success;
  final String message;
  final UserModel user;
  final String token;

  const AuthResponse({
    required this.success,
    required this.message,
    required this.user,
    required this.token,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return AuthResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
    );
  }
}

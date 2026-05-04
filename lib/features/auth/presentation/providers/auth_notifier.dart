import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';

// =========================================================
// État d'authentification
// =========================================================

/// Représente l'état complet d'authentification.
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.user,
    this.errorMessage,
  });

  /// État initial : non authentifié, pas de chargement
  factory AuthState.initial() => const AuthState();

  /// Copie avec modifications (immutabilité)
  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

// =========================================================
// AuthNotifier — Gestionnaire d'état d'authentification
// =========================================================

/// Gère toutes les transitions d'état liées à l'authentification.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(AuthState.initial()) {
    // Vérifier si un token valide existe au démarrage
    _checkAuthStatus();
  }

  // =========================================================
  // Initialisation
  // =========================================================

  /// Vérifie l'état d'authentification au démarrage de l'app.
  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    try {
      final hasToken = await _repository.hasValidToken();
      if (hasToken) {
        // Token présent → charger le profil pour vérifier sa validité
        final user = await _repository.getProfile();
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: user,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (_) {
      // Token invalide → déconnexion silencieuse
      await _repository.logout();
      state = AuthState.initial();
    }
  }

  // =========================================================
  // Actions publiques
  // =========================================================

  /// Connexion par numéro de téléphone.
  Future<bool> login({
    required String telephone,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _repository.login(
        telephone: telephone,
        password: password,
        rememberMe: rememberMe,
      );

      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: response.user,
      );

      return true; // Succès
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false; // Échec
    }
  }

  /// Inscription d'un nouvel agriculteur.
  Future<bool> register({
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
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _repository.register(
        nom: nom,
        prenom: prenom,
        telephone: telephone,
        password: password,
        passwordConfirmation: passwordConfirmation,
        nomExploitation: nomExploitation,
        wilaya: wilaya,
        commune: commune,
        surfaceTotale: surfaceTotale,
        typeCulture: typeCulture,
        latitude: latitude,
        longitude: longitude,
      );

      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: response.user,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  /// Déconnexion de l'utilisateur.
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _repository.logout();
    state = AuthState.initial();
  }

  /// Effacer le message d'erreur (après affichage).
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// =========================================================
// Providers Riverpod
// =========================================================

/// Provider principal de l'état d'authentification
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

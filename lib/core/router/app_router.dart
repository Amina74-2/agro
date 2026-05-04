import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/parcelles/presentation/screens/parcelles_screen.dart';
import '../../features/profil/presentation/screens/profil_screen.dart';
import '../../features/main/presentation/screens/main_shell_screen.dart';
import '../../features/auth/presentation/providers/auth_notifier.dart';

/// Routes nommées pour éviter les chaînes hardcodées
class AppRoutes {
  static const splash      = '/';
  static const onboarding  = '/onboarding';
  static const login       = '/login';
  static const register    = '/register';
  static const main        = '/main';
  static const dashboard   = '/main/dashboard';
  static const carte       = '/main/carte';
  static const historique  = '/main/historique';
  static const profil      = '/main/profil';
}

// Pont Riverpod → ChangeNotifier pour GoRouter.refreshListenable.
// Crée le GoRouter UNE SEULE FOIS et notifie le router quand l'état
// d'auth change, sans recréer toute la pile de navigation.
class _RouterListenable extends ChangeNotifier {
  _RouterListenable(Ref ref) {
    ref.listen<AuthState>(authStateProvider, (_, __) => notifyListeners());
  }
}

/// Provider du routeur (accessible via Riverpod)
final appRouterProvider = Provider<GoRouter>((ref) {
  final listenable = _RouterListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: listenable,
    debugLogDiagnostics: true, // À désactiver en production

    // -------------------------------------------------------
    // Redirection globale basée sur l'état d'auth
    // -------------------------------------------------------
    redirect: (context, state) {
      final authState  = ref.read(authStateProvider);
      final isLoggedIn = authState.isAuthenticated;
      final isLoading  = authState.isLoading;

      final isAuthRoute   = state.matchedLocation == AppRoutes.login ||
                            state.matchedLocation == AppRoutes.register ||
                            state.matchedLocation == AppRoutes.onboarding;
      final isSplashRoute = state.matchedLocation == AppRoutes.splash;

      // Laisser le splash gérer lui-même tant que le check auth est en cours
      if (isSplashRoute || isLoading) return null;

      // Non connecté → écran de connexion
      if (!isLoggedIn && !isAuthRoute) return AppRoutes.onboarding;

      // Déjà connecté → rediriger immédiatement vers dashboard
      if (isLoggedIn && isAuthRoute) return AppRoutes.dashboard;

      return null; // Pas de redirection
    },

    // -------------------------------------------------------
    // Définition des routes
    // -------------------------------------------------------
    routes: [
      // Splash screen (chargement initial)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding (première visite)
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _fadeTransitionPage(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),

      // Connexion
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _slideUpPage(
          state: state,
          child: const LoginScreen(),
        ),
      ),

      // Inscription
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => _slideUpPage(
          state: state,
          child: const RegisterScreen(),
        ),
      ),

      // Shell principal avec navigation bas de page
      ShellRoute(
        builder: (context, state, child) => MainShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.carte,
            builder: (context, state) => const ParcellesScreen(),
          ),
          GoRoute(
            path: AppRoutes.historique,
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Historique')),
            ),
          ),
          GoRoute(
            path: AppRoutes.profil,
            builder: (context, state) => const ProfilScreen(),
          ),
        ],
      ),
    ],

    // Page d'erreur personnalisée
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable: ${state.error}'),
      ),
    ),
  );
});

// =========================================================
// Helpers pour les transitions de pages
// =========================================================

/// Transition fade (apparition en fondu)
CustomTransitionPage<void> _fadeTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, _, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}

/// Transition slide up (remontée depuis le bas)
CustomTransitionPage<void> _slideUpPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, _, child) {
      final tween = Tween(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));

      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}

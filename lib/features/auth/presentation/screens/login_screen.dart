import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_widgets.dart';

/// LoginScreen — Connexion par numéro de téléphone algérien
///
/// Fonctionnalités :
/// - Validation numéro algérien (05/06/07 + 8 chiffres)
/// - Affichage/masquage du mot de passe
/// - Gestion des erreurs inline
/// - Loading state pendant la requête
/// - Navigation vers Register
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  // Contrôleurs
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  // État local
  bool _obscurePassword = true;
  bool _rememberMe = false;

  // Animation d'entrée
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _animController.dispose();
    super.dispose();
  }

  // =========================================================
  // Validation
  // =========================================================

  /// Valide le numéro de téléphone algérien
  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le numéro de téléphone est obligatoire';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    final regex = RegExp(r'^0[567][0-9]{8}$');
    if (!regex.hasMatch(cleaned)) {
      return 'Numéro invalide (ex: 0550123456)';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire';
    }
    if (value.length < 8) {
      return 'Au moins 8 caractères requis';
    }
    return null;
  }

  // =========================================================
  // Actions
  // =========================================================

  Future<void> _handleLogin() async {
    // Fermer le clavier
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authStateProvider.notifier).login(
      telephone: _phoneController.text.trim(),
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );

    if (mounted && !success) {
      final error = ref.read(authStateProvider).errorMessage;
      _showErrorSnackbar(error ?? 'Connexion échouée');
    }
    // Si succès, le routeur redirige automatiquement via GoRouter
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.backgroundTertiary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // --- En-tête ---
                    _buildHeader(),
                    const SizedBox(height: 40),

                    // --- Champ téléphone ---
                    AgroTextField(
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      label: 'Numéro de téléphone',
                      hint: '0550 123 456',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9\s]')),
                        LengthLimitingTextInputFormatter(13),
                      ],
                      validator: _validatePhone,
                      onFieldSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_passwordFocus),
                    ),
                    const SizedBox(height: 16),

                    // --- Champ mot de passe ---
                    AgroTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      label: 'Mot de passe',
                      hint: '••••••••',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      validator: _validatePassword,
                      onFieldSubmitted: (_) => _handleLogin(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- Se souvenir de moi ---
                    _buildRememberMe(),
                    const SizedBox(height: 36),

                    // --- Bouton connexion ---
                    AgroButton(
                      label: 'Se connecter',
                      isLoading: authState.isLoading,
                      onPressed: authState.isLoading ? null : _handleLogin,
                    ),
                    const SizedBox(height: 32),

                    // --- Lien inscription ---
                    _buildRegisterLink(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // Sous-widgets de build
  // =========================================================

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icône de téléphone stylisée
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppTheme.accentGreen.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.accentGreen.withOpacity(0.2),
            ),
          ),
          child: const Icon(
            Icons.phone_android,
            color: AppTheme.accentGreen,
            size: 24,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Connexion',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Entrez votre numéro algérien pour accéder à votre exploitation.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _buildRememberMe() {
    return Row(
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: _rememberMe,
            onChanged: (v) => setState(() => _rememberMe = v ?? false),
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppTheme.accentGreen;
              }
              return AppTheme.backgroundTertiary;
            }),
            checkColor: AppTheme.backgroundPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            side: BorderSide(
              color: AppTheme.textTertiary.withOpacity(0.5),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Se souvenir de moi',
          style: GoogleFonts.dmSans(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: GestureDetector(
        onTap: () => context.pushReplacement(AppRoutes.register),
        child: RichText(
          text: TextSpan(
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
            children: [
              const TextSpan(text: 'Pas encore de compte ? '),
              TextSpan(
                text: 'S\'inscrire',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

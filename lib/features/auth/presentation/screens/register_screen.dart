import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/auth_notifier.dart';
import '../widgets/auth_widgets.dart';

/// RegisterScreen — Inscription en 2 étapes
///
/// Étape 1 : Informations personnelles (nom, prénom, téléphone, mot de passe)
/// Étape 2 : Informations de l'exploitation (nom, wilaya, commune, surface, culture)
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalSteps = 2;

  // Gestion des étapes
  int _currentStep = 0;
  final PageController _pageController = PageController();

  // Clés de formulaire par étape
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();

  // Contrôleurs — Étape 1
  final _nomController        = TextEditingController();
  final _prenomController     = TextEditingController();
  final _phoneController      = TextEditingController();
  final _passwordController   = TextEditingController();
  final _confirmPwController  = TextEditingController();

  // Contrôleurs — Étape 2
  final _exploitationController = TextEditingController();
  final _wilayaController       = TextEditingController();
  final _communeController      = TextEditingController();
  final _surfaceController      = TextEditingController();
  final _cultureController      = TextEditingController();

  // State visuel
  bool _obscurePw = true;
  bool _obscureConfirmPw = true;

  // Animation
  late AnimationController _animController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nomController.dispose();
    _prenomController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPwController.dispose();
    _exploitationController.dispose();
    _wilayaController.dispose();
    _communeController.dispose();
    _surfaceController.dispose();
    _cultureController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // =========================================================
  // Validateurs
  // =========================================================

  String? _validateRequired(String? v, String fieldName) {
    if (v == null || v.trim().isEmpty) return '$fieldName est obligatoire';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Le numéro est obligatoire';
    final cleaned = v.replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^0[567][0-9]{8}$').hasMatch(cleaned)) {
      return 'Format invalide · Ex: 0550 12 34 56';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Le mot de passe est obligatoire';
    if (v.length < 8) return 'Minimum 8 caractères';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Au moins une majuscule requise';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Au moins un chiffre requis';
    return null;
  }

  String? _validateConfirmPassword(String? v) {
    if (v == null || v.isEmpty) return 'Confirmez le mot de passe';
    if (v != _passwordController.text) return 'Les mots de passe ne correspondent pas';
    return null;
  }

  String? _validateSurface(String? v) {
    if (v == null || v.trim().isEmpty) return 'La surface est obligatoire';
    final num = double.tryParse(v.replaceAll(',', '.'));
    if (num == null) return 'Entrez un nombre valide';
    if (num < 0.1) return 'Surface minimale : 0.1 ha';
    if (num > 10000) return 'Surface maximale : 10 000 ha';
    return null;
  }

  // =========================================================
  // Navigation entre étapes
  // =========================================================

  void _nextStep() {
    FocusScope.of(context).unfocus();

    if (_currentStep == 0) {
      if (!_formKeyStep1.currentState!.validate()) return;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _prevStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.pop();
    }
  }

  // =========================================================
  // Soumission finale
  // =========================================================

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    if (!_formKeyStep2.currentState!.validate()) return;

    final success = await ref.read(authStateProvider.notifier).register(
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      telephone: _phoneController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPwController.text,
      nomExploitation: _exploitationController.text.trim(),
      wilaya: _wilayaController.text.trim(),
      commune: _communeController.text.trim(),
      surfaceTotale: double.parse(
        _surfaceController.text.replaceAll(',', '.'),
      ),
      typeCulture: _cultureController.text.trim(),
    );

    if (mounted && !success) {
      final error = ref.read(authStateProvider).errorMessage;
      _showError(error ?? 'Inscription échouée');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
        backgroundColor: AppTheme.error.withOpacity(0.9),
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
          onPressed: _prevStep,
        ),
        title: Text(
          'Inscription',
          style: GoogleFonts.dmSans(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: Column(
            children: [
              // --- Indicateur de progression ---
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
                child: StepIndicator(
                  currentStep: _currentStep,
                  totalSteps: _totalSteps,
                  labels: const ['Profil', 'Exploitation'],
                ),
              ),

              // --- Contenu paginé ---
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // Étape 1 : Informations personnelles
                    _buildStep1(),
                    // Étape 2 : Informations exploitation
                    _buildStep2(authState.isLoading),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // Étape 1 : Profil personnel
  // =========================================================

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Form(
        key: _formKeyStep1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // Titre
            Text('Votre profil', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 6),
            Text(
              'Informations personnelles et accès au compte.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),

            // Prénom + Nom côte à côte
            Row(
              children: [
                Expanded(
                  child: AgroTextField(
                    controller: _prenomController,
                    label: 'Prénom',
                    hint: 'Karim',
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => _validateRequired(v, 'Le prénom'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AgroTextField(
                    controller: _nomController,
                    label: 'Nom',
                    hint: 'Benali',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => _validateRequired(v, 'Le nom'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Téléphone
            AgroTextField(
              controller: _phoneController,
              label: 'Numéro de téléphone',
              hint: '0550 12 34 56',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9\s]')),
                LengthLimitingTextInputFormatter(13),
              ],
              validator: _validatePhone,
              helperText: 'Algérien : commence par 05, 06 ou 07',
            ),
            const SizedBox(height: 16),

            // Mot de passe
            AgroTextField(
              controller: _passwordController,
              label: 'Mot de passe',
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePw,
              validator: _validatePassword,
              helperText: 'Min. 8 car. · 1 majuscule · 1 chiffre',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePw ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscurePw = !_obscurePw),
              ),
            ),
            const SizedBox(height: 16),

            // Confirmer mot de passe
            AgroTextField(
              controller: _confirmPwController,
              label: 'Confirmer le mot de passe',
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscureConfirmPw,
              validator: _validateConfirmPassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPw ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirmPw = !_obscureConfirmPw),
              ),
            ),
            const SizedBox(height: 36),

            // Bouton suivant
            AgroButton(
              label: 'Continuer',
              icon: Icons.arrow_forward,
              onPressed: _nextStep,
            ),
            const SizedBox(height: 20),

            // Lien connexion
            Center(
              child: GestureDetector(
                onTap: () => context.pushReplacement(AppRoutes.login),
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.dmSans(fontSize: 14, color: AppTheme.textSecondary),
                    children: [
                      const TextSpan(text: 'Déjà inscrit ? '),
                      TextSpan(
                        text: 'Se connecter',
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
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // Étape 2 : Informations exploitation agricole
  // =========================================================

  Widget _buildStep2(bool isLoading) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Form(
        key: _formKeyStep2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // Titre
            Text('Votre exploitation', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 6),
            Text(
              'Ces informations permettent de calibrer les modèles IA.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),

            // Nom de l'exploitation
            AgroTextField(
              controller: _exploitationController,
              label: 'Nom de l\'exploitation',
              hint: 'Ferme El-Najah',
              prefixIcon: Icons.home_work_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (v) => _validateRequired(v, 'Le nom de l\'exploitation'),
            ),
            const SizedBox(height: 16),

            // Wilaya + Commune côte à côte
            Row(
              children: [
                Expanded(
                  child: AgroTextField(
                    controller: _wilayaController,
                    label: 'Wilaya',
                    hint: 'Meknès',
                    prefixIcon: Icons.location_city_outlined,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => _validateRequired(v, 'La wilaya'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AgroTextField(
                    controller: _communeController,
                    label: 'Commune',
                    hint: 'Commune',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => _validateRequired(v, 'La commune'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Surface totale
            AgroTextField(
              controller: _surfaceController,
              label: 'Surface totale (hectares)',
              hint: '8.5',
              prefixIcon: Icons.straighten_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
              ],
              validator: _validateSurface,
              helperText: 'Ex: 8.5 pour 8 hectares et demi',
            ),
            const SizedBox(height: 16),

            // Type de culture
            AgroTextField(
              controller: _cultureController,
              label: 'Type de culture principale',
              hint: 'Blé, orge, tomate, vigne...',
              prefixIcon: Icons.grass_outlined,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => _validateRequired(v, 'Le type de culture'),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 12),

            // Note informative sur le GPS
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.accentGreen.withOpacity(0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentGreen.withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.gps_fixed,
                    color: AppTheme.accentGreen,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Votre position GPS sera récupérée automatiquement pour localiser l\'exploitation sur la carte.',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),

            // Bouton inscription finale
            AgroButton(
              label: 'Créer mon compte',
              isLoading: isLoading,
              onPressed: isLoading ? null : _handleRegister,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

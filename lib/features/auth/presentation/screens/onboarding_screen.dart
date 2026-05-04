import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  // Animations
  late AnimationController _droneController;
  late AnimationController _fadeController;
  late Animation<double> _droneFloat;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();

    // Animation de flottement du drone (boucle infinie)
    _droneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _droneFloat = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _droneController, curve: Curves.easeInOut),
    );

    // Animation d'apparition du contenu bas
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));
  }

  @override
  void dispose() {
    _droneController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Stack(
        children: [
          // --- Fond : cercles concentriques en arrière-plan ---
          Positioned.fill(
            child: CustomPaint(painter: _ConcentricCirclesPainter()),
          ),

          // --- Coins de viewfinder (style drone) ---
          Positioned(
            top: 80, left: 24,
            child: _ViewfinderCorner(corner: _Corner.topLeft),
          ),
          Positioned(
            top: 80, right: 24,
            child: _ViewfinderCorner(corner: _Corner.topRight),
          ),
          Positioned(
            bottom: size.height * 0.38, left: 24,
            child: _ViewfinderCorner(corner: _Corner.bottomLeft),
          ),
          Positioned(
            bottom: size.height * 0.38, right: 24,
            child: _ViewfinderCorner(corner: _Corner.bottomRight),
          ),

          // --- Drone animé au centre ---
          Positioned(
            top: size.height * 0.12,
            left: 0, right: 0,
            height: size.height * 0.45,
            child: Center(
              child: AnimatedBuilder(
                animation: _droneFloat,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _droneFloat.value),
                  child: child,
                ),
                child: const _DroneSvg(size: 120),
              ),
            ),
          ),

          // --- Contenu bas : titre + boutons ---
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideUp,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge logo
                      _LogoBadge(),
                      const SizedBox(height: 20),

                      // Titre principal
                      _MainTitle(),
                      const SizedBox(height: 16),

                      // Sous-titre descriptif
                      Text(
                        'Cartographie du stress hydrique par drone et IA. '
                        'Pour chaque parcelle, savoir où arroser  et quand.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 40),

                      // CTA principal
                      ElevatedButton(
                        onPressed: () => context.push(AppRoutes.register),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Commencer',
                              style: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.backgroundPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              size: 18,
                              color: AppTheme.backgroundPrimary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // CTA secondaire
                      OutlinedButton(
                        onPressed: () => context.push(AppRoutes.login),
                        child: Text(
                          'J\'ai déjà un compte',
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),

                      // Mention "Powered by Deep Learning"
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          'v2.4 — POWERED BY DEEP LEARNING',
                          style: GoogleFonts.dmMono(
                            fontSize: 10,
                            color: AppTheme.textTertiary,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// Widgets composants
// =========================================================

/// Badge logo AgroVision (icône + texte)
class _LogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.agriculture,
          color: AppTheme.accentGreen,
          size: 18,
        ),
        const SizedBox(width: 8),
        Text(
          'AgroVision',
          style: GoogleFonts.dmSans(
            color: AppTheme.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Titre principal avec "avant" en vert italique Playfair
class _MainTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.playfairDisplay(
          fontSize: 38,
          fontWeight: FontWeight.w800,
          color: AppTheme.textPrimary,
          height: 1.15,
        ),
        children: [
          const TextSpan(text: 'Voyez la soif\n'),
          TextSpan(
            text: 'avant ',
            style: GoogleFonts.playfairDisplay(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              color: AppTheme.accentGreen,
            ),
          ),
          const TextSpan(text: 'vos cultures.'),
        ],
      ),
    );
  }
}

/// SVG du drone dessiné avec CustomPaint
class _DroneSvg extends StatelessWidget {
  final double size;
  const _DroneSvg({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DronePainter()),
    );
  }
}

/// Coin de viewfinder (L-shape)
enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _ViewfinderCorner extends StatelessWidget {
  final _Corner corner;
  const _ViewfinderCorner({required this.corner});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24, height: 24,
      child: CustomPaint(painter: _CornerPainter(corner: corner)),
    );
  }
}

// =========================================================
// Painters
// =========================================================

/// Peint les cercles concentriques verts en arrière-plan
class _ConcentricCirclesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.38);
    final paint = Paint()
      ..color = AppTheme.accentGreen.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Dessiner 5 cercles concentriques
    for (int i = 1; i <= 5; i++) {
      canvas.drawCircle(center, i * 60.0, paint);
    }

    // Cercle central légèrement plus visible
    paint.color = AppTheme.accentGreen.withOpacity(0.12);
    canvas.drawCircle(center, 60, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peint l'icône de drone (quadricoptère simplifié)
class _DronePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final armLength = size.width * 0.28;
    final propRadius = size.width * 0.14;

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final bodyPaint = Paint()
      ..color = AppTheme.accentGreen
      ..style = PaintingStyle.fill;

    // Corps central (petit carré arrondi)
    final bodyRect = Rect.fromCenter(
      center: center,
      width: 16,
      height: 16,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(4)),
      bodyPaint,
    );

    // LED verte au centre du corps
    canvas.drawCircle(center, 3, Paint()..color = AppTheme.accentGreen);

    // Bras du drone (diagonaux)
    final arms = [
      Offset(-armLength, -armLength),
      Offset(armLength, -armLength),
      Offset(-armLength, armLength),
      Offset(armLength, armLength),
    ];

    for (final arm in arms) {
      final propCenter = center + arm;
      // Bras
      canvas.drawLine(center, propCenter, linePaint);
      // Hélice (cercle)
      canvas.drawCircle(propCenter, propRadius, circlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Peint un coin de viewfinder (L-shape)
class _CornerPainter extends CustomPainter {
  final _Corner corner;
  _CornerPainter({required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accentGreen.withOpacity(0.6)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const len = 16.0;

    switch (corner) {
      case _Corner.topLeft:
        canvas.drawLine(Offset.zero, Offset(len, 0), paint);
        canvas.drawLine(Offset.zero, Offset(0, len), paint);
        break;
      case _Corner.topRight:
        canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
        canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
        break;
      case _Corner.bottomLeft:
        canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
        canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), paint);
        break;
      case _Corner.bottomRight:
        canvas.drawLine(Offset(size.width, size.height), Offset(size.width - len, size.height), paint);
        canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - len), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.corner != corner;
}

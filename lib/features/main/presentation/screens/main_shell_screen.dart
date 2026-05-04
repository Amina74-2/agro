import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';

class MainShellScreen extends StatelessWidget {
  final Widget child;
  const MainShellScreen({super.key, required this.child});

  static const _routes = [
    AppRoutes.dashboard,
    AppRoutes.carte,
    AppRoutes.historique,
    AppRoutes.profil,
  ];

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(AppRoutes.carte))      return 1;
    if (location.startsWith(AppRoutes.historique)) return 2;
    if (location.startsWith(AppRoutes.profil))     return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      backgroundColor: context.bgPrimary,
      body: child,
      bottomNavigationBar: _AgroBottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) => context.go(_routes[index]),
      ),
    );
  }
}

class _AgroBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  const _AgroBottomNavBar({required this.currentIndex, required this.onTap});

  Future<void> _openCamera(BuildContext context) async {
    final picker = ImagePicker();
    await picker.pickImage(source: ImageSource.camera);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.bgSecondary,
        border: Border(
          top: BorderSide(
            color: context.bgTertiary.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                iconSelected: Icons.home,
                label: 'Accueil',
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.map_outlined,
                iconSelected: Icons.map,
                label: 'Carte',
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _CameraNavButton(onTap: () => _openCamera(context)),
              _NavItem(
                icon: Icons.history_outlined,
                iconSelected: Icons.history,
                label: 'Historique',
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.person_outline,
                iconSelected: Icons.person,
                label: 'Profil',
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconSelected;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.iconSelected,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? iconSelected : icon,
              color: isSelected ? context.accent : context.textTertiary,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: isSelected ? context.accent : context.textTertiary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraNavButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CameraNavButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: context.accent,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.accent.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.camera_alt_outlined, color: context.bgPrimary, size: 24),
      ),
    );
  }
}

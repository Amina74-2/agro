import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class ProfilScreen extends ConsumerStatefulWidget {
  const ProfilScreen({super.key});

  @override
  ConsumerState<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends ConsumerState<ProfilScreen> with WidgetsBindingObserver {
  bool _notifications = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncNotificationStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncNotificationStatus();
  }

  Future<void> _syncNotificationStatus() async {
    final status = await Permission.notification.status;
    if (mounted) setState(() => _notifications = status.isGranted);
  }

  Future<void> _handleNotificationToggle(bool value) async {
    if (value) {
      final status = await Permission.notification.request();
      if (!mounted) return;
      if (status.isGranted) {
        setState(() => _notifications = true);
      } else if (status.isPermanentlyDenied) {
        _showSettingsDialog();
      } else {
        setState(() => _notifications = false);
      }
    } else {
      _showSettingsDialog();
    }
  }

  void _showSettingsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Notifications',
            style: GoogleFonts.playfairDisplay(color: context.textPrimary)),
        content: Text(
          'Modifiez les notifications dans les paramètres de l\'application.',
          style: GoogleFonts.dmSans(color: context.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Annuler',
                style: GoogleFonts.dmSans(color: context.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: Text('Paramètres',
                style: GoogleFonts.dmSans(color: context.accent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).user;
    final isDark = ref.watch(themeProvider);

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: context.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header avatar + nom ──
              _buildHeader(context, user),
              const SizedBox(height: 20),

              // ── Infos personnelles ──
              _buildInfoCard(context, user),
              const SizedBox(height: 20),

              // ── Ferme ──
              _buildFermeCard(context, user),
              const SizedBox(height: 24),

              // ── Préférences ──
              const _SectionLabel(label: 'PRÉFÉRENCES'),
              const SizedBox(height: 10),
              _buildPreferencesSection(context, isDark),
              const SizedBox(height: 32),

              // ── Déconnexion ──
              _buildLogoutButton(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, user) {
    return Row(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Color(0xFF8B5A2B),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              user.initiales,
              style: GoogleFonts.dmSans(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.nomComplet,
                style: GoogleFonts.playfairDisplay(
                    color: context.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 12, color: context.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    'Membre depuis ${user.membreDepuis}',
                    style: GoogleFonts.dmSans(
                        color: context.textTertiary, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, user) {
    return _Card(
      children: [
        _InfoRow(
          icon: Icons.phone_outlined,
          label: 'Téléphone',
          value: user.telephone,
        ),
        _Separator(),
        _InfoRow(
          icon: Icons.location_on_outlined,
          label: 'Localisation',
          value: '${user.exploitation.commune}, ${user.exploitation.wilaya}',
        ),
      ],
    );
  }

  Widget _buildFermeCard(BuildContext context, user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(label: 'MON EXPLOITATION'),
        const SizedBox(height: 10),
        _Card(
          children: [
            _InfoRow(
              icon: Icons.agriculture_outlined,
              label: 'Ferme',
              value: user.exploitation.nom,
            ),
            _Separator(),
            _InfoRow(
              icon: Icons.landscape_outlined,
              label: 'Surface',
              value: '${user.exploitation.surface} hectares',
            ),
            _Separator(),
            _InfoRow(
              icon: Icons.grass_outlined,
              label: 'Culture',
              value: user.exploitation.typeCulture,
            ),
            _Separator(),
            _InfoRow(
              icon: Icons.map_outlined,
              label: 'Wilaya',
              value: user.exploitation.wilaya,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return TextButton(
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: context.bgSecondary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text('Déconnexion',
                style: GoogleFonts.playfairDisplay(color: context.textPrimary)),
            content: Text('Voulez-vous vraiment vous déconnecter ?',
                style: GoogleFonts.dmSans(color: context.textSecondary)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Annuler',
                    style: GoogleFonts.dmSans(color: context.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Déconnecter',
                    style: GoogleFonts.dmSans(color: AppTheme.error)),
              ),
            ],
          ),
        );
        if (confirm == true && mounted) {
          await ref.read(authStateProvider.notifier).logout();
        }
      },
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.error,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.logout, size: 18),
          const SizedBox(width: 8),
          Text('Se déconnecter',
              style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection(BuildContext context, bool isDark) {
    return _Card(
      children: [
        _PreferenceTile(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          value: _notifications,
          onChanged: _handleNotificationToggle,
        ),
        _Separator(),
        _PreferenceTile(
          icon: Icons.dark_mode_outlined,
          title: 'Mode sombre',
          value: isDark,
          onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
        ),
      ],
    );
  }
}

// =========================================================
// Sous-widgets
// =========================================================

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
          fontSize: 11,
          color: context.textTertiary,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w500),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.bgSecondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.textSecondary),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.dmSans(
                color: context.textSecondary, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.dmSans(
                color: context.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 46),
      height: 0.5,
      color: context.bgTertiary.withValues(alpha: 0.5),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final void Function(bool) onChanged;

  const _PreferenceTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: context.textSecondary, size: 20),
      title: Text(title,
          style: GoogleFonts.dmSans(
              color: context.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: context.accent,
        activeTrackColor: context.accent.withValues(alpha: 0.3),
        inactiveThumbColor: context.textTertiary,
        inactiveTrackColor: context.bgTertiary,
      ),
    );
  }
}

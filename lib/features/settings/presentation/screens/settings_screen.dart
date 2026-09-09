import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../home/presentation/providers/consent_provider.dart';
import '../../../search/presentation/providers/search_history_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final searchHistory = ref.watch(searchHistoryProvider);
    final showIcons = MediaQuery.of(context).size.width > 340;

    return Scaffold(
      backgroundColor: context.surfaceColor,
      appBar: AppBar(
        title: Text(
          'Pengaturan',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: context.textPrimaryColor,
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // ─── Theme Section ───
          const _SectionLabel('Tampilan antarmuka'),
          _SettingsCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _IconBadge(Icons.palette_outlined, color: context.accentColor),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tema aplikasi',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                color: context.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _themeModeLabel(themeMode),
                              style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: showIcons ? const Icon(Icons.brightness_auto, size: 16) : null,
                            label: const Text('Sistem', style: TextStyle(fontSize: 11.5)),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: showIcons ? const Icon(Icons.light_mode_outlined, size: 16) : null,
                            label: const Text('Terang', style: TextStyle(fontSize: 11.5)),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: showIcons ? const Icon(Icons.dark_mode_outlined, size: 16) : null,
                            label: const Text('Gelap', style: TextStyle(fontSize: 11.5)),
                          ),
                        ],
                        selected: {themeMode},
                        style: SegmentedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          side: BorderSide(color: context.borderColor),
                        ),
                        onSelectionChanged: (s) {
                          HapticFeedback.lightImpact();
                          ref.read(themeModeProvider.notifier).setThemeMode(s.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── Data & Privacy Section ───
          const _SectionLabel('Data dan privasi'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.history,
                iconColor: context.accentColor,
                title: 'Riwayat pencarian',
                subtitle: searchHistory.isEmpty
                    ? 'Belum ada data tersimpan'
                    : '${searchHistory.length} kata kunci tersimpan di perangkat',
                trailing: searchHistory.isEmpty
                    ? null
                    : _CountBadge(searchHistory.length),
                onTap: searchHistory.isEmpty
                    ? null
                    : () => _showClearHistoryDialog(context, ref),
              ),
              Divider(height: 1, thickness: 1, color: context.borderColor),
              _SettingsTile(
                icon: Icons.verified_user_outlined,
                iconColor: AppTokens.statusSuccess,
                title: 'Persetujuan UU PDP',
                subtitle: 'Izin pengolahan data publik aktif',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.isDark
                        ? AppTokens.statusSuccessBgDark
                        : AppTokens.statusSuccessBgLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Disetujui',
                    style: TextStyle(
                      color: AppTokens.statusSuccess,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onTap: () => _showRevokeConsentDialog(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── Tentang Section ───
          const _SectionLabel('Tentang aplikasi'),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_outline,
                iconColor: context.textMutedColor,
                title: 'Versi aplikasi',
                subtitle: 'PDDikti Explorer v1.0.0 (Build 1)',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.accentMutedColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Stabil',
                    style: TextStyle(
                      color: context.accentColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                onTap: null,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── Danger Zone ───
          const _SectionLabel('Zona tindakan penting', danger: true),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.logout,
                iconColor: AppTokens.statusDanger,
                title: 'Tarik persetujuan dan keluar',
                subtitle: 'Membatalkan izin UU PDP dan menutup sesi aplikasi.',
                trailing: Icon(Icons.chevron_right, size: 16, color: context.textMutedColor),
                titleColor: AppTokens.statusDanger,
                onTap: () => _showRevokeConsentDialog(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // ─── Brand Showcase ───
          const _BrandShowcase(),

          const SizedBox(height: 24),

          Center(
            child: Text(
              'PDDikti Kemendiktisaintek RI',
              style: TextStyle(
                color: context.textMutedColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Mengikuti setelan sistem perangkat',
      ThemeMode.light => 'Mode terang aktif',
      ThemeMode.dark => 'Mode gelap aktif',
    };
  }

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.surfaceElevatedColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.borderColor),
        ),
        title: Text(
          'Hapus riwayat pencarian?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: context.textPrimaryColor,
          ),
        ),
        content: Text(
          'Seluruh kata kunci pencarian yang tersimpan pada perangkat ini akan dihapus permanen.',
          style: TextStyle(
            fontSize: 13,
            color: context.textMutedColor,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: context.textMutedColor)),
          ),
          FilledButton(
            onPressed: () {
              ref.read(searchHistoryProvider.notifier).clearHistory();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Riwayat pencarian berhasil dibersihkan'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.statusDanger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showRevokeConsentDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.surfaceElevatedColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.borderColor),
        ),
        icon: const Icon(Icons.warning_amber_rounded, color: AppTokens.statusWarning, size: 32),
        title: Text(
          'Tarik persetujuan data?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: context.textPrimaryColor,
          ),
        ),
        content: Text(
          'Dengan menarik persetujuan privasi UU PDP, akses penelusuran data akan dihentikan sampai Anda menyetujui kembali ketentuan pada layar beranda.',
          style: TextStyle(
            fontSize: 13,
            color: context.textMutedColor,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: context.textMutedColor)),
          ),
          FilledButton(
            onPressed: () {
              ref.read(consentProvider.notifier).revokeConsent();
              Navigator.pop(ctx);
              context.go('/');
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.statusDanger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Tarik dan Keluar'),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final bool danger;
  const _SectionLabel(this.title, {this.danger = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8, top: 4),
        child: Text(
          title,
          style: TextStyle(
            color: danger ? AppTokens.statusDanger : context.textPrimaryColor,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: context.surfaceElevatedColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(children: children),
      );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: _IconBadge(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: titleColor ?? context.textPrimaryColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
        ),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      );
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge(this.icon, {required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: color),
      );
}

class _CountBadge extends StatelessWidget {
  final int count;
  const _CountBadge(this.count);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: context.accentMutedColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$count',
          style: TextStyle(
            color: context.accentColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _BrandShowcase extends StatelessWidget {
  const _BrandShowcase();

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Ekosistem teknologi'),
        Container(
          decoration: BoxDecoration(
            color: context.surfaceElevatedColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.borderColor),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const _BrandLogoItem(
                imagePath: 'assets/images/google.png',
                label: 'Google',
                height: 24,
              ),
              _BrandLogoItem(
                imagePath: 'assets/images/github.png',
                label: 'GitHub',
                height: 24,
                imageColor: isDark ? Colors.white : Colors.black87,
              ),
              const _BrandLogoItem(
                imagePath: 'assets/images/android.png',
                label: 'Android',
                height: 24,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BrandLogoItem extends StatelessWidget {
  final String imagePath;
  final String label;
  final double height;
  final Color? imageColor;

  const _BrandLogoItem({
    required this.imagePath,
    required this.label,
    required this.height,
    this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Image.asset(
        imagePath,
        height: height,
        color: imageColor,
        errorBuilder: (context, error, stackTrace) {
          return Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: context.textMutedColor,
            ),
          );
        },
      ),
    );
  }
}

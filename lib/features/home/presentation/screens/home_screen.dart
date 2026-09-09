import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../search/presentation/providers/search_history_provider.dart';
import '../../../search/presentation/providers/search_provider.dart';
import '../providers/consent_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consentAsync = ref.watch(consentProvider);
    final history = ref.watch(searchHistoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: context.surfaceColor,
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              physics: const ClampingScrollPhysics(),
              children: [
                // ─── Header Utility Bar ───
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: context.surfaceElevatedColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: context.borderColor),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: Image.asset(
                            'assets/images/pirate_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PDDikti',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.settings_outlined,
                        size: 20,
                        color: context.textMutedColor,
                      ),
                      onPressed: () => context.push('/settings'),
                      tooltip: 'Pengaturan',
                      style: IconButton.styleFrom(
                        backgroundColor: context.surfaceElevatedColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: context.borderColor),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ─── Hero Statement ───
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PDDikti Explorer',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Verifikasi resmi data perguruan tinggi, program studi, dosen, dan mahasiswa di seluruh Indonesia.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: context.textMutedColor,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ─── Primary Search Bar ───
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.push('/search');
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: context.surfaceElevatedColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: context.accentColor,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Cari universitas, prodi, dosen, mahasiswa...',
                            style: TextStyle(
                              color: context.textMutedColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_return,
                          size: 16,
                          color: context.textMutedColor,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ─── Directory Categories ───
                Text(
                  'Kategori direktori',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 12),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    final crossAxisCount = isWide ? 4 : 2;
                    final aspectRatio = isWide ? 1.4 : 1.35;

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: aspectRatio,
                      children: [
                        _CategoryTile(
                          icon: Icons.account_balance_outlined,
                          title: 'Perguruan Tinggi',
                          subtitle: 'Universitas & Institut',
                          onTap: () {
                            ref.read(activeFilterProvider.notifier).state = SearchFilter.pt;
                            context.push('/search?q=universitas');
                          },
                        ),
                        _CategoryTile(
                          icon: Icons.school_outlined,
                          title: 'Program Studi',
                          subtitle: 'Jurusan & Jenjang',
                          onTap: () {
                            ref.read(activeFilterProvider.notifier).state = SearchFilter.prodi;
                            context.push('/search?q=informatika');
                          },
                        ),
                        _CategoryTile(
                          icon: Icons.badge_outlined,
                          title: 'Dosen',
                          subtitle: 'Tenaga Pendidik',
                          onTap: () {
                            ref.read(activeFilterProvider.notifier).state = SearchFilter.dosen;
                            context.push('/search?q=dosen');
                          },
                        ),
                        _CategoryTile(
                          icon: Icons.person_outline,
                          title: 'Mahasiswa',
                          subtitle: 'Peserta Didik',
                          onTap: () {
                            ref.read(activeFilterProvider.notifier).state = SearchFilter.mahasiswa;
                            context.push('/search?q=mahasiswa');
                          },
                        ),
                      ],
                    );
                  },
                ),

                // ─── Recent Searches (if available) ───
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pencarian terakhir',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimaryColor,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(searchHistoryProvider.notifier).clearHistory(),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Hapus riwayat',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textMutedColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: context.surfaceElevatedColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      children: history.take(4).map((q) {
                        final isLast = q == history.take(4).last;
                        return Column(
                          children: [
                            ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 2),
                              leading: Icon(
                                Icons.history,
                                size: 18,
                                color: context.textMutedColor,
                              ),
                              title: Text(
                                q,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: context.textPrimaryColor,
                                ),
                              ),
                              trailing: Icon(
                                Icons.north_west,
                                size: 14,
                                color: context.textMutedColor,
                              ),
                              onTap: () {
                                ref.read(searchQueryProvider.notifier).state = q;
                                context.push('/search?q=$q');
                              },
                            ),
                            if (!isLast)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: context.borderColor,
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),

          // ─── PDP Consent Overlay ───
          consentAsync.when(
            data: (hasConsent) {
              if (hasConsent) return const SizedBox.shrink();
              return _ConsentOverlay(ref: ref);
            },
            loading: () => Container(
              color: context.surfaceColor,
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => _ConsentOverlay(ref: ref),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceElevatedColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.accentMutedColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: context.accentColor,
                  size: 20,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimaryColor,
                      letterSpacing: -0.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.textMutedColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentOverlay extends StatelessWidget {
  final WidgetRef ref;
  const _ConsentOverlay({required this.ref});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned.fill(
      child: Container(
        color: context.surfaceColor.withValues(alpha: 0.98),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: context.surfaceElevatedColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Image.asset(
                            'assets/images/pirate_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Persetujuan Pengolahan Data',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: context.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Sesuai UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP), kami meminta izin Anda untuk memproses permintaan data publik dari server PDDikti.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.textMutedColor,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.surfaceElevatedColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: const Column(
                          children: [
                            _ConsentItem(
                              icon: Icons.language,
                              title: 'Koneksi API PDDikti',
                              description: 'Mengambil data terbuka dari endpoint resmi kementerian.',
                            ),
                            SizedBox(height: 14),
                            _ConsentItem(
                              icon: Icons.search,
                              title: 'Transmisi Kata Kunci',
                              description: 'Mengirimkan nama atau nomor induk untuk pencarian data.',
                            ),
                            SizedBox(height: 14),
                            _ConsentItem(
                              icon: Icons.storage_outlined,
                              title: 'Penyimpanan Preferensi Lokal',
                              description: 'Menyimpan riwayat pencarian dan pilihan tema pada perangkat.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          ref.read(consentProvider.notifier).grantConsent();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: context.accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Setujui dan Lanjutkan',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          if (Platform.isAndroid) {
                            SystemNavigator.pop();
                          } else {
                            exit(0);
                          }
                        },
                        child: const Text(
                          'Tolak dan Keluar',
                          style: TextStyle(
                            color: AppTokens.statusDanger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ConsentItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ConsentItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: context.accentColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.textMutedColor,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

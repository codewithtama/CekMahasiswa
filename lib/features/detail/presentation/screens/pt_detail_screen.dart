import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_tokens.dart';
import '../providers/detail_provider.dart';

class PtDetailScreen extends ConsumerWidget {
  final String idPt;
  const PtDetailScreen({super.key, required this.idPt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(ptDetailProvider(idPt));
    final prodiCountAsync = ref.watch(ptJumlahProdiProvider(idPt));
    final mhsCountAsync = ref.watch(ptJumlahMhsProvider(idPt));
    final dosenCountAsync = ref.watch(ptJumlahDosenProvider(idPt));

    return Scaffold(
      backgroundColor: context.surfaceColor,
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(
          message: e.toString(),
          onRetry: () {
            ref.invalidate(ptDetailProvider(idPt));
            ref.invalidate(ptJumlahProdiProvider(idPt));
            ref.invalidate(ptJumlahMhsProvider(idPt));
            ref.invalidate(ptJumlahDosenProvider(idPt));
          },
        ),
        data: (json) {
          final data = json['data'] as Map<String, dynamic>? ?? {};
          final shortName = data['nm_singkat']?.toString() ?? data['nama_singkat']?.toString() ?? '';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 160,
                pinned: true,
                backgroundColor: context.surfaceElevatedColor,
                title: Text(
                  shortName.isNotEmpty ? shortName : 'Detail Kampus',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimaryColor,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: context.accentMutedColor,
                    child: Center(
                      child: Image.network(
                        'https://api-pddikti.kemdiktisaintek.go.id/pt/logo/$idPt',
                        headers: const {
                          'Accept': 'image/*, */*',
                          'Host': 'api-pddikti.kemdiktisaintek.go.id',
                          'Origin': 'https://pddikti.kemdiktisaintek.go.id',
                          'Referer': 'https://pddikti.kemdiktisaintek.go.id/',
                          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
                        },
                        height: 72,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.account_balance,
                          size: 56,
                          color: context.accentColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      data['nama_pt']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kode PT: ${data['kode_pt']?.toString() ?? '-'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textMutedColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ─── Statistics Grid ───
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(
                            label: 'Program studi',
                            value: prodiCountAsync.when(
                              data: (j) => (j['data']?['jumlah_prodi'] ?? j['jumlah_prodi'] ?? '-').toString(),
                              loading: () => '...',
                              error: (_, __) => '-',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Mahasiswa',
                            value: mhsCountAsync.when(
                              data: (j) => (j['data']?['jumlah_mahasiswa'] ?? j['jumlah_mahasiswa'] ?? '-').toString(),
                              loading: () => '...',
                              error: (_, __) => '-',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Dosen',
                            value: dosenCountAsync.when(
                              data: (j) => (j['data']?['jumlah_dosen'] ?? j['jumlah_dosen'] ?? '-').toString(),
                              loading: () => '...',
                              error: (_, __) => '-',
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ─── Details List ───
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.surfaceElevatedColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profil perguruan tinggi',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(label: 'Bentuk perguruan tinggi', value: data['kelompok']?.toString() ?? '-'),
                          _InfoRow(label: 'Status kelembagaan', value: data['status_pt']?.toString() ?? '-'),
                          _InfoRow(label: 'Akreditasi institusi', value: data['akreditasi_pt']?.toString() ?? '-'),
                          _InfoRow(label: 'Provinsi', value: data['provinsi_pt']?.toString() ?? '-'),
                          _InfoRow(label: 'Kota / Kabupaten', value: data['kab_kota_pt']?.toString() ?? '-'),
                          _InfoRow(label: 'Alamat resmi', value: data['alamat']?.toString() ?? '-'),
                          _InfoRow(label: 'Nomor telepon', value: data['no_tel']?.toString() ?? '-'),
                          _InfoRow(label: 'Website', value: data['website']?.toString() ?? '-'),
                          _InfoRow(label: 'Email', value: data['email']?.toString() ?? '-'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: context.surfaceElevatedColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.accentColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: context.textMutedColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: Text(
                label,
                style: TextStyle(color: context.textMutedColor, fontSize: 12.5),
              ),
            ),
            Expanded(
              child: Text(
                value.isNotEmpty ? value : '-',
                style: TextStyle(
                  color: context.textPrimaryColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 48, color: context.textMutedColor),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textMutedColor),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../providers/detail_provider.dart';

class ProdiDetailScreen extends ConsumerWidget {
  final String idProdi;
  const ProdiDetailScreen({super.key, required this.idProdi});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(prodiDetailProvider(idProdi));
    final numAsync = ref.watch(prodiDescProvider(idProdi));

    return Scaffold(
      backgroundColor: context.surfaceColor,
      appBar: AppBar(
        title: Text(
          'Detail Program Studi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: context.textPrimaryColor,
          ),
        ),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            e.toString(),
            style: TextStyle(color: context.textMutedColor),
          ),
        ),
        data: (json) {
          final data = json['data'] as Map<String, dynamic>? ?? {};
          final idPt = data['id_sp']?.toString();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // ─── Header Block ───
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
                      data['nama_prodi']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (idPt != null && idPt.isNotEmpty)
                      InkWell(
                        onTap: () => context.push('/pt/$idPt'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              data['nama_pt']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.accentColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.open_in_new, size: 12, color: context.accentColor),
                          ],
                        ),
                      )
                    else
                      Text(
                        data['nama_pt']?.toString() ?? '',
                        style: TextStyle(fontSize: 13, color: context.textMutedColor),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ─── Number Statistics Block ───
              numAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (numJson) {
                  final d = numJson['data'] as Map<String, dynamic>? ?? {};
                  return Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Jumlah mahasiswa',
                          value: d['jumlah_mahasiswa']?.toString() ?? '-',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(
                          label: 'Jumlah dosen',
                          value: d['jumlah_dosen']?.toString() ?? '-',
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 14),

              // ─── Academic Spec Block ───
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
                      'Informasi program studi',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Row(label: 'Jenjang pendidikan', value: data['jenj_didik']?.toString() ?? '-'),
                    _Row(label: 'Akreditasi program', value: data['akreditasi']?.toString() ?? '-'),
                    _Row(label: 'Status keaktifan', value: data['status']?.toString() ?? '-'),
                    _Row(label: 'Bidang keilmuan', value: data['kel_bidang']?.toString() ?? '-'),
                    _Row(
                      label: 'Tanggal berdiri',
                      value: data['tgl_berdiri'] != null
                          ? data['tgl_berdiri'].toString().split('T')[0]
                          : '-',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            style: TextStyle(fontSize: 11, color: context.textMutedColor),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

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

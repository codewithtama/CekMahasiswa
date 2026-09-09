import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../providers/detail_provider.dart';
import '../widgets/share_preview_dialog.dart';

class MhsDetailScreen extends ConsumerWidget {
  final String idMhs;
  const MhsDetailScreen({super.key, required this.idMhs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(mhsDetailProvider(idMhs));

    return Scaffold(
      backgroundColor: context.surfaceColor,
      appBar: AppBar(
        title: Text(
          'Detail Mahasiswa',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: context.textPrimaryColor,
          ),
        ),
        actions: [
          detailAsync.when(
            data: (json) {
              final data = json['data'] as Map<String, dynamic>? ?? {};
              if (data.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.share_outlined, size: 20, color: context.textMutedColor),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => SharePreviewDialog(
                      data: data,
                      type: 'mahasiswa',
                    ),
                  );
                },
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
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
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // ─── Header Dossier ───
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.surfaceElevatedColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: context.accentMutedColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (data['nama']?.toString() ?? '?')[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['nama']?.toString() ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: context.isDark ? AppTokens.surfaceDark : AppTokens.surfaceLight,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: context.borderColor),
                            ),
                            child: Text(
                              'NIM: ${data['nim']?.toString() ?? '-'}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: context.textMutedColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ─── Verification Spec Block ───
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
                      'Informasi akademik',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DataRow(label: 'Jenis kelamin', value: data['jenis_kelamin']?.toString() ?? '-'),
                    _DataRow(label: 'Tanggal masuk', value: data['tanggal_masuk']?.toString() ?? '-'),
                    _DataRow(label: 'Status mahasiswa', value: data['status_saat_ini']?.toString() ?? '-'),
                    _DataRow(label: 'Jenis pendaftaran', value: data['jenis_daftar']?.toString() ?? '-'),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ─── Institution Block ───
              Material(
                color: context.surfaceElevatedColor,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () {
                    final idPt = data['id_pt']?.toString();
                    if (idPt != null && idPt.isNotEmpty) {
                      context.push('/pt/$idPt');
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Perguruan tinggi & program studi',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textMutedColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 12, color: context.textMutedColor),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data['prodi']?.toString() ?? '-',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: context.accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data['nama_pt']?.toString() ?? '-',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;
  const _DataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
}

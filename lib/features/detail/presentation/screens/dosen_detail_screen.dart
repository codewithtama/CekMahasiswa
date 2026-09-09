import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../providers/detail_provider.dart';
import '../widgets/share_preview_dialog.dart';

class DosenDetailScreen extends ConsumerWidget {
  final String idDosen;
  const DosenDetailScreen({super.key, required this.idDosen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(dosenProfileProvider(idDosen));
    final studyAsync = ref.watch(dosenStudyHistoryProvider(idDosen));
    final teachingAsync = ref.watch(dosenTeachingHistoryProvider(idDosen));
    final penelitianAsync = ref.watch(dosenPenelitianProvider(idDosen));
    final pengabdianAsync = ref.watch(dosenPengabdianProvider(idDosen));
    final karyaAsync = ref.watch(dosenKaryaProvider(idDosen));
    final patenAsync = ref.watch(dosenPatenProvider(idDosen));

    return Scaffold(
      backgroundColor: context.surfaceColor,
      appBar: AppBar(
        title: Text(
          'Profil Dosen',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: context.textPrimaryColor,
          ),
        ),
        actions: [
          profileAsync.when(
            data: (json) {
              final data = json['data'] as Map<String, dynamic>? ?? {};
              if (data.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.share_outlined, size: 20, color: context.textMutedColor),
                onPressed: () {
                  final List<dynamic> eduList = studyAsync.when<List<dynamic>>(
                    data: (js) {
                      final rawData = js['data'];
                      if (rawData is List) {
                        return rawData;
                      } else if (rawData is Map) {
                        return rawData['riwayat_pendidikan'] as List? ?? [];
                      }
                      return [];
                    },
                    loading: () => [],
                    error: (_, __) => [],
                  );
                  final List<dynamic> teachingList = teachingAsync.when<List<dynamic>>(
                    data: (js) {
                      final rawData = js['data'];
                      return rawData is List ? rawData : [];
                    },
                    loading: () => [],
                    error: (_, __) => [],
                  );

                  showDialog(
                    context: context,
                    builder: (context) => SharePreviewDialog(
                      data: data,
                      type: 'dosen',
                      eduHistory: eduList,
                      teachingHistory: teachingList,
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
      body: profileAsync.when(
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
                        (data['nama_dosen']?.toString().isNotEmpty == true)
                            ? data['nama_dosen'].toString()[0].toUpperCase()
                            : '?',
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
                            data['nama_dosen']?.toString() ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['jabatan_akademik']?.toString() ?? 'Tenaga Pengajar',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textMutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ─── Identification Block ───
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
                      'Informasi kepegawaian',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Row(label: 'NIDN', value: data['nidn']?.toString() ?? '-'),
                    _Row(label: 'Pendidikan tertinggi', value: data['pendidikan_tertinggi']?.toString() ?? '-'),
                    _Row(label: 'Ikatan kerja', value: data['status_ikatan_kerja']?.toString() ?? '-'),
                    _Row(label: 'Status keaktifan', value: data['status_aktivitas']?.toString() ?? '-'),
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
                              'Homebase perguruan tinggi',
                              style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 12, color: context.textMutedColor),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data['nama_pt']?.toString() ?? '-',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: context.accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data['nama_prodi']?.toString() ?? '-',
                          style: TextStyle(fontSize: 12.5, color: context.textPrimaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              _HistorySection(
                title: 'Riwayat pendidikan',
                asyncValue: studyAsync,
                field: 'riwayat_pendidikan',
              ),

              const SizedBox(height: 14),

              _TeachingSection(asyncValue: teachingAsync),

              const SizedBox(height: 14),

              _PortfolioSection(
                title: 'Penelitian',
                icon: Icons.science_outlined,
                asyncValue: penelitianAsync,
              ),

              _PortfolioSection(
                title: 'Pengabdian masyarakat',
                icon: Icons.people_outline,
                asyncValue: pengabdianAsync,
              ),

              _PortfolioSection(
                title: 'Karya publikasi',
                icon: Icons.auto_stories_outlined,
                asyncValue: karyaAsync,
              ),

              _PortfolioSection(
                title: 'Paten & HKI',
                icon: Icons.gavel_outlined,
                asyncValue: patenAsync,
              ),

              const SizedBox(height: 20),
            ],
          );
        },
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

class _HistorySection extends StatelessWidget {
  final String title;
  final AsyncValue<Map<String, dynamic>> asyncValue;
  final String field;
  const _HistorySection({required this.title, required this.asyncValue, required this.field});

  @override
  Widget build(BuildContext context) => asyncValue.when(
        loading: () => const LinearProgressIndicator(),
        error: (_, __) => const SizedBox.shrink(),
        data: (json) {
          final rawData = json['data'];
          final List<dynamic> list = rawData is List
              ? rawData
              : (rawData is Map ? (rawData[field] as List? ?? []) : []);
          if (list.isEmpty) return const SizedBox.shrink();
          return Column(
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
              const SizedBox(height: 8),
              ...list.map((e) => _HistoryCard(data: e)),
            ],
          );
        },
      );
}

class _HistoryCard extends StatelessWidget {
  final dynamic data;
  const _HistoryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data is Map) {
      final map = data as Map;
      final jenjang = map['jenjang']?.toString() ?? map['gelar']?.toString() ?? '-';
      final pt = map['nama_pt']?.toString() ?? map['perguruan_tinggi']?.toString() ?? map['pt']?.toString() ?? '-';
      final prodi = map['nama_prodi']?.toString() ?? map['program_studi']?.toString() ?? map['prodi']?.toString() ?? '';
      final tahun = map['tahun_lulus']?.toString() ?? map['tahun']?.toString() ?? '';
      final singkatanGelar = map['singkatan_gelar']?.toString() ?? '';
      final gelarAkademik = map['gelar_akademik']?.toString() ?? '';

      final titleText = prodi.isNotEmpty ? '$jenjang $prodi' : jenjang;
      final displayTitle = singkatanGelar.isNotEmpty
          ? '$titleText, $singkatanGelar'
          : (gelarAkademik.isNotEmpty ? '$titleText ($gelarAkademik)' : titleText);

      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.surfaceElevatedColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.accentMutedColor,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Text(
                jenjang.length > 2 ? jenjang.substring(0, 2) : jenjang,
                style: TextStyle(
                  color: context.accentColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: context.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pt,
                    style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
                  ),
                ],
              ),
            ),
            if (tahun.isNotEmpty)
              Text(
                tahun,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: context.textMutedColor,
                ),
              ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _TeachingSection extends StatelessWidget {
  final AsyncValue<Map<String, dynamic>> asyncValue;
  const _TeachingSection({required this.asyncValue});

  @override
  Widget build(BuildContext context) => asyncValue.when(
        loading: () => const LinearProgressIndicator(),
        error: (_, __) => const SizedBox.shrink(),
        data: (json) {
          final rawData = json['data'];
          final List<dynamic> list = rawData is List ? rawData : [];
          if (list.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat mengajar',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              ...list.take(10).map((e) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.surfaceElevatedColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e['nama_matkul']?.toString() ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: context.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${e['nama_pt'] ?? ''} • Kelas ${e['nama_kelas'] ?? '-'} • ${e['nama_semester'] ?? '-'}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: context.textMutedColor,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          );
        },
      );
}

class _PortfolioSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final AsyncValue<Map<String, dynamic>> asyncValue;

  const _PortfolioSection({
    required this.title,
    required this.icon,
    required this.asyncValue,
  });

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const SizedBox.shrink(),
      error: (err, _) => const SizedBox.shrink(),
      data: (json) {
        final rawData = json['data'];
        final List<dynamic> list = rawData is List ? rawData : [];
        if (list.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: context.surfaceElevatedColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: context.borderColor),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
            ),
            child: ExpansionTile(
              leading: Icon(icon, color: context.accentColor, size: 20),
              title: Text(
                '$title (${list.length})',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: context.textPrimaryColor,
                ),
              ),
              childrenPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              expandedAlignment: Alignment.topLeft,
              children: [
                Divider(height: 1, thickness: 1, color: context.borderColor),
                const SizedBox(height: 6),
                ...list.map((item) {
                  if (item is! Map) return const SizedBox.shrink();
                  final judul = item['judul_kegiatan']?.toString() ?? '-';
                  final jenis = item['jenis_kegiatan']?.toString() ?? '';
                  final tahun = item['tahun_kegiatan']?.toString() ?? '';

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          judul,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: context.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (jenis.isNotEmpty)
                              Expanded(
                                child: Text(
                                  jenis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.accentColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if (tahun.isNotEmpty)
                              Text(
                                'Tahun: $tahun',
                                style: TextStyle(fontSize: 11, color: context.textMutedColor),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

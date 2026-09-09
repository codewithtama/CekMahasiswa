import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/theme/app_tokens.dart';
import '../providers/search_provider.dart';
import '../providers/search_history_provider.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/pt_result_card.dart';
import '../widgets/prodi_result_card.dart';
import '../widgets/dosen_result_card.dart';
import '../widgets/mhs_result_card.dart';
import '../../data/models/search_result_model.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String initialQuery;
  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resetFilters();
      if (widget.initialQuery.isNotEmpty) {
        ref.read(searchQueryProvider.notifier).state = widget.initialQuery;
        ref.read(searchHistoryProvider.notifier).addQuery(widget.initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (value == _controller.text) {
        ref.read(searchQueryProvider.notifier).state = value;
        _resetFilters();
        if (value.trim().isNotEmpty) {
          ref.read(searchHistoryProvider.notifier).addQuery(value);
        }
      }
    });
  }

  void _resetFilters() {
    ref.read(ptAccreditationFilterProvider.notifier).state = null;
    ref.read(ptProvinceFilterProvider.notifier).state = null;
    ref.read(ptTypeFilterProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final filter = ref.watch(activeFilterProvider);
    final searchAsync = ref.watch(searchResultProvider(query));

    return Scaffold(
      backgroundColor: context.surfaceColor,
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: context.surfaceElevatedColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.borderColor),
          ),
          child: TextField(
            controller: _controller,
            autofocus: widget.initialQuery.isEmpty,
            decoration: InputDecoration(
              filled: false,
              hintText: 'Cari PT, prodi, dosen, mahasiswa...',
              hintStyle: TextStyle(
                fontSize: 13,
                color: context.textMutedColor,
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 18,
                color: context.accentColor,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            style: TextStyle(
              fontSize: 13.5,
              color: context.textPrimaryColor,
            ),
            textInputAction: TextInputAction.search,
            onChanged: _onSearchChanged,
            onSubmitted: (v) {
              ref.read(searchQueryProvider.notifier).state = v;
              _resetFilters();
              if (v.trim().isNotEmpty) {
                ref.read(searchHistoryProvider.notifier).addQuery(v);
              }
            },
          ),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, size: 18, color: context.textMutedColor),
              onPressed: () {
                _controller.clear();
                ref.read(searchQueryProvider.notifier).state = '';
                _resetFilters();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          const FilterChipBar(),
          Divider(height: 1, thickness: 1, color: context.borderColor),
          Expanded(
            child: searchAsync.when(
              loading: () => _buildShimmer(context),
              error: (e, _) => _buildError(context, e.toString()),
              data: (result) => _buildResults(context, result, filter),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, SearchResultModel result, SearchFilter filter) {
    if (ref.watch(searchQueryProvider).isEmpty) {
      return _buildEmptySearch(context);
    }
    if (result.isEmpty) {
      return _buildNoResults(context);
    }

    // Apply PT Filters
    final selectedAcc = ref.watch(ptAccreditationFilterProvider);
    final selectedProv = ref.watch(ptProvinceFilterProvider);
    final selectedType = ref.watch(ptTypeFilterProvider);

    var filteredPt = result.pt;
    if (selectedAcc != null) {
      filteredPt = filteredPt.where((pt) => pt.akreditasi == selectedAcc).toList();
    }
    if (selectedProv != null) {
      filteredPt = filteredPt.where((pt) => pt.provinsi == selectedProv).toList();
    }
    if (selectedType != null) {
      filteredPt = filteredPt.where((pt) => pt.jenisLembaga == selectedType).toList();
    }

    final items = <Widget>[];

    void addSection<T>(String label, List<T> list, Widget Function(T) builder) {
      if (list.isEmpty) return;
      if (filter != SearchFilter.semua) return;
      items.add(_SectionHeader(label: label, count: list.length));
      items.addAll(list.map(builder));
    }

    if (filter == SearchFilter.semua || filter == SearchFilter.pt) {
      if (filter == SearchFilter.semua) addSection('Perguruan tinggi', filteredPt, (e) => PtResultCard(model: e));
      if (filter == SearchFilter.pt) items.addAll(filteredPt.map((e) => PtResultCard(model: e)));
    }
    if (filter == SearchFilter.semua || filter == SearchFilter.prodi) {
      if (filter == SearchFilter.semua) addSection('Program studi', result.prodi, (e) => ProdiResultCard(model: e));
      if (filter == SearchFilter.prodi) items.addAll(result.prodi.map((e) => ProdiResultCard(model: e)));
    }
    if (filter == SearchFilter.semua || filter == SearchFilter.dosen) {
      if (filter == SearchFilter.semua) addSection('Dosen', result.dosen, (e) => DosenResultCard(model: e));
      if (filter == SearchFilter.dosen) items.addAll(result.dosen.map((e) => DosenResultCard(model: e)));
    }
    if (filter == SearchFilter.semua || filter == SearchFilter.mahasiswa) {
      if (filter == SearchFilter.semua) addSection('Mahasiswa', result.mahasiswa, (e) => MhsResultCard(model: e));
      if (filter == SearchFilter.mahasiswa) items.addAll(result.mahasiswa.map((e) => MhsResultCard(model: e)));
    }

    final resultsList = items.isEmpty
        ? _buildNoResults(context)
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: items.length,
            itemBuilder: (_, i) => items[i],
          );

    final showFilter = result.pt.isNotEmpty && (filter == SearchFilter.semua || filter == SearchFilter.pt);

    if (showFilter) {
      return Column(
        children: [
          _buildPtFilterToolbar(context, result),
          Expanded(child: resultsList),
        ],
      );
    }

    return resultsList;
  }

  Widget _buildPtFilterToolbar(BuildContext context, SearchResultModel result) {
    final selectedAcc = ref.watch(ptAccreditationFilterProvider);
    final selectedProv = ref.watch(ptProvinceFilterProvider);
    final selectedType = ref.watch(ptTypeFilterProvider);

    final hasActiveFilter = selectedAcc != null || selectedProv != null || selectedType != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.surfaceElevatedColor,
        border: Border(
          bottom: BorderSide(color: context.borderColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            icon: Badge(
              isLabelVisible: hasActiveFilter,
              backgroundColor: context.accentColor,
              child: const Icon(Icons.tune, size: 14),
            ),
            label: const Text('Filter PT', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: BorderSide(color: context.borderColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _showFilterBottomSheet(context, result),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (selectedAcc != null) ...[
                    _buildActiveChip(
                      context,
                      'Akreditasi: $selectedAcc',
                      () => ref.read(ptAccreditationFilterProvider.notifier).state = null,
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (selectedProv != null) ...[
                    _buildActiveChip(
                      context,
                      'Provinsi: $selectedProv',
                      () => ref.read(ptProvinceFilterProvider.notifier).state = null,
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (selectedType != null) ...[
                    _buildActiveChip(
                      context,
                      'Jenis: $selectedType',
                      () => ref.read(ptTypeFilterProvider.notifier).state = null,
                    ),
                    const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
          ),
          if (hasActiveFilter)
            TextButton(
              onPressed: _resetFilters,
              child: Text(
                'Reset',
                style: TextStyle(fontSize: 12, color: context.accentColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveChip(BuildContext context, String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.accentMutedColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.accentColor, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: Icon(Icons.close, size: 12, color: context.accentColor),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, SearchResultModel result) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surfaceElevatedColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _PtFilterBottomSheet(result: result),
    );
  }

  Widget _buildEmptySearch(BuildContext context) {
    final history = ref.watch(searchHistoryProvider);
    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 48, color: context.textMutedColor),
            const SizedBox(height: 12),
            Text(
              'Ketik kata kunci untuk mencari data',
              style: TextStyle(color: context.textMutedColor, fontSize: 13.5),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pencarian terakhir',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: context.textPrimaryColor,
              ),
            ),
            TextButton(
              onPressed: () => ref.read(searchHistoryProvider.notifier).clearHistory(),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Hapus semua',
                style: TextStyle(fontSize: 12, color: context.textMutedColor),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: context.surfaceElevatedColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            children: history.map((query) {
              final isLast = query == history.last;
              return Column(
                children: [
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    leading: Icon(Icons.history, size: 18, color: context.textMutedColor),
                    title: Text(
                      query,
                      style: TextStyle(fontSize: 13.5, color: context.textPrimaryColor),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.clear, size: 14, color: context.textMutedColor),
                      onPressed: () {
                        ref.read(searchHistoryProvider.notifier).deleteQuery(query);
                      },
                    ),
                    onTap: () {
                      _controller.text = query;
                      ref.read(searchQueryProvider.notifier).state = query;
                      _resetFilters();
                    },
                  ),
                  if (!isLast)
                    Divider(height: 1, thickness: 1, color: context.borderColor),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNoResults(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: context.textMutedColor),
            const SizedBox(height: 12),
            Text(
              'Tidak ada hasil ditemukan',
              style: TextStyle(color: context.textMutedColor, fontSize: 13.5),
            ),
          ],
        ),
      );

  Widget _buildError(BuildContext context, String message) => Center(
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
                style: TextStyle(color: context.textMutedColor, fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(searchResultProvider),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );

  Widget _buildShimmer(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 6,
      itemBuilder: (_, __) => _ShimmerCard(context: context),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final int count;
  const _SectionHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: context.textPrimaryColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: context.accentMutedColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: context.accentColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      );
}

class _ShimmerCard extends StatelessWidget {
  final BuildContext context;
  const _ShimmerCard({required this.context});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final baseColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final highlightColor = isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surfaceElevatedColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.borderColor),
      ),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PtFilterBottomSheet extends ConsumerWidget {
  final SearchResultModel result;
  const _PtFilterBottomSheet({required this.result});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accreditations = result.pt
        .map((e) => e.akreditasi)
        .where((e) => e.trim().isNotEmpty && e != '-')
        .toSet()
        .toList()..sort();
    
    final provinces = result.pt
        .map((e) => e.provinsi)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList()..sort();
        
    final types = result.pt
        .map((e) => e.jenisLembaga)
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .toList()..sort();

    final selectedAcc = ref.watch(ptAccreditationFilterProvider);
    final selectedProv = ref.watch(ptProvinceFilterProvider);
    final selectedType = ref.watch(ptTypeFilterProvider);

    final safeSelectedAcc = accreditations.contains(selectedAcc) ? selectedAcc : null;
    final safeSelectedProv = provinces.contains(selectedProv) ? selectedProv : null;
    final safeSelectedType = types.contains(selectedType) ? selectedType : null;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter perguruan tinggi',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: context.textPrimaryColor,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(ptAccreditationFilterProvider.notifier).state = null;
                    ref.read(ptProvinceFilterProvider.notifier).state = null;
                    ref.read(ptTypeFilterProvider.notifier).state = null;
                  },
                  child: Text(
                    'Reset',
                    style: TextStyle(fontSize: 12, color: context.accentColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Dropdown Akreditasi
            DropdownButtonFormField<String?>(
              key: ValueKey('acc_${safeSelectedAcc ?? 'null'}'),
              initialValue: safeSelectedAcc,
              decoration: const InputDecoration(
                labelText: 'Akreditasi',
                prefixIcon: Icon(Icons.star_outline, size: 18),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua Akreditasi')),
                ...accreditations.map((acc) => DropdownMenuItem(value: acc, child: Text(acc))),
              ],
              onChanged: (val) {
                ref.read(ptAccreditationFilterProvider.notifier).state = val;
              },
            ),
            const SizedBox(height: 14),

            // Dropdown Provinsi
            DropdownButtonFormField<String?>(
              key: ValueKey('prov_${safeSelectedProv ?? 'null'}'),
              initialValue: safeSelectedProv,
              decoration: const InputDecoration(
                labelText: 'Provinsi',
                prefixIcon: Icon(Icons.map_outlined, size: 18),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua Provinsi')),
                ...provinces.map((prov) => DropdownMenuItem(value: prov, child: Text(prov))),
              ],
              onChanged: (val) {
                ref.read(ptProvinceFilterProvider.notifier).state = val;
              },
            ),
            const SizedBox(height: 14),

            // Dropdown Jenis Lembaga
            DropdownButtonFormField<String?>(
              key: ValueKey('type_${safeSelectedType ?? 'null'}'),
              initialValue: safeSelectedType,
              decoration: const InputDecoration(
                labelText: 'Jenis Lembaga',
                prefixIcon: Icon(Icons.account_balance_outlined, size: 18),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua Jenis')),
                ...types.map((type) => DropdownMenuItem(value: type, child: Text(type))),
              ],
              onChanged: (val) {
                ref.read(ptTypeFilterProvider.notifier).state = val;
              },
            ),
            const SizedBox(height: 20),

            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: context.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Terapkan', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

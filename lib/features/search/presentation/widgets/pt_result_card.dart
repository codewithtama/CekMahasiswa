import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../data/models/pt_result_model.dart';

class PtResultCard extends StatelessWidget {
  final PtResultModel model;
  const PtResultCard({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.surfaceElevatedColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/pt/${model.id}');
          },
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.accentMutedColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    model.singkatan.isNotEmpty
                        ? model.singkatan.takeChars(3)
                        : 'PT',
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
                        model.nama,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          height: 1.3,
                          color: context.textPrimaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${model.jenisLembaga} • ${model.kotaKab}, ${model.provinsi}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: context.textMutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (model.akreditasi.isNotEmpty && model.akreditasi != '-') ...[
                  const SizedBox(width: 8),
                  _AccreditationBadge(akreditasi: model.akreditasi),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on String {
  String takeChars(int n) => length > n ? substring(0, n) : this;
}

class _AccreditationBadge extends StatelessWidget {
  final String akreditasi;
  const _AccreditationBadge({required this.akreditasi});

  @override
  Widget build(BuildContext context) {
    final isTop = akreditasi == 'Unggul' || akreditasi == 'A';
    final isGood = akreditasi == 'Baik Sekali' || akreditasi == 'B';

    final Color fgColor = isTop
        ? AppTokens.statusSuccess
        : (isGood ? context.accentColor : context.textMutedColor);

    final Color bgColor = isTop
        ? (context.isDark ? AppTokens.statusSuccessBgDark : AppTokens.statusSuccessBgLight)
        : (isGood ? context.accentMutedColor : context.borderColor.withValues(alpha: 0.5));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        akreditasi,
        style: TextStyle(
          color: fgColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

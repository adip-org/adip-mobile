import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_radius.dart';
import '../../app/theme/fw_spacing.dart';
import 'fw_status_pill.dart';

/// Reusable case summary card used on F01 Farmer Home and F03 My Cases.
class FwCaseCard extends StatelessWidget {
  const FwCaseCard({
    super.key,
    required this.cropName,
    required this.subtitle,
    required this.submittedLabel,
    required this.submittedValue,
    required this.statusLabel,
    required this.statusValue,
    this.statusTone = FwStatusTone.neutral,
    this.thumbnail,
    this.onTap,
  });

  final String cropName;
  final String subtitle;
  final String submittedLabel;
  final String submittedValue;
  final String statusLabel;
  final String statusValue;
  final FwStatusTone statusTone;
  final Widget? thumbnail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = switch (statusTone) {
      FwStatusTone.danger => FwColors.danger,
      FwStatusTone.attention || FwStatusTone.done => FwColors.field,
      FwStatusTone.pending || FwStatusTone.neutral => FwColors.forest,
    };

    return Card(
      color: FwColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: FwRadius.cardAll,
        side: const BorderSide(color: FwColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 104,
                  child:
                      thumbnail ??
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          color: FwColors.fieldTint,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.eco_outlined,
                            color: FwColors.field,
                            size: 32,
                          ),
                        ),
                      ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(FwSpacing.s3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          cropName,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: FwColors.inkSoft,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: FwSpacing.s3),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    submittedLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: FwColors.inkSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    submittedValue,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: FwColors.forest,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const VerticalDivider(
                              width: FwSpacing.s4,
                              thickness: 1,
                              color: FwColors.line,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    statusLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: FwColors.inkSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    statusValue,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

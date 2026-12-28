import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/report_models.dart';

/// E04-filter modal bottom sheet for choosing date range and status filter.
class ReportFilterSheet extends StatefulWidget {
  const ReportFilterSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
    required this.onReset,
  });

  final ReportFilter initialFilter;
  final ValueChanged<ReportFilter> onApply;
  final VoidCallback onReset;

  @override
  State<ReportFilterSheet> createState() => _ReportFilterSheetState();
}

class _ReportFilterSheetState extends State<ReportFilterSheet> {
  static final _dateFormat = DateFormat('yyyy-MM-dd');

  late DateTime _fromDay;
  late DateTime _toDay;
  late ReportStatusFilter _status;

  @override
  void initState() {
    super.initState();
    _fromDay = widget.initialFilter.fromDay;
    _toDay = widget.initialFilter.toDay;
    _status = widget.initialFilter.status;
  }

  ReportFilter get _draft =>
      ReportFilter(fromDay: _fromDay, toDay: _toDay, status: _status);

  Future<void> _pickDate({required bool isFrom}) async {
    final current = isFrom ? _fromDay : _toDay;
    final minDate = DateTime(2024, 1, 1);
    final maxDate = DateTime(2035, 12, 31);
    var initial = DateTime(current.year, current.month, current.day);
    if (initial.isBefore(minDate)) initial = minDate;
    if (initial.isAfter(maxDate)) initial = maxDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked == null || !mounted) return;
    final normalized = DateTime.utc(picked.year, picked.month, picked.day);
    setState(() {
      if (isFrom) {
        _fromDay = normalized;
      } else {
        _toDay = normalized;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isValid = _draft.isValid;

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: FwColors.surface,
          borderRadius: FwRadius.sheetTop,
        ),
        padding: EdgeInsets.fromLTRB(
          FwSpacing.s5,
          FwSpacing.s3,
          FwSpacing.s5,
          FwSpacing.s5 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FwColors.line,
                    borderRadius: BorderRadius.circular(FwRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: FwSpacing.s4),
              Text(
                l10n.e04FilterTitle,
                style: textTheme.titleLarge?.copyWith(color: FwColors.forest),
              ),
              const SizedBox(height: FwSpacing.s4),
              Row(
                children: [
                  Expanded(
                    child: _DateFieldTile(
                      label: l10n.e04FromDateLabel,
                      value: _dateFormat.format(_fromDay),
                      onTap: () => _pickDate(isFrom: true),
                    ),
                  ),
                  const SizedBox(width: FwSpacing.s3),
                  Expanded(
                    child: _DateFieldTile(
                      label: l10n.e04ToDateLabel,
                      value: _dateFormat.format(_toDay),
                      onTap: () => _pickDate(isFrom: false),
                    ),
                  ),
                ],
              ),
              if (!isValid) ...[
                const SizedBox(height: FwSpacing.s3),
                FwMessageBanner(
                  message: l10n.e04InvalidDateRange,
                  tone: FwBannerTone.danger,
                ),
              ],
              const SizedBox(height: FwSpacing.s4),
              Text(
                l10n.e04StatusFilterLabel,
                style: textTheme.titleSmall?.copyWith(color: FwColors.forest),
              ),
              const SizedBox(height: FwSpacing.s2),
              Wrap(
                spacing: FwSpacing.s2,
                runSpacing: FwSpacing.s2,
                children: [
                  _StatusOptionChip(
                    label: l10n.e04StatusAll,
                    selected: _status == ReportStatusFilter.all,
                    onTap: () =>
                        setState(() => _status = ReportStatusFilter.all),
                  ),
                  _StatusOptionChip(
                    label: l10n.e04StatusReferred,
                    selected: _status == ReportStatusFilter.referred,
                    onTap: () =>
                        setState(() => _status = ReportStatusFilter.referred),
                  ),
                  _StatusOptionChip(
                    label: l10n.e04StatusAnswered,
                    selected: _status == ReportStatusFilter.answered,
                    onTap: () =>
                        setState(() => _status = ReportStatusFilter.answered),
                  ),
                ],
              ),
              const SizedBox(height: FwSpacing.s5),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onReset();
                        Navigator.of(context).pop();
                      },
                      child: Text(l10n.e04ResetFilters),
                    ),
                  ),
                  const SizedBox(width: FwSpacing.s3),
                  Expanded(
                    child: FilledButton(
                      onPressed: isValid
                          ? () {
                              widget.onApply(_draft);
                              Navigator.of(context).pop();
                            }
                          : null,
                      child: Text(l10n.e04ApplyFilters),
                    ),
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

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(color: FwColors.inkMuted),
        ),
        const SizedBox(height: FwSpacing.s1),
        InkWell(
          onTap: onTap,
          borderRadius: FwRadius.controlAll,
          child: Ink(
            decoration: BoxDecoration(
              color: FwColors.mist,
              borderRadius: FwRadius.controlAll,
              border: Border.all(color: FwColors.line),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: FwSpacing.s3,
              vertical: FwSpacing.s3,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: FwColors.forest,
                ),
                const SizedBox(width: FwSpacing.s2),
                Expanded(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: FwColors.forest,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusOptionChip extends StatelessWidget {
  const _StatusOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: FwColors.fieldTint,
      backgroundColor: FwColors.surface,
      side: BorderSide(color: selected ? FwColors.field : FwColors.line),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: FwColors.forest,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

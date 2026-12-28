import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_phone_field.dart';
import '../../../../core/widgets/fw_select_field.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../data/models/account_profile.dart';
import '../providers/account_providers.dart';
import 'account_sheet.dart';
import 'woreda_path_sheet.dart';

/// F07 (farmer) / E06 (extension worker) "Edit profile" sheet.
/// Closes with `true` after a successful save.
class EditProfileSheet extends ConsumerStatefulWidget {
  const EditProfileSheet({super.key, required this.profile});

  static const nameKey = Key('f07-name');
  static const phoneKey = Key('f07-phone');
  static const regionKey = Key('f07-region');
  static const zoneKey = Key('f07-zone');
  static const woredaKey = Key('f07-woreda');
  static const saveKey = Key('f07-save');

  final AccountProfile profile;

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _phone = TextEditingController(
    text: EthiopianMobileFormatter()
        .formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: widget.profile.nationalNumber),
        )
        .text,
  );
  late WoredaRef? _woreda = widget.profile.woredas.firstOrNull;

  bool _saving = false;
  String? _banner;
  Map<String, String> _fieldErrors = const {};

  bool get _isFarmer => widget.profile.role == UserRole.farmer;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  ProfileUpdate _changes() {
    final name = _name.text.trim();
    final phone = EthiopianMobile.e164(_phone.text);
    final woredaId = _woreda?.id;
    final current = widget.profile;
    return ProfileUpdate(
      fullName: name != current.fullName ? name : null,
      phone: phone != null && phone != current.phone ? phone : null,
      woredaId:
          _isFarmer &&
              woredaId != null &&
              woredaId != current.woredas.firstOrNull?.id
          ? woredaId
          : null,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _fieldErrors = const {};
      _banner = null;
    });
    if (!(_form.currentState?.validate() ?? false)) return;
    final changes = _changes();
    if (changes.isEmpty) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _saving = true);
    final failure = await ref
        .read(accountProfileProvider.notifier)
        .save(changes);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _applyFailure(failure);
    });
    _form.currentState?.validate();
  }

  void _applyFailure(AppFailure f) {
    final l10n = AppLocalizations.of(context);
    if (f.code == 'PHONE_TAKEN') {
      _fieldErrors = {'phone': l10n.f07PhoneTaken};
      return;
    }
    if (f.kind == FailureKind.validation && f.fieldErrors.isNotEmpty) {
      _fieldErrors = {
        for (final e in f.fieldErrors.entries)
          if (e.value.isNotEmpty)
            e.key: switch (e.key) {
              'fullName' => l10n.f07NameRequired,
              'phone' => l10n.a03PhoneInvalid,
              _ => e.value.first,
            },
      };
      if (!_fieldErrors.keys.any(
        (k) => const {'fullName', 'phone', 'woredaId'}.contains(k),
      )) {
        _banner = l10n.f07SaveError;
      }
      return;
    }
    _banner = f.kind == FailureKind.rateLimited
        ? l10n.a01ErrorRateLimited
        : l10n.f07SaveError;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final woredaName = widget.profile.woredas.isEmpty
        ? l10n.f06NoWoreda
        : widget.profile.woredas.map((w) => w.name).join(', ');
    final regionNames = widget.profile.regionNames;
    final zoneNames = widget.profile.zoneNames;

    // Region, zone and woreda all open the same region › zone › woreda
    // stepper: a woreda only makes sense with its parents.
    Widget areaField(Key key, String label, String Function(WoredaRef) name) =>
        FwSelectField<WoredaRef>(
          tapKey: key,
          label: label,
          hint: l10n.f07ChooseWoreda,
          itemLabel: name,
          initialValue: _woreda,
          enabled: !_saving,
          externalErrorText: key == EditProfileSheet.woredaKey
              ? _fieldErrors['woredaId']
              : null,
          validator: (v) => v == null && key == EditProfileSheet.woredaKey
              ? l10n.a03WoredaRequired
              : null,
          onChanged: (w) => setState(() => _woreda = w),
          sheetBuilder: (_) => WoredaPathSheet(selectedWoredaId: _woreda?.id),
        );

    return Form(
      key: _form,
      child: AccountSheetFrame(
        title: l10n.f07Title,
        children: [
          if (_banner != null) FwMessageBanner(message: _banner!),
          FwTextField(
            fieldKey: EditProfileSheet.nameKey,
            label: l10n.f06FullName,
            controller: _name,
            enabled: !_saving,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            validator: (v) => (v ?? '').trim().isEmpty
                ? l10n.f07NameRequired
                : _fieldErrors['fullName'],
          ),
          FwPhoneField(
            fieldKey: EditProfileSheet.phoneKey,
            label: l10n.f06Phone,
            hint: l10n.f07PhoneHint,
            controller: _phone,
            enabled: !_saving,
            textInputAction: TextInputAction.done,
            validator: (v) => !EthiopianMobile.isComplete(v ?? '')
                ? l10n.a03PhoneInvalid
                : _fieldErrors['phone'],
          ),
          if (_isFarmer)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                areaField(
                  EditProfileSheet.regionKey,
                  l10n.a03RegionLabel,
                  (w) => w.region ?? '–',
                ),
                const SizedBox(height: FwSpacing.s3 + 2),
                areaField(
                  EditProfileSheet.zoneKey,
                  l10n.a03ZoneLabel,
                  (w) => w.zone ?? '–',
                ),
                const SizedBox(height: FwSpacing.s3 + 2),
                areaField(
                  EditProfileSheet.woredaKey,
                  l10n.f06Woreda,
                  (w) => w.name,
                ),
                const SizedBox(height: FwSpacing.s1),
                Text(
                  l10n.f07WoredaHelper,
                  style: text.bodySmall?.copyWith(color: FwColors.inkSoft),
                ),
              ],
            )
          else ...[
            ReadOnlyAccountField(
              label: l10n.e06StaffIdLabel,
              value: widget.profile.staffId ?? l10n.e05StaffIdMissing,
            ),
            if (regionNames.isNotEmpty)
              ReadOnlyAccountField(
                label: l10n.a03RegionLabel,
                value: regionNames,
              ),
            if (zoneNames.isNotEmpty)
              ReadOnlyAccountField(label: l10n.a03ZoneLabel, value: zoneNames),
            ReadOnlyAccountField(
              label: l10n.e06WoredaLabel,
              value: woredaName,
              helper: l10n.e06OfficeHelper,
            ),
          ],
          FilledButton(
            key: EditProfileSheet.saveKey,
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: FwSpacing.s5,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FwColors.surface,
                    ),
                  )
                : Text(l10n.f07Save),
          ),
        ],
      ),
    );
  }
}

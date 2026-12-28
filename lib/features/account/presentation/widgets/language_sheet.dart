import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../l10n/app_localizations.dart';
import 'account_sheet.dart';

/// Display name of a supported language code, in that language.
String languageName(AppLocalizations l10n, String code) => switch (code) {
  'am' => l10n.languageAmharic,
  'om' => l10n.languageAfaanOromo,
  _ => l10n.languageEnglish,
};

/// F09 / E08 "Language" sheet. The choice is stored on this device only
/// (it is not part of the account). Applied on "Save".
class LanguageSheet extends ConsumerStatefulWidget {
  const LanguageSheet({super.key});

  static const saveKey = Key('f09-save');
  static Key optionKey(String code) => Key('f09-lang-$code');

  @override
  ConsumerState<LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends ConsumerState<LanguageSheet> {
  late String _code = ref.read(localeProvider).languageCode;

  Future<void> _save() async {
    await ref.read(localeProvider.notifier).setLocale(Locale(_code));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSheetFrame(
      title: l10n.f09Title,
      children: [
        RadioGroup<String>(
          groupValue: _code,
          onChanged: (v) => setState(() => _code = v ?? _code),
          child: Column(
            children: [
              for (final code in const ['en', 'am', 'om']) ...[
                if (code != 'en') const SizedBox(height: FwSpacing.s3),
                _LanguageOption(
                  key: LanguageSheet.optionKey(code),
                  code: code,
                  label: languageName(l10n, code),
                  selected: code == _code,
                  onTap: () => setState(() => _code = code),
                ),
              ],
            ],
          ),
        ),
        FilledButton(
          key: LanguageSheet.saveKey,
          onPressed: _save,
          child: Text(l10n.f09Save),
        ),
      ],
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    super.key,
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FwColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: FwRadius.controlAll,
        side: BorderSide(color: selected ? FwColors.field : FwColors.line),
      ),
      child: InkWell(
        borderRadius: FwRadius.controlAll,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s2),
            child: Row(
              children: [
                Radio<String>(value: code, activeColor: FwColors.field),
                const SizedBox(width: FwSpacing.s1),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: FwColors.forest),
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

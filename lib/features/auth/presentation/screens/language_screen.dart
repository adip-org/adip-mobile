import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/widgets/fw_logo_mark.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// First-launch language picker shown after A00 splash and before O1–O3
/// onboarding. Selecting a language previews it live before continuing.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  static const continueKey = Key('l00-continue');
  static Key optionKey(String code) => Key('l00-lang-$code');

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  String _selectedCode = 'en';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedCode = ref.read(localeProvider).languageCode;
  }

  Future<void> _select(String code) async {
    if (_saving) return;
    setState(() => _selectedCode = code);
    await ref.read(localeProvider.notifier).setLocale(Locale(code));
  }

  Future<void> _continue() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(sessionProvider.notifier)
        .finishLanguageSelection(Locale(_selectedCode));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final options = [
      (code: 'en', title: l10n.languageEnglish, subtitle: l10n.langEnglishSub),
      (code: 'am', title: l10n.languageAmharic, subtitle: l10n.langAmharicSub),
      (code: 'om', title: l10n.languageAfaanOromo, subtitle: l10n.langOromoSub),
    ];

    return Scaffold(
      backgroundColor: FwColors.mist,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(FwSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: FwSpacing.s6),
              const Center(child: FwLogoMark(size: 56)),
              const SizedBox(height: FwSpacing.s4),
              Text(
                l10n.appName,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(color: FwColors.forest),
              ),
              const SizedBox(height: FwSpacing.s6),
              Text(l10n.langScreenTitle, style: text.headlineSmall),
              const SizedBox(height: FwSpacing.s2),
              Text(l10n.langScreenSubtitle, style: text.bodyMedium),
              const SizedBox(height: FwSpacing.s5),
              Expanded(
                child: ListView.separated(
                  itemCount: options.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: FwSpacing.s3),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final selected = option.code == _selectedCode;
                    return _LanguageOptionTile(
                      tileKey: LanguageScreen.optionKey(option.code),
                      title: option.title,
                      subtitle: option.subtitle,
                      selected: selected,
                      onTap: () => _select(option.code),
                    );
                  },
                ),
              ),
              const SizedBox(height: FwSpacing.s4),
              FilledButton(
                key: LanguageScreen.continueKey,
                onPressed: _saving ? null : _continue,
                child: Text(l10n.langContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.tileKey,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Key tileKey;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: selected ? FwColors.fieldTint : FwColors.surface,
        borderRadius: FwRadius.cardAll,
        child: InkWell(
          key: tileKey,
          onTap: onTap,
          borderRadius: FwRadius.cardAll,
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(
              horizontal: FwSpacing.s4,
              vertical: FwSpacing.s3,
            ),
            decoration: BoxDecoration(
              borderRadius: FwRadius.cardAll,
              border: Border.all(
                color: selected ? FwColors.field : FwColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.language,
                  color: selected ? FwColors.field : FwColors.inkMuted,
                ),
                const SizedBox(width: FwSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      Text(subtitle, style: text.bodySmall),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? FwColors.field : FwColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

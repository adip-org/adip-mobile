import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../l10n/locale_provider.dart';

/// Compact runtime language selector (`en`, `am`, `om`).
/// Uses native language names so users can always find their own language.
class FwLanguageButton extends ConsumerWidget {
  const FwLanguageButton({super.key, this.onDark = false});

  final bool onDark;

  static const buttonKey = Key('fw-language-button');

  static String _labelFor(String code, AppLocalizations l10n) => switch (code) {
    'am' => l10n.languageAmharic,
    'om' => l10n.languageAfaanOromo,
    _ => l10n.languageEnglish,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider);
    final fg = onDark ? FwColors.mist : FwColors.forest;

    return PopupMenuButton<String>(
      key: buttonKey,
      tooltip: l10n.languageLabel,
      initialValue: current.languageCode,
      onSelected: (code) =>
          ref.read(localeProvider.notifier).setLocale(Locale(code)),
      itemBuilder: (context) => [
        for (final code in const ['en', 'am', 'om'])
          PopupMenuItem<String>(
            key: Key('fw-lang-$code'),
            value: code,
            child: Row(
              children: [
                Icon(
                  code == current.languageCode
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  size: 18,
                  color: code == current.languageCode
                      ? FwColors.field
                      : FwColors.inkMuted,
                ),
                const SizedBox(width: FwSpacing.s2),
                Text(_labelFor(code, l10n)),
              ],
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: FwSpacing.s2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language, size: 18, color: fg),
              const SizedBox(width: FwSpacing.s1),
              Text(
                _labelFor(current.languageCode, l10n),
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/referral.dart';
import '../providers/referral_queue_provider.dart';

/// E03 reply. Actions are advice or a clearer photo. One idempotency key
/// per submit, and the button stays disabled after it is sent.
class ReferralReplyScreen extends ConsumerStatefulWidget {
  const ReferralReplyScreen({super.key, required this.referralId});

  final String referralId;

  static const messageKey = Key('e03-message');
  static const submitKey = Key('e03-submit');

  @override
  ConsumerState<ReferralReplyScreen> createState() =>
      _ReferralReplyScreenState();
}

class _ReferralReplyScreenState extends ConsumerState<ReferralReplyScreen> {
  final _message = TextEditingController();
  ReviewReplyAction _action = ReviewReplyAction.advise;
  String? _idempotencyKey;
  bool _submitting = false;
  WorkerReply? _sent;
  String? _messageError;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _sent != null) return;
    final text = _message.text.trim();
    if (text.isEmpty) {
      setState(() => _messageError = 'required');
      return;
    }
    setState(() {
      _messageError = null;
      _submitting = true;
      _idempotencyKey ??= const Uuid().v4();
    });
    try {
      final reply = await ref
          .read(referralRepositoryProvider)
          .sendReply(
            widget.referralId,
            action: _action,
            message: text,
            idempotencyKey: _idempotencyKey!,
          );
      if (!mounted) return;
      setState(() {
        _sent = reply;
        _submitting = false;
      });
    } on AppFailure {
      if (!mounted) return;
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(referralDetailProvider(widget.referralId));
    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(title: Text(l10n.e03Title)),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: const EdgeInsets.all(FwSpacing.page),
          children: [
            FwStateCard(
              title: l10n.e03UnavailableTitle,
              body: l10n.a01ErrorUnavailable,
              actionLabel: l10n.a00TryAgain,
              onAction: () =>
                  ref.invalidate(referralDetailProvider(widget.referralId)),
              icon: Icons.cloud_off_outlined,
              isDanger: true,
            ),
          ],
        ),
        data: (item) => ListView(
          padding: const EdgeInsets.all(FwSpacing.page),
          children: [
            const _PhotoPlaceholder(),
            const SizedBox(height: FwSpacing.s4),
            Text(item.cropName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: FwSpacing.s2),
            Text(
              l10n.e03Symptoms,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: FwSpacing.s1),
            Text(item.symptoms),
            const SizedBox(height: FwSpacing.s4),
            if (_sent == null) ...[
              RadioGroup<ReviewReplyAction>(
                groupValue: _action,
                onChanged: _submitting
                    ? (_) {}
                    : (value) {
                        if (value != null) setState(() => _action = value);
                      },
                child: Column(
                  children: [
                    RadioListTile<ReviewReplyAction>(
                      value: ReviewReplyAction.advise,
                      title: Text(l10n.e03Advice),
                    ),
                    RadioListTile<ReviewReplyAction>(
                      value: ReviewReplyAction.requestClearerPhoto,
                      title: Text(l10n.e03ClearerPhoto),
                    ),
                  ],
                ),
              ),
              FwTextField(
                fieldKey: ReferralReplyScreen.messageKey,
                label: l10n.e03MessageLabel,
                controller: _message,
                enabled: !_submitting,
                helper: _messageError == null ? null : l10n.e03MessageRequired,
              ),
              const SizedBox(height: FwSpacing.s4),
              FilledButton(
                key: ReferralReplyScreen.submitKey,
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? l10n.e03Sending : l10n.e03Send),
              ),
            ] else ...[
              Text(l10n.e03Sent, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: FwSpacing.s2),
              Text(_sent!.message),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: FwSpacing.s16,
      child: DecoratedBox(
        decoration: BoxDecoration(color: FwColors.fieldTint),
        child: Center(child: Icon(Icons.eco_outlined, color: FwColors.field)),
      ),
    );
  }
}

final referralDetailProvider = FutureProvider.family<ReferralSummary, String>((
  ref,
  referralId,
) {
  return ref.watch(referralRepositoryProvider).getReferral(referralId);
});

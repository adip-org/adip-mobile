import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../../crop_reporting/data/models/crop_models.dart';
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
  AppFailure? _submitFailure;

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
      _submitFailure = null;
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
      ref.invalidate(referralQueueProvider);
      ref.invalidate(referralDetailProvider(widget.referralId));
      setState(() {
        _sent = reply;
        _submitting = false;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      if (failure.kind == FailureKind.conflict ||
          failure.kind == FailureKind.unavailable) {
        ref.invalidate(referralQueueProvider);
        ref.invalidate(referralDetailProvider(widget.referralId));
      }
      setState(() {
        _submitFailure = failure;
        _submitting = false;
      });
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
            SizedBox(
              height: 180,
              width: double.infinity,
              child: CasePhotoImage.byId(
                caseId: item.caseId,
                photoId: item.photoId,
                fit: BoxFit.cover,
              ),
            ),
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
            Text(
              l10n.e03Preliminary,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (item.assessment case final assessment?) ...[
              Text(switch (assessment.outcome) {
                AssessmentOutcome.successful => l10n.f04StatusEarlyAnswer,
                AssessmentOutcome.uncertain => l10n.f04AiUncertain,
                AssessmentOutcome.unsupported => l10n.f04AiUnsupported,
                AssessmentOutcome.failed => l10n.f04AiFailedTitle,
                AssessmentOutcome.pending => l10n.f04StatusCheckingPhoto,
                AssessmentOutcome.unknown => l10n.e03NoAssessment,
              }),
              if (assessment.label case final label?) Text(label),
              if (assessment.confidence case final value?)
                Text(l10n.f04ConfidenceLabel((value * 100).round())),
            ] else
              Text(l10n.e03NoAssessment),
            if (item.reason case final reason?) ...[
              Text(
                l10n.e03ReferralReason,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(switch (reason) {
                'farmer_requested' => l10n.e03FarmerRequested,
                'ai_uncertain' => l10n.f04AiUncertain,
                'ai_unsupported' => l10n.f04AiUnsupported,
                'ai_failed' => l10n.f04AiFailedTitle,
                _ => l10n.e03ReasonUnknown,
              }),
            ],
            const SizedBox(height: FwSpacing.s4),
            if (_sent == null &&
                !item.isAnswered &&
                item.workerReply == null) ...[
              if (_submitFailure case final failure?) ...[
                FwMessageBanner(
                  message: failure.kind == FailureKind.conflict
                      ? l10n.e03SendConflict
                      : l10n.e03SendError,
                ),
                const SizedBox(height: FwSpacing.s3),
              ],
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
              if ((_sent?.message ?? item.workerReply?.message)
                  case final message?)
                Text(message),
            ],
          ],
        ),
      ),
    );
  }
}

final referralDetailProvider = FutureProvider.family<ReferralSummary, String>((
  ref,
  referralId,
) {
  if (ref.watch(activeUserProvider)?.role != UserRole.extensionWorker) {
    throw const AppFailure(FailureKind.unauthorized);
  }
  return ref.watch(referralRepositoryProvider).getReferral(referralId);
});

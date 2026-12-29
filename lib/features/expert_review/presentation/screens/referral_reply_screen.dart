import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/fw_colors.dart';
import '../../../../app/theme/fw_radius.dart';
import '../../../../app/theme/fw_spacing.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/fw_message_banner.dart';
import '../../../../core/widgets/fw_state_card.dart';
import '../../../../core/widgets/fw_status_pill.dart';
import '../../../../core/widgets/fw_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/models/auth_models.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../crop_reporting/data/models/crop_models.dart';
import '../../../crop_reporting/presentation/widgets/case_photo_image.dart';
import '../../data/models/referral.dart';
import '../providers/referral_queue_provider.dart';
import '../widgets/referral_card.dart';

/// E03 reply screen matching E03.dc.html, E03-filled.dc.html, and E03-sent.dc.html,
/// plus the E03-correct correction fields folded into the reply (CR-009).
class ReferralReplyScreen extends ConsumerStatefulWidget {
  const ReferralReplyScreen({super.key, required this.referralId});

  final String referralId;

  static const responseTypeKey = Key('e03-response-type');
  static const messageKey = Key('e03-message');
  static const submitKey = Key('e03-submit');
  static const correctedLabelKey = Key('e03-corrected-label');
  static const correctionNoteKey = Key('e03-correction-note');

  @override
  ConsumerState<ReferralReplyScreen> createState() =>
      _ReferralReplyScreenState();
}

class _ReferralReplyScreenState extends ConsumerState<ReferralReplyScreen> {
  final _message = TextEditingController();
  final _correctedLabel = TextEditingController();
  final _correctionNote = TextEditingController();
  ReviewReplyAction _action = ReviewReplyAction.advise;
  CorrectionVerdict? _verdict;
  String? _correctedLabelError;
  String? _idempotencyKey;
  bool _submitting = false;
  WorkerReply? _sent;
  String? _messageError;
  AppFailure? _submitFailure;

  static final _timeFormat = DateFormat('HH:mm');
  static final _sentDateFormat = DateFormat('d MMM, HH:mm');

  @override
  void dispose() {
    _message.dispose();
    _correctedLabel.dispose();
    _correctionNote.dispose();
    super.dispose();
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.expertReferrals);
    }
  }

  Future<void> _pickResponseType(AppLocalizations l10n) async {
    final chosen = await showModalBottomSheet<ReviewReplyAction>(
      context: context,
      backgroundColor: FwColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: FwRadius.sheetTop),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(FwSpacing.page),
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
                l10n.e03ResponseType,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: FwSpacing.s3),
              for (final option in ReviewReplyAction.values)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: FwRadius.controlAll,
                  ),
                  leading: Icon(
                    option == _action
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: option == _action
                        ? FwColors.field
                        : FwColors.inkSoft,
                  ),
                  title: Text(_actionLabel(option, l10n)),
                  onTap: () => Navigator.pop(context, option),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _action = chosen);
    }
  }

  String _verdictLabel(CorrectionVerdict verdict, AppLocalizations l10n) {
    return switch (verdict) {
      CorrectionVerdict.correct => l10n.e03VerdictCorrect,
      CorrectionVerdict.partlyCorrect => l10n.e03VerdictPartly,
      CorrectionVerdict.incorrect => l10n.e03VerdictIncorrect,
    };
  }

  String _actionLabel(ReviewReplyAction action, AppLocalizations l10n) {
    return switch (action) {
      ReviewReplyAction.advise => l10n.e03Advice,
      ReviewReplyAction.requestClearerPhoto => l10n.e03ClearerPhoto,
    };
  }

  Future<void> _submit() async {
    if (_submitting || _sent != null) return;
    final text = _message.text.trim();
    if (text.isEmpty) {
      setState(() => _messageError = 'required');
      return;
    }
    final needsLabel =
        _verdict == CorrectionVerdict.partlyCorrect ||
        _verdict == CorrectionVerdict.incorrect;
    if (needsLabel && _correctedLabel.text.trim().isEmpty) {
      setState(() => _correctedLabelError = 'required');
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
            correctionVerdict: _verdict,
            correctedLabel: needsLabel ? _correctedLabel.text.trim() : null,
            correctionNote: _verdict != null &&
                    _correctionNote.text.trim().isNotEmpty
                ? _correctionNote.text.trim()
                : null,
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
    final woredaName = expertWoredaLabel(ref, l10n);

    return detail.when(
      loading: () => Scaffold(
        backgroundColor: FwColors.mist,
        appBar: AppBar(
          backgroundColor: FwColors.mist,
          leading: BackButton(onPressed: () => _goBack(context)),
          title: Text(l10n.e03Title),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        backgroundColor: FwColors.mist,
        appBar: AppBar(
          backgroundColor: FwColors.mist,
          leading: BackButton(onPressed: () => _goBack(context)),
          title: Text(l10n.e03Title),
        ),
        body: ListView(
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
      ),
      data: (item) {
        final sentReply = _sent;
        final savedReply = item.workerReply;
        if (sentReply != null || item.isAnswered || savedReply != null) {
          return _buildSentScreen(
            context,
            item: item,
            replyMessage: sentReply?.message ?? savedReply?.message ?? '',
            replyAction: sentReply != null
                ? _actionLabel(sentReply.action, l10n)
                : (savedReply?.action == ReplyAction.requestClearerPhoto
                      ? l10n.e03ClearerPhoto
                      : l10n.e03Advice),
            sentAt: sentReply?.createdAt ?? savedReply?.createdAt,
            correctedLabel:
                sentReply?.correctedLabel ?? savedReply?.correctedLabel,
            l10n: l10n,
          );
        }
        return _buildPendingScreen(
          context,
          item: item,
          woredaName: woredaName,
          l10n: l10n,
        );
      },
    );
  }

  Widget _buildSentScreen(
    BuildContext context, {
    required ReferralSummary item,
    required String replyMessage,
    required String replyAction,
    required DateTime? sentAt,
    required String? correctedLabel,
    required AppLocalizations l10n,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final sentLabel = sentAt == null
        ? ''
        : _sentDateFormat.format(sentAt.toLocal());

    return Scaffold(
      backgroundColor: FwColors.mist,
      appBar: AppBar(
        backgroundColor: FwColors.mist,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _goBack(context),
        ),
        title: Column(
          children: [
            Text(
              '${item.cropName}, ${item.shortRef}',
              style: textTheme.titleMedium,
            ),
            Text(
              l10n.e03ReviewCaseSubtitle,
              style: textTheme.bodySmall?.copyWith(color: FwColors.inkSoft),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(FwSpacing.page),
        children: [
          const SizedBox(height: FwSpacing.s4),
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: FwColors.sprout,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: FwColors.surface, size: 28),
            ),
          ),
          const SizedBox(height: FwSpacing.s2),
          Text(
            l10n.e03SentHeading,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: FwSpacing.s1),
          Text(
            l10n.e03SentSubtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: FwColors.inkMuted),
          ),
          const SizedBox(height: FwSpacing.s5),
          DecoratedBox(
            decoration: BoxDecoration(
              color: FwColors.surface,
              borderRadius: FwRadius.cardAll,
              border: Border.all(color: FwColors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(FwSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.e03YourReply, style: textTheme.titleMedium),
                      FwStatusPill(
                        label: l10n.e01Answered,
                        tone: FwStatusTone.attention,
                      ),
                    ],
                  ),
                  const SizedBox(height: FwSpacing.s2),
                  Text(replyMessage, style: textTheme.bodyLarge),
                  if (correctedLabel case final label?) ...[
                    const SizedBox(height: FwSpacing.s2),
                    Text(
                      l10n.e03CorrectionSaved(label),
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.inkMuted,
                      ),
                    ),
                  ],
                  if (sentLabel.isNotEmpty) ...[
                    const SizedBox(height: FwSpacing.s2),
                    Text(
                      l10n.e03SentMeta(replyAction, sentLabel),
                      style: textTheme.bodySmall?.copyWith(
                        color: FwColors.inkSoft,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: FwSpacing.s4),
          FilledButton(
            onPressed: () => _goBack(context),
            child: Text(l10n.e03BackToQueue),
          ),
          const SizedBox(height: FwSpacing.s2),
          OutlinedButton(
            onPressed: () => context.go(Routes.expertHome),
            child: Text(l10n.e03ViewDashboard),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingScreen(
    BuildContext context, {
    required ReferralSummary item,
    required String woredaName,
    required AppLocalizations l10n,
  }) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final textTheme = Theme.of(context).textTheme;
    final referredTime = _timeFormat.format(item.createdAt.toLocal());
    final assessment = item.assessment;

    final (pillLabel, pillTone) = switch (assessment?.outcome) {
      AssessmentOutcome.successful => (
        l10n.f04StatusEarlyAnswer,
        FwStatusTone.done,
      ),
      AssessmentOutcome.uncertain => (
        l10n.e02ReasonAiUncertain,
        FwStatusTone.done,
      ),
      AssessmentOutcome.unsupported => (
        l10n.e02ReasonAiUnsupported,
        FwStatusTone.neutral,
      ),
      AssessmentOutcome.failed => (l10n.e02ReasonAiFailed, FwStatusTone.danger),
      AssessmentOutcome.pending ||
      AssessmentOutcome.unknown ||
      null => (l10n.f04StatusCheckingPhoto, FwStatusTone.pending),
    };

    final reasonText = switch (item.reason) {
      'farmer_requested' => l10n.e03FarmerRequested,
      'ai_uncertain' => l10n.e02ReasonAiUncertain,
      'ai_unsupported' => l10n.e02ReasonAiUnsupported,
      'ai_failed' => l10n.e02ReasonAiFailed,
      _ => l10n.e03ReasonUnknown,
    };

    final aiHeadline = switch (assessment?.outcome) {
      AssessmentOutcome.successful ||
      AssessmentOutcome.uncertain => assessment?.label ?? pillLabel,
      AssessmentOutcome.unsupported => l10n.f04AiUnsupported,
      AssessmentOutcome.failed => l10n.f04AiFailedTitle,
      AssessmentOutcome.pending => l10n.f04StatusCheckingPhoto,
      AssessmentOutcome.unknown || null => l10n.e03NoAssessment,
    };

    return Scaffold(
      backgroundColor: FwColors.mist,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 204 + topInset,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CasePhotoImage.byId(
                      caseId: item.caseId,
                      photoId: item.photoId,
                      fit: BoxFit.cover,
                      cacheWidth: 1024,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: topInset + 84,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              FwColors.forest.withValues(alpha: 0.72),
                              FwColors.forest.withValues(alpha: 0.42),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        FwSpacing.s3,
                        topInset + FwSpacing.s3,
                        FwSpacing.s3,
                        FwSpacing.s8,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: l10n.back,
                              onPressed: () => _goBack(context),
                              style: IconButton.styleFrom(
                                backgroundColor: FwColors.forest.withValues(
                                  alpha: 0.65,
                                ),
                                foregroundColor: FwColors.surface,
                              ),
                              icon: const Icon(Icons.arrow_back),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${item.cropName} ${item.shortRef}',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: FwColors.surface,
                                      shadows: const [
                                        Shadow(
                                          blurRadius: 6,
                                          color: FwColors.photoScrim,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${l10n.e02ReferredLabel} $referredTime, $woredaName',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: FwColors.mist,
                                      shadows: const [
                                        Shadow(
                                          blurRadius: 6,
                                          color: FwColors.photoScrim,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: FwSpacing.touchTarget),
                          ],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 24,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: FwColors.mist,
                          borderRadius: FwRadius.sheetTop,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                FwSpacing.page,
                FwSpacing.s1,
                FwSpacing.page,
                FwSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: FwColors.surface,
                      borderRadius: FwRadius.cardAll,
                      border: Border.all(color: FwColors.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(FwSpacing.page),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.e03PreliminaryOutcome,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: FwColors.inkSoft,
                                  ),
                                ),
                              ),
                              const SizedBox(width: FwSpacing.s2),
                              FwStatusPill(label: pillLabel, tone: pillTone),
                            ],
                          ),
                          const SizedBox(height: FwSpacing.s2),
                          Text(aiHeadline, style: textTheme.titleMedium),
                          if (assessment?.confidence case final conf?) ...[
                            const SizedBox(height: FwSpacing.s1),
                            Text(
                              l10n.f04ConfidenceLabel((conf * 100).round()),
                              style: textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: FwSpacing.s2),
                          Text(
                            l10n.e03ReferralSummaryLine(
                              reasonText,
                              item.symptoms,
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              color: FwColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: FwSpacing.s3),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: FwColors.surface,
                      borderRadius: FwRadius.cardAll,
                      border: Border.all(color: FwColors.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(FwSpacing.page),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.e03ReplyToFarmer,
                            style: textTheme.titleMedium,
                          ),
                          if (_submitFailure case final failure?) ...[
                            const SizedBox(height: FwSpacing.s3),
                            FwMessageBanner(
                              message: failure.kind == FailureKind.conflict
                                  ? l10n.e03SendConflict
                                  : l10n.e03SendError,
                            ),
                          ],
                          const SizedBox(height: FwSpacing.s3),
                          Text(
                            l10n.e03ResponseType,
                            style: textTheme.labelMedium,
                          ),
                          const SizedBox(height: FwSpacing.s2 - 2),
                          Material(
                            color: FwColors.surface,
                            shape: const RoundedRectangleBorder(
                              borderRadius: FwRadius.controlAll,
                              side: BorderSide(color: FwColors.line),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              key: ReferralReplyScreen.responseTypeKey,
                              onTap: _submitting
                                  ? null
                                  : () => _pickResponseType(l10n),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: FwSpacing.s3,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 52,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _actionLabel(_action, l10n),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: FwColors.forest,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        color: FwColors.inkSoft,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: FwSpacing.s4),
                          Text(
                            l10n.e03CorrectAiTitle,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: FwSpacing.s1),
                          Text(
                            l10n.e03CorrectAiQuestion,
                            style: textTheme.bodySmall?.copyWith(
                              color: FwColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: FwSpacing.s2),
                          Wrap(
                            spacing: FwSpacing.s2,
                            children: [
                              for (final verdict in CorrectionVerdict.values)
                                ChoiceChip(
                                  key: Key('e03-verdict-${verdict.wire}'),
                                  label: Text(_verdictLabel(verdict, l10n)),
                                  selected: _verdict == verdict,
                                  onSelected: _submitting
                                      ? null
                                      : (selected) => setState(() {
                                          _verdict = selected
                                              ? verdict
                                              : null;
                                          _correctedLabelError = null;
                                        }),
                                ),
                            ],
                          ),
                          if (_verdict == CorrectionVerdict.partlyCorrect ||
                              _verdict == CorrectionVerdict.incorrect) ...[
                            const SizedBox(height: FwSpacing.s3),
                            FwTextField(
                              fieldKey: ReferralReplyScreen.correctedLabelKey,
                              label: l10n.e03CorrectedLabel,
                              hint: l10n.e03CorrectedLabelHint,
                              controller: _correctedLabel,
                              enabled: !_submitting,
                              errorText: _correctedLabelError == null
                                  ? null
                                  : l10n.e03CorrectedLabelRequired,
                              onChanged: (_) {
                                if (_correctedLabelError != null) {
                                  setState(
                                    () => _correctedLabelError = null,
                                  );
                                }
                              },
                            ),
                          ],
                          if (_verdict != null) ...[
                            const SizedBox(height: FwSpacing.s3),
                            FwTextField(
                              fieldKey: ReferralReplyScreen.correctionNoteKey,
                              label: l10n.e03CorrectionNote,
                              hint: '',
                              controller: _correctionNote,
                              enabled: !_submitting,
                              minLines: 2,
                              maxLines: 3,
                              keyboardType: TextInputType.multiline,
                              helper: l10n.e03CorrectionNoteHelper,
                            ),
                          ],
                          const SizedBox(height: FwSpacing.s3),
                          FwTextField(
                            fieldKey: ReferralReplyScreen.messageKey,
                            label: l10n.e03MessageLabel,
                            hint: l10n.e03MessageHint,
                            controller: _message,
                            enabled: !_submitting,
                            minLines: 3,
                            maxLines: 5,
                            keyboardType: TextInputType.multiline,
                            helper: _messageError == null
                                ? l10n.e03MessageHelper
                                : null,
                            errorText: _messageError == null
                                ? null
                                : l10n.e03MessageRequired,
                            onChanged: (_) {
                              if (_messageError != null) {
                                setState(() => _messageError = null);
                              }
                            },
                          ),
                          const SizedBox(height: FwSpacing.s4),
                          FilledButton(
                            key: ReferralReplyScreen.submitKey,
                            onPressed: _submitting ? null : _submit,
                            child: Text(
                              _submitting ? l10n.e03Sending : l10n.e03Send,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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

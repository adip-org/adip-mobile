import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/auth_models.dart';

/// The details an extension worker entered on A03-worker, kept so the invite
/// code step (A03-invite) can send them and the details step can be refilled
/// when the user goes back.
class WorkerDraft {
  const WorkerDraft({
    required this.input,
    required this.region,
    required this.zone,
    required this.woreda,
  });

  /// Sign-up input without the invite code.
  final SignUpInput input;
  final AdminArea region;
  final AdminArea zone;
  final AdminArea woreda;
}

/// Extension worker sign-up happens in two steps: details (A03-worker), then
/// the invite code (A03-invite). The details wait here, in memory only, until
/// the code is entered; the account is created in one request with both, so a
/// wrong code never leaves a half-made account. Cleared after success and when
/// the user leaves sign-up.
final workerSignUpDraftProvider =
    NotifierProvider<WorkerSignUpDraft, WorkerDraft?>(WorkerSignUpDraft.new);

class WorkerSignUpDraft extends Notifier<WorkerDraft?> {
  @override
  WorkerDraft? build() => null;

  void save(WorkerDraft draft) => state = draft;

  void clear() => state = null;
}

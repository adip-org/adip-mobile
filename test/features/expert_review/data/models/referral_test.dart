import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/expert_review/data/models/referral.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a referral page from the contract shape', () {
    final page = ReferralPage.fromJson({
      'items': [
        {
          'id': '00000000-0000-4000-8000-000000000031',
          'caseId': '00000000-0000-4000-8000-000000000021',
          'woredaId': '00000000-0000-4000-8000-000000000011',
          'reason': 'ai_uncertain',
          'createdAt': '2026-12-13T09:00:00.000Z',
          'case': {
            'id': '00000000-0000-4000-8000-000000000021',
            'cropName': 'Maize',
            'symptoms': 'Leaf spots',
            'status': 'answered',
            'photoId': null,
            'referralPending': false,
            'assessment': {
              'outcome': 'uncertain',
              'label': 'Leaf discoloration',
              'confidence': 0.42,
            },
            'workerReply': {
              'id': '00000000-0000-4000-8000-000000000051',
              'caseId': '00000000-0000-4000-8000-000000000021',
              'action': 'advise',
              'message': 'Check the lower leaves.',
              'createdAt': '2026-12-13T12:00:00.000Z',
            },
            'createdAt': '2026-12-13T08:00:00.000Z',
            'referredAt': '2026-12-13T09:00:00.000Z',
          },
        },
      ],
      'nextCursor': null,
    });

    expect(page.items, hasLength(1));
    expect(page.nextCursor, isNull);
    expect(page.answeredCount, 1);
    expect(page.pendingCount, 0);
    final item = page.items.single;
    expect(item.id, '00000000-0000-4000-8000-000000000031');
    expect(item.caseId, '00000000-0000-4000-8000-000000000021');
    expect(item.woredaId, '00000000-0000-4000-8000-000000000011');
    expect(item.reason, 'ai_uncertain');
    expect(item.cropName, 'Maize');
    expect(item.symptoms, 'Leaf spots');
    expect(item.status, ReferralCaseStatus.answered);
    expect(item.photoId, isNull);
    expect(item.assessment?.outcome, AssessmentOutcome.uncertain);
    expect(item.assessment?.label, 'Leaf discoloration');
    expect(item.assessment?.confidence, 0.42);
    expect(item.workerReply?.message, 'Check the lower leaves.');
    expect(item.workerReply?.action, ReplyAction.advise);
    expect(item.createdAt, DateTime.utc(2026, 12, 13, 9));
  });
}

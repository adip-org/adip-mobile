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
          'createdAt': '2026-12-13T09:00:00.000Z',
          'case': {
            'id': '00000000-0000-4000-8000-000000000021',
            'cropName': 'Maize',
            'symptoms': 'Leaf spots',
            'status': 'answered',
            'photoId': null,
            'referralPending': false,
            'assessment': null,
            'workerReply': null,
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
    expect(item.cropName, 'Maize');
    expect(item.symptoms, 'Leaf spots');
    expect(item.status, ReferralCaseStatus.answered);
    expect(item.photoId, isNull);
    expect(item.createdAt, DateTime.utc(2026, 12, 13, 9));
  });
}

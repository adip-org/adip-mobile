import '../../../../core/network/app_failure.dart';
import '../models/notification_models.dart';
import 'notification_repository.dart';

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({
    List<FarmerNotification>? items,
    this.failure,
    this.delay = Duration.zero,
  }) : _items = List<FarmerNotification>.from(items ?? _seed());

  FakeNotificationRepository.empty()
    : _items = <FarmerNotification>[],
      failure = null,
      delay = Duration.zero;

  FakeNotificationRepository.failing(this.failure)
    : _items = <FarmerNotification>[],
      delay = Duration.zero;

  FakeNotificationRepository.withUnread()
    : _items = List<FarmerNotification>.from(_seed()),
      failure = null,
      delay = Duration.zero;

  final List<FarmerNotification> _items;
  final AppFailure? failure;
  final Duration delay;
  int listCalls = 0;

  /// Device tokens registered through the fake (token → platform).
  final Map<String, String> deviceTokens = {};

  @override
  Future<void> registerDeviceToken(
    String token, {
    required String platform,
  }) async {
    await Future<void>.delayed(delay);
    if (failure != null) throw failure!;
    deviceTokens[token] = platform;
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    await Future<void>.delayed(delay);
    if (failure != null) throw failure!;
    deviceTokens.remove(token);
  }

  static List<FarmerNotification> _seed() => [
    FarmerNotification(
      id: '40000000-0000-4000-8000-000000000001',
      caseId: '00000000-0000-4000-8000-000000000021',
      message: 'Your crop report has received a reply.',
      readAt: null,
      createdAt: DateTime.utc(2026, 12, 13, 12),
    ),
  ];

  @override
  Future<NotificationPage> list({String? cursor, int limit = 20}) async {
    listCalls++;
    await Future<void>.delayed(delay);
    if (failure != null) throw failure!;
    final unread = _items.where((item) => item.isUnread).length;
    final start = (int.tryParse(cursor ?? '') ?? 0).clamp(0, _items.length);
    final end = (start + limit).clamp(0, _items.length);
    return NotificationPage(
      items: List<FarmerNotification>.unmodifiable(_items.sublist(start, end)),
      nextCursor: end < _items.length ? '$end' : null,
      unreadCount: unread,
    );
  }

  @override
  Future<FarmerNotification> markRead(String notificationId) async {
    await Future<void>.delayed(delay);
    if (failure != null) throw failure!;
    final index = _items.indexWhere((item) => item.id == notificationId);
    if (index < 0) {
      throw const AppFailure(FailureKind.notFound);
    }
    final current = _items[index];
    if (current.readAt != null) return current;
    final updated = FarmerNotification(
      id: current.id,
      caseId: current.caseId,
      message: current.message,
      readAt: DateTime.utc(2026, 12, 13, 12, 5),
      createdAt: current.createdAt,
    );
    _items[index] = updated;
    return updated;
  }
}

class FarmerNotification {
  const FarmerNotification({
    required this.id,
    required this.caseId,
    required this.message,
    required this.readAt,
    required this.createdAt,
  });

  factory FarmerNotification.fromJson(Map<String, dynamic> json) {
    return FarmerNotification(
      id: json['id'] as String,
      caseId: json['caseId'] as String,
      message: json['message'] as String,
      readAt: json['readAt'] == null
          ? null
          : DateTime.parse(json['readAt'] as String).toUtc(),
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
    );
  }

  final String id;
  final String caseId;
  final String message;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isUnread => readAt == null;
}

class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.nextCursor,
    required this.unreadCount,
  });

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    return NotificationPage(
      items: [
        for (final item in json['items'] as List<dynamic>)
          FarmerNotification.fromJson(item as Map<String, dynamic>),
      ],
      nextCursor: json['nextCursor'] as String?,
      unreadCount: json['unreadCount'] as int,
    );
  }

  final List<FarmerNotification> items;
  final String? nextCursor;
  final int unreadCount;
}

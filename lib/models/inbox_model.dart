class InboxNotification {
  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final Map<String, dynamic> data;

  const InboxNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    required this.data,
  });
}

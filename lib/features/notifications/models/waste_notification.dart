enum NotificationType { booking, tracking, pickup, payment }

class WasteNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  final bool isRead;

  const WasteNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });
}

// Sample Mock Data capturing all your requested notification states
final List<WasteNotification> mockNotifications = [
  WasteNotification(
    id: '1',
    title: 'Payment Received Successfully',
    message: '💳 ₹150.00 received for Ward 5 monthly waste collection clearance.',
    timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    type: NotificationType.payment,
  ),
  WasteNotification(
    id: '2',
    title: 'Waste Picked Up!',
    message: '✅ Your dry waste collection request has been marked as completed by the worker.',
    timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    type: NotificationType.pickup,
  ),
  WasteNotification(
    id: '3',
    title: 'Collection Truck is Near!',
    message: '🚚 The vehicle is currently 500m away from your location. Keep your waste bins ready!',
    timestamp: DateTime.now().subtract(const Duration(hours: 4)),
    type: NotificationType.tracking,
  ),
  WasteNotification(
    id: '4',
    title: 'Collection Booked Successfully',
    message: '📅 Request registered for Tuesday morning collection slot in Thrissur, Ward 5.',
    timestamp: DateTime.now().subtract(const Duration(days: 1)),
    type: NotificationType.booking,
    isRead: true,
  ),
];
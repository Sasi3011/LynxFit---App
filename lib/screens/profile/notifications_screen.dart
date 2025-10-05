import 'dart:async';
import 'package:flutter/material.dart';

// Data model for a notification
class AppNotification {
  final IconData icon;
  final String title;
  final String message;
  final String time;
  bool isRead;

  AppNotification({
    required this.icon,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<AppNotification> _notifications = [];
  late Timer _timer;

  // A pool of potential notifications to be sent periodically
  final List<AppNotification> _notificationPool = [
    AppNotification(icon: Icons.local_fire_department, title: "Calorie Burn Goal!", message: "You're just 200 calories away from hitting your daily goal. A brisk walk could do it!", time: "Now"),
    AppNotification(icon: Icons.shield, title: "New Badge Unlocked!", message: "You've earned the 'Consistency King' badge for working out 5 days in a row. Amazing work!", time: "Now"),
    AppNotification(icon: Icons.self_improvement, title: "Mindfulness Moment", message: "Time for a quick 2-minute meditation. Clear your mind and focus on your breath.", time: "Now"),
    AppNotification(icon: Icons.restaurant, title: "AI Nutrition Tip", message: "Consider adding a source of healthy fats like avocado to your next meal to improve satiety.", time: "Now"),
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialNotifications();

    // Timer to add a new notification every 2 minutes
    _timer = Timer.periodic(const Duration(minutes: 2), (timer) {
      if (_notificationPool.isNotEmpty) {
        setState(() {
          // Add a new notification from the pool to the top of the list
          _notifications.insert(0, _notificationPool.removeAt(0));
        });
      } else {
        timer.cancel(); // Stop the timer if we run out of notifications to show
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Always cancel timers to prevent memory leaks
    super.dispose();
  }

  void _loadInitialNotifications() {
    // This is where you would fetch notifications from a database in a real app.
    // For now, we'll populate it with dummy data.
    setState(() {
      _notifications.addAll([
        AppNotification(icon: Icons.star_outline, title: "Daily Inspiration Boost", message: "Keep pushing! Remember why you started and how far you've come. Your strength is growing every single day!", time: "10:30 AM"),
        AppNotification(icon: Icons.lightbulb_outline, title: "AI Workout Tip", message: "Consider adding a 5-minute dynamic warm-up before your strength training today to improve flexibility and prevent injury.", time: "09:15 AM"),
        AppNotification(icon: Icons.emoji_events_outlined, title: "New Challenge Alert!", message: "The '30-Day Core Crusher' challenge has just started! Join now to earn exclusive badges and boost your core strength.", time: "Yesterday, 06:00 PM", isRead: true),
        AppNotification(icon: Icons.water_drop_outlined, title: "Hydration Reminder", message: "Don't forget to log your water intake! Staying hydrated is crucial for muscle recovery and overall energy levels.", time: "Yesterday, 02:00 PM", isRead: true),
        AppNotification(icon: Icons.check_circle_outline, title: "Profile Update Success", message: "Your profile information has been successfully updated. All changes are now reflected in your account settings.", time: "2 days ago", isRead: true),
        AppNotification(icon: Icons.celebration_outlined, title: "Your Hard Work Pays Off!", message: "Great job staying consistent with your workouts this week! Your dedication is inspiring. Celebrate your small victories!", time: "3 days ago", isRead: true),
      ]);
    });
  }

  void _markAsRead(int index) {
    if (!_notifications[index].isRead) {
      setState(() {
        _notifications[index].isRead = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return _buildNotificationCard(notification, () => _markAsRead(index));
        },
      ),
    );
  }

  Widget _buildNotificationCard(AppNotification notification, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        color: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(notification.icon, color: Colors.orange, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text("New", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(notification.time, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(
                      notification.message,
                      style: TextStyle(color: Colors.grey[300], height: 1.5, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

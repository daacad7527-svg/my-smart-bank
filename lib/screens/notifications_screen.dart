import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Deposit Successful',
      'message': 'Your account has received \$500.00.',
      'time': 'Today, 10:30 AM',
      'icon': Icons.add_circle,
      'color': Colors.green,
      'read': false,
    },
    {
      'title': 'Money Withdrawn',
      'message': '\$100.00 was withdrawn from your account.',
      'time': 'Today, 09:15 AM',
      'icon': Icons.remove_circle,
      'color': Colors.orange,
      'read': false,
    },
    {
      'title': 'Transfer Completed',
      'message': 'Your transfer of \$250.00 was completed.',
      'time': 'Yesterday, 04:20 PM',
      'icon': Icons.send,
      'color': Colors.blue,
      'read': true,
    },
    {
      'title': 'Account Updated',
      'message': 'Your account information was updated.',
      'time': 'Yesterday, 11:00 AM',
      'icon': Icons.person,
      'color': Colors.purple,
      'read': true,
    },
  ];

  int get unreadCount =>
      notifications.where((item) => item['read'] == false).length;

  void markAllAsRead() {
    setState(() {
      for (var item in notifications) {
        item['read'] = true;
      }
    });
  }

  void markAsRead(int index) {
    setState(() {
      notifications[index]['read'] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),

      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: unreadCount == 0 ? null : markAllAsRead,
            child: const Text(
              'Read all',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),

      body: Column(
        children: [

          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_active,
                  color: Color(0xFF1565C0),
                  size: 35,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$unreadCount unread notifications',
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: const Color(0xFF1565C0),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: notifications.isEmpty
                ? const Center(
                    child: Text('No notifications available'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      final isRead = item['read'] as bool;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isRead
                            ? Colors.white
                            : const Color(0xFFEAF3FF),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),

                          leading: CircleAvatar(
                            backgroundColor:
                                (item['color'] as Color).withAlpha(35),
                            child: Icon(
                              item['icon'] as IconData,
                              color: item['color'] as Color,
                            ),
                          ),

                          title: Text(
                            item['title'] as String,
                            style: TextStyle(
                              fontWeight: isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                            ),
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 5),
                              Text(item['message'] as String),
                              const SizedBox(height: 7),
                              Text(
                                item['time'] as String,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),

                          trailing: isRead
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                )
                              : const Icon(
                                  Icons.circle,
                                  color: Color(0xFF1565C0),
                                  size: 12,
                                ),

                          onTap: () {
                            markAsRead(index);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
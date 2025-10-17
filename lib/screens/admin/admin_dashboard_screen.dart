import 'package:cet204quiz/screens/admin/manage_quizzes_screen.dart';
import 'package:cet204quiz/screens/admin/statistics_screen.dart';
import 'package:cet204quiz/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await authService.signOut();
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // แถวสถิติ
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: "Users",
                    stream: FirebaseFirestore.instance.collection('users').snapshots(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    title: "Quizzes",
                    stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // เมนูจัดการ
            MenuCard(
              title: "Manage Quizzes",
              subtitle: "Create, edit, delete",
              icon: Icons.article,
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ManageQuizzesScreen()));
              },
            ),
            const SizedBox(height: 16),
            MenuCard(
              title: "View Statistics",
              subtitle: "Scores and performance",
              icon: Icons.bar_chart,
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const StatisticsScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Widget แสดงการ์ดข้อมูลสรุป
class StatCard extends StatelessWidget {
  final String title;
  final Stream<QuerySnapshot> stream;

  const StatCard({Key? key, required this.title, required this.stream})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black54,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[300],
              ),
            ),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator(
                    color: Colors.tealAccent,
                  );
                }
                return Text(
                  snapshot.data!.docs.length.toString(),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: Colors.tealAccent,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Widget แสดงการ์ดเมนู
class MenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const MenuCard({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black54,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.tealAccent),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[400]),
        ),
        onTap: onTap,
      ),
    );
  }
}

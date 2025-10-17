import 'package:cet204quiz/screens/auth/profile_screen.dart';
import 'package:cet204quiz/screens/user/quiz_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cet204quiz/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuizListScreen extends StatefulWidget {
  @override
  _QuizListScreenState createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String userRole = 'user';

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      String role = await _firestoreService.getUserRole(uid);
      if (mounted) {
        setState(() {
          userRole = role;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // 🖤 พื้นหลังมืด
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.redAccent,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text(
            "CET QUIZ 208",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.redAccent),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              );
            },
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No quizzes available right now.",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          var quizzes = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              var quiz = quizzes[index];
              var quizTitle = quiz.get('title') ?? 'No Title';
              var quizDesc = quiz.get('description') ?? '';

              return Card(
                color: const Color(0xFF1E1E1E), // เทาเข้ม
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  title: Text(
                    quizTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    quizDesc,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      color: Colors.redAccent),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          quizId: quiz.id,
                          quizTitle: quizTitle,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: userRole == 'admin'
          ? FloatingActionButton(
              backgroundColor: Colors.redAccent,
              onPressed: () {
                // Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditQuizScreen()));
              },
              child: const Icon(Icons.add, color: Colors.white),
              tooltip: 'Add Quiz',
            )
          : null,
    );
  }
}

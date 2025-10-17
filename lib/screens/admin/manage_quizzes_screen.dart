import 'package:cet204quiz/screens/admin/add_edit_quiz_screen.dart';
import 'package:cet204quiz/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageQuizzesScreen extends StatelessWidget {
  const ManageQuizzesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    void _showDeleteConfirmation(
        BuildContext context, String quizId, String quizTitle) {
      showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return AlertDialog(
            backgroundColor: Colors.black87, // 🖤 ธีมเข้ม
            title: Text(
              'Confirm Deletion',
              style: TextStyle(color: Colors.redAccent),
            ),
            content: Text(
              'Are you sure you want to delete the quiz "$quizTitle"? This action cannot be undone.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('Cancel', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
              ),
              TextButton(
                child: Text('Delete', style: TextStyle(color: Colors.redAccent)),
                onPressed: () {
                  firestoreService.deleteQuiz(quizId);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // พื้นหลังมืด
      appBar: AppBar(
        title: const Text(
          "Manage Quizzes",
          style: TextStyle(color: Colors.redAccent),
        ),
        backgroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.redAccent));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
                child: Text(
              "No quizzes found. Tap '+' to add one.",
              style: TextStyle(color: Colors.white70),
            ));
          }

          var quizzes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              var quiz = quizzes[index];
              var quizTitle = quiz['title'] ?? 'No Title';

              return Card(
                color: Colors.black54, // 🖤 การ์ดสีเข้ม
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    quizTitle,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    quiz['description'] ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.redAccent),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditQuizScreen(
                                  /* quiz: quiz */),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          _showDeleteConfirmation(context, quiz.id, quizTitle);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddEditQuizScreen()),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Quiz',
      ),
    );
  }
}

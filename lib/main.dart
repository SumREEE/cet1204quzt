import 'package:cet204quiz/screens/admin/admin_dashboard_screen.dart';
import 'package:cet204quiz/screens/auth/login_screen.dart';
import 'package:cet204quiz/screens/user/quiz_list_screen.dart';
import 'package:cet204quiz/services/auth_service.dart';
import 'package:cet204quiz/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // เอาแถบ Debug ออก
        title: 'CET QUIZ 208',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: AuthWrapper(),
      ),
    );
  }
}

// --- 1. AuthWrapper: ด่านแรก เช็คว่า Login หรือยัง ---
class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return StreamBuilder<User?>(
      stream: authService.user,
      builder: (_, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // ระหว่างรอ ให้แสดงหน้าจอโหลด
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        final User? user = snapshot.data;
        if (user != null) {
          // ถ้า Login แล้ว, ให้ไปเช็ค Role ต่อ
          return RoleBasedRedirect(uid: user.uid);
        } else {
          // ถ้ายังไม่ Login, ไปหน้า Login
          return LoginScreen();
        }
      },
    );
  }
}

// --- 2. RoleBasedRedirect: ด่านสอง เช็ค Role และส่งไปหน้าที่ถูกต้อง ---
class RoleBasedRedirect extends StatelessWidget {
  final String uid;
  const RoleBasedRedirect({Key? key, required this.uid}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return FutureBuilder<String>(
      // ดึงข้อมูล role จาก Firestore
      future: firestoreService.getUserRole(uid),
      builder: (_, AsyncSnapshot<String> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // ระหว่างรอเช็ค Role ให้แสดงหน้าจอโหลด
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          final String role = snapshot.data!;
          if (role == 'admin') {
            // ถ้าเป็น admin, ไปหน้า Admin Dashboard
            return AdminDashboardScreen();
          } else {
            // ถ้าเป็น user หรืออื่นๆ, ไปหน้า Quiz List
            return QuizListScreen();
          }
        } else {
          // กรณีเกิดข้อผิดพลาด, ให้ไปหน้า Quiz List เพื่อความปลอดภัย
          return QuizListScreen();
        }
      },
    );
  }
}
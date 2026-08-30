import 'package:flutter/material.dart';
import 'oidc_login_screen.dart'; // ดึงไฟล์หน้า Login ของเราเข้ามา

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frontend 2 (OIDC)',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // ตั้งค่าให้หน้าแรกสุดที่แอปเปิดขึ้นมา คือหน้า OidcLoginScreen ของเรา
      home: const OidcLoginScreen(), 
    );
  }
}
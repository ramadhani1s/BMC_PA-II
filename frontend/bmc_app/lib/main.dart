import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/admin': (context) => Scaffold(body: Center(child: Text("Admin Page"))),
        '/mentor': (context) => Scaffold(body: Center(child: Text("Mentor Page"))),
        '/siswa': (context) => Scaffold(body: Center(child: Text("Siswa Page"))),
      },
    );
  }
}
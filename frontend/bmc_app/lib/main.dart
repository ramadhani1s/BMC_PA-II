import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/splash_page.dart';
import 'pages/admin_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      debugShowCheckedModeBanner: false,

      initialRoute: '/',

      routes: {
        '/': (context) => SplashPage(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/admin': (context) => AdminPage(),

        // sementara dummy dulu
        '/mentor': (context) => Scaffold(body: Center(child: Text("Mentor Page"))),
        '/siswa': (context) => Scaffold(body: Center(child: Text("Siswa Page"))),
      },
    );
  }
}
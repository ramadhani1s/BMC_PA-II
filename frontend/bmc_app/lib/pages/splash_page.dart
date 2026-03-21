import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {

    // delay biar keliatan splash dikit
    await Future.delayed(Duration(seconds: 2));

    // 🔥 LANGSUNG KE LOGIN (sementara, bypass session)
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          "Loading...",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
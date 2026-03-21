import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void handleLogin() async {

  final result = await ApiService.login(
    emailController.text,
    passwordController.text,
  );

  if (result != null) {

    String role = result['role'];
    String nama = result['nama'];

    // 🔥 SIMPAN SESSION
    await SessionService.saveSession(nama, role);

    // 🔥 REDIRECT
    if (role == "admin") {
      Navigator.pushReplacementNamed(context, '/admin');
    } else if (role == "mentor") {
      Navigator.pushReplacementNamed(context, '/mentor');
    } else {
      Navigator.pushReplacementNamed(context, '/siswa');
    }

  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Login gagal")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password"),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: handleLogin,
              child: Text("Login"),
            ),

            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register');
              },
              child: Text("Belum punya akun? Register"),
            )

          ],
        ),
      ),
    );
  }
  
}
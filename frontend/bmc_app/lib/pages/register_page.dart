import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  int selectedRole = 3; // default siswa

  void handleRegister() async {
    bool success = await ApiService.register(
      namaController.text,
      emailController.text,
      passwordController.text,
      selectedRole,
    );

    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Register gagal")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaController,
              decoration: InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Password"),
            ),

            DropdownButton<int>(
              value: selectedRole,
              items: [
                DropdownMenuItem(value: 1, child: Text("Admin")),
                DropdownMenuItem(value: 2, child: Text("Mentor")),
                DropdownMenuItem(value: 3, child: Text("Siswa")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedRole = value!;
                });
              },
            ),

            ElevatedButton(
              onPressed: handleRegister,
              child: Text("Register"),
            ),
          ],
        ),
      ),
    );
  }
}
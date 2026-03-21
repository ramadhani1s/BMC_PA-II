import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminPage extends StatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {

  List users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() async {
    final data = await ApiService.getPendingUsers();
    setState(() {
      users = data;
    });
  }

  void approve(int id) async {
    bool success = await ApiService.approveUser(id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User di-approve")),
      );
      loadUsers();
    }
  }

  void reject(int id) async {
    bool success = await ApiService.rejectUser(id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User ditolak")),
      );
      loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin - Verifikasi Siswa"),
      ),
      body: users.isEmpty
          ? Center(child: Text("Tidak ada user pending"))
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {

                final user = users[index];

                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(user['nama']),
                    subtitle: Text(user['email']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        IconButton(
                          icon: Icon(Icons.check, color: Colors.green),
                          onPressed: () => approve(user['id']),
                        ),

                        IconButton(
                          icon: Icon(Icons.close, color: Colors.red),
                          onPressed: () => reject(user['id']),
                        ),

                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MentorPage(),
    );
  }
}

class MentorPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mentor BMC"),
      ),
      body: FutureBuilder(
        future: ApiService.getMentors(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          var mentors = snapshot.data as List;

          return ListView.builder(
            itemCount: mentors.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(mentors[index]['name']),
                subtitle: Text(mentors[index]['subject']),
              );
            },
          );
        },
      ),
    );
  }
}
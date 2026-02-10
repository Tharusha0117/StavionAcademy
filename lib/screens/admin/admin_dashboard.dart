import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'add_content_screen.dart';

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Panel"),
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: () => AuthService().signOut())],
      ),
      body: Center(child: Text("Manage your academy contents here.")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddContentScreen())),
        child: Icon(Icons.add),
      ),
    );
  }
}
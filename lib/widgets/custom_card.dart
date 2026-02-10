import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final String title;
  final double progress;

  CustomCard({required this.title, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade800, Colors.teal]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Continue Learning:", style: TextStyle(color: Colors.white70)),
          Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 15),
          LinearProgressIndicator(value: progress, color: Colors.white, backgroundColor: Colors.white24),
        ],
      ),
    );
  }
}
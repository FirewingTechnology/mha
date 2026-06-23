import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(FounderApp());
}

class FounderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nivara Founder Command',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: DashboardScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthService();
  await auth.init();

  runApp(FounderApp(isAuthenticated: auth.isAuthenticated));
}

class FounderApp extends StatelessWidget {
  final bool isAuthenticated;

  const FounderApp({Key? key, required this.isAuthenticated}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NIVARA Founder Command',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: isAuthenticated ? DashboardScreen() : const LoginScreen(),
    );
  }
}

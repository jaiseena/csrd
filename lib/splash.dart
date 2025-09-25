import 'package:flutter/material.dart';
// Import your HomePage and LoginPage widgets
import 'home_page.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  void _checkLogin() async {
    // Simulate a delay
    await Future.delayed(Duration(seconds: 2));
    // Check if user is logged in
    bool loggedIn = false; // replace with your check
    if (loggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          'assets/logo.JPG', // Change to your image path
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

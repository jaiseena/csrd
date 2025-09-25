//jaiseenajoy@gmail.com
//12345678

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:new_flutter/adminhome.dart';
import 'package:new_flutter/login_page.dart';
import 'package:new_flutter/splash.dart';
import 'package:new_flutter/userhome.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  final role = prefs.getString('role') ?? 'user';
  final panchayath = prefs.getString('panchayath') ?? '';

  runApp(MyApp(isLoggedIn: isLoggedIn, role: role, panchayath: panchayath));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String role;
  final String panchayath;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    required this.role,
    required this.panchayath,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home:
          isLoggedIn
              ? (role == 'admin'
                  ? AdminHomePage()
                  : UserHomePage(panchayath: panchayath))
              : const LoginPage(),
    );
  }
}

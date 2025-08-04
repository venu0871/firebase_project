import 'dart:async';
import 'package:dummy_project/firebase/service/home_page.dart';
import 'package:dummy_project/firebase/service/login_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 4), () {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        //user not logged => go to login screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => loginPage()),
          (rootBundle) => false,
        );
      } else {
        // user already logged =>go to home screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
          (rootBundle) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      body: Container(
        color: Colors.white70,
        height: double.infinity,
        width: double.infinity,
        child: Image.asset('assets/images/kpaukshtite.jpg'),
      ),
    );
  }
}

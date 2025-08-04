import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class ResetPasswordPage extends StatelessWidget {
  final _emailController = TextEditingController();

  bool isValidEmail(String email) {
    final RegExp emailRegExp = RegExp(
      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
    );
    return emailRegExp.hasMatch(email);
  }

  ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reset Password')),
      body: Container(
        margin: EdgeInsets.all(12),
        child: Column(
          //crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter Email',
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextButton(
              onPressed: () {
                resetPassword(context);
              },
              style: TextButton.styleFrom(backgroundColor: Colors.blue),
              child: Text('Reset Password'),
            ),
          ],
        ),
      ),
    );
  }

  void resetPassword(BuildContext context) async {
    var email = _emailController.text.trim();

    if (email.isEmpty) {
      Get.showSnackbar(
        GetSnackBar(
          title: 'Warning',
          message: 'Please enter an email',
          duration: Duration(seconds: 2),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!isValidEmail(email)) {
      Get.showSnackbar(
        GetSnackBar(
          title: 'Warning',
          message: 'Invalid email address',
          duration: Duration(seconds: 2),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    Navigator.pop(context);

    // Proceed with password reset logic here
    Get.showSnackbar(
      GetSnackBar(
        title: 'Success',
        message: 'Reset link sent to $email',
        duration: Duration(seconds: 2),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
      ),
    );
  }
}

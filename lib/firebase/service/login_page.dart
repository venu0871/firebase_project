import 'package:dummy_project/firebase/service/home_page.dart';
import 'package:dummy_project/firebase/service/registration_screen.dart';
import 'package:dummy_project/firebase/service/reset_password_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class loginPage extends StatefulWidget {
  const loginPage({super.key});

  @override
  State<loginPage> createState() => _loginPageState();
}

class _loginPageState extends State<loginPage> {
  bool isLoading = false;
  final _fromKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _email;
  String? _password;

  bool isValidEmail(String email) {
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  void doAnonymousLogin() async {
    setState(() {
      isLoading = true;
    });
    UserCredential userCredential = await FirebaseAuth.instance
        .signInAnonymously();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomePage()),
      (Route<dynamic> route) => false,
    );
    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    super.dispose();
    _emailController.dispose();
    _passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _fromKey,

      child: Scaffold(
        appBar: AppBar(
          title: Text('LogIn'),
          actions: [
            MaterialButton(
              onPressed: () {
                doAnonymousLogin();
              },
              child: Text('Skip'),
            ),
          ],
          automaticallyImplyLeading: false,
        ),

        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'enter email';
                        } else if (!isValidEmail(value)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'enter password';
                        } else if (value.length < 6) {
                          return 'enter more than six';
                        }
                        return null;
                      },
                      controller: _passwordController,
                      keyboardType: TextInputType.number,
                      obscuringCharacter: 'x',
                      obscureText: true,
                      maxLength: 10,
                      decoration: InputDecoration(
                        labelText: 'password',
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(),
                      ),
                    ),

                    SizedBox(
                      height: 40,
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          logIn();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: Text(
                          'Login',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 5),
                    GestureDetector(
                      onTap: () {
                        Get.offAll(RegistrationScreen());
                      },
                      child: Container(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "Don't have account Register",
                          style: TextStyle(
                            color: Colors.pink,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResetPasswordPage(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        child: Text('Forget Password'),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> logIn() async {
    if (_fromKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      try {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password)
            .then((user) {
              Get.offAll(HomePage());
            });

        Get.showSnackbar(
          GetSnackBar(
            message: 'User logIn successfully',
            duration: Duration(seconds: 5),
            backgroundColor: Colors.green,
          ),
        );
        _emailController.clear();
        _passwordController.clear();
      } on FirebaseAuthException catch (e) {
        Get.showSnackbar(GetSnackBar(messageText: Text('Error: $e')));
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> sendVerificationEmail(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();

        Get.showSnackbar(
          GetSnackBar(
            title: 'Success',
            message: 'Email verification link has been sent to your email ID.',
            duration: Duration(seconds: 3),
            backgroundColor: Colors.cyan,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
          (route) => false,
        );
      } else {
        Get.showSnackbar(
          GetSnackBar(
            title: 'Info',
            message: 'Email is already verified or user is null.',
            duration: Duration(seconds: 3),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      Get.showSnackbar(
        GetSnackBar(
          title: 'Error',
          message: 'Failed to send verification email: $e',
          duration: Duration(seconds: 3),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void googleAuthentiCation() {}
}

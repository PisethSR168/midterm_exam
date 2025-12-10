import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:midterm_exam/login_user.dart';

class SignupUser extends StatefulWidget {
  const SignupUser({super.key});

  @override
  State<SignupUser> createState() => _SignupUserState();
}

class _SignupUserState extends State<SignupUser> {
  final _keyForm = GlobalKey<FormState>();
  bool isPassword = true;
  bool isConfirmPassword = true;

  void togglePassword() {
    setState(() {
      isPassword = !isPassword;
    });
  }

  void toggleConfirmPassword() {
    setState(() {
      isConfirmPassword = !isConfirmPassword;
    });
  }

  Future<void> signupUser(
    BuildContext context,
    String fullname,
    String email,
    String password,
  ) async {
    try {
      EasyLoading.show(status: 'Signing up...');
      await Future.delayed(Duration(seconds: 1));
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      String userID = userCredential.user!.uid;

      // save user info in firestore

      await FirebaseFirestore.instance.collection('users').doc(userID).set({
        'fullName': fullname,
        'email': email,
        'createdAt': DateTime.now(),
      });
      if (!context.mounted) return;
      EasyLoading.showSuccess('Sign up successful!');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => LoginUser()));
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      String message = 'An error occurred during sign up.';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'The account already exists for that email.';
      }
      EasyLoading.showError(message);
    } catch (ex) {
      if (!mounted) return;
      EasyLoading.showError('An unexpected error occurred: $ex');
    }
  }

  TextEditingController txtFullname = TextEditingController();
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  TextEditingController txtConfirmPassword = TextEditingController();

  @override
  void dispose() {
    txtFullname.dispose();
    txtEmail.dispose();
    txtPassword.dispose();
    txtConfirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Signup User')),
      body: SingleChildScrollView(
        child: Form(
          key: _keyForm,
          child: Column(
            children: <Widget>[
              Container(
                alignment: Alignment.center,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Image.asset(
                  'assets/images/user.png',
                  package: null,
                  height: 120,
                  width: 120,
                ),
              ),
              Container(
                margin: const EdgeInsets.all(15),
                child: TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Fullname is required';
                    }
                    return null;
                  },
                  controller: txtFullname,
                  decoration: const InputDecoration(
                    labelText: 'Fullname',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_circle),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(15),
                child: TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                  controller: txtEmail,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                  controller: txtPassword,
                  obscureText: isPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: togglePassword,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(15),
                child: TextFormField(
                  controller: txtConfirmPassword,
                  obscureText: isConfirmPassword,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != txtPassword.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: toggleConfirmPassword,
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(15),
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                  ),
                  onPressed: () {
                    if (_keyForm.currentState!.validate()) {
                      String strFullname = txtFullname.text;
                      String strEmail = txtEmail.text;
                      String strPassword = txtPassword.text;
                      signupUser(context, strFullname, strEmail, strPassword);
                    }
                  },
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

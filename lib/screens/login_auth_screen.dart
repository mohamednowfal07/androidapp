// ignore_for_file: use_build_context_synchronously, unused_import

import 'package:android_app/main.dart';
import 'package:android_app/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _obscurePassword = true;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _islogin = true;
  String errorMessage = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _islogin ? Text("Login") : Text("Sign up"),
              SizedBox(height: 20),
              const Icon(Icons.password, size: 100, color: Colors.deepPurple),
              const SizedBox(height: 30),
              const Text(
                'Auth-Screen',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.mail,
                      color: Color.fromARGB(87, 18, 45, 226)),
                  hintText: 'e-mail',
                  labelText: 'e-mail',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock,
                      color: Color.fromARGB(255, 16, 4, 187)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color.fromARGB(255, 30, 17, 180),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  hintText: 'Password',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  _handleAuth();
                },
                child: _islogin ? Text('Login') : Text('Sign up'),
              ),
              SizedBox(height: 30),
              TextButton(
                onPressed: () {
                  setState(() {
                    _islogin = !_islogin;
                  });
                },
                child: _islogin
                    ? Text('Create Account')
                    : Text('Already have an account'),
              ),
              SizedBox(height: 5),
              //Center(child: Divider()),
              ElevatedButton.icon(
                onPressed: () {
                  _signInwithgoogle();
                },
                label: Text('Sign in with google'),
                icon: Icon(Icons.login),
              ),
              SizedBox(height: 10),
              Text(errorMessage, style: TextStyle(color: Colors.redAccent)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAuth() async {
    try {
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();
      if (_islogin) {
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        SharedPreferences preferences = await SharedPreferences.getInstance();
        await preferences.setString('username', email);
        await preferences.setString('Password', password);
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MainScreen(user: FirebaseAuth.instance.currentUser),
            ),
            (route) => false);
      } else {
        await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        SharedPreferences preferences = await SharedPreferences.getInstance();
        await preferences.setString('username', email);
        await preferences.setString('Password', password);
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MainScreen(user: FirebaseAuth.instance.currentUser),
            ),
            (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message!;
      });
    }
  }

  Future<void> _signInwithgoogle() async {
    try {
      final GoogleSignInAccount? googleuser = await GoogleSignIn().signIn();

      if (googleuser == null) {
        setState(() {
          errorMessage = "Sign in cancelled";
        });
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleuser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (UserCredential.user != null) {
        SharedPreferences preferences = await SharedPreferences.getInstance();
        await preferences.setString(
            'username', UserCredential.user!.email.toString());
        await preferences.setString(
            'Password', UserCredential.user!.uid.toString());
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  HomeScreen(user: FirebaseAuth.instance.currentUser),
            ),
            (route) => false);
      } else {
        setState(() {
          errorMessage = "Sign in failed";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Sign in failed: $e";
      });
    }
  }
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'register_screen.dart';
import 'main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController emailField = TextEditingController();
  TextEditingController passwordField = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              
              // Replaced the fastfood Icon with your new logo image asset
              Image.asset(
                'assets/images/logo.jpg',
                height: 100,
              ),
              
              const SizedBox(height: 20),
              const Text("Welcome back", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text("Please enter your details to sign in.", style: TextStyle(color: Colors.grey)),
              
              const SizedBox(height: 40),
              const Text("Email"),
              const SizedBox(height: 8),
              TextFormField(
                controller: emailField,
                decoration: InputDecoration(
                  hintText: "student@bulsu.edu.ph",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Email is required";
                  }
                  
                  final bool isValid = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(value);
                  
                  if (!isValid) {
                    return "Please enter a valid email (e.g., student@email.com)";
                  }
                  
                  return null;
                },
              ),

              const SizedBox(height: 20),
              const Text("Password"),
              const SizedBox(height: 8),
              TextFormField(
                controller: passwordField,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "********",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Password is required";
                  return null;
                },
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      try {
                        var query = await FirebaseFirestore.instance
                            .collection('users')
                            .where('email', isEqualTo: emailField.text)
                            .where('password', isEqualTo: passwordField.text)
                            .get();

                        if (query.docs.isNotEmpty) {
                          String userDocId = query.docs.first.id;
                          if (mounted) {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainNavigation(uid: userDocId)));
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid email or password")));
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    }
                  },
                  child: const Text("Sign in", style: TextStyle(color: Colors.white)),
                ),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
                    },
                    child: const Text("Sign up", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
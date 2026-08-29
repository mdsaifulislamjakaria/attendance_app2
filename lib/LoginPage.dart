import 'package:flutter/material.dart';
import 'package:apps2/RegistrationPage.dart';
import 'package:apps2/TeacherHomePage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:apps2/StudentHomePage.dart';

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  bool isObscured=true;
  final TextEditingController emailController=TextEditingController();
  final TextEditingController passwordController=TextEditingController();

  @override
  void dispose(){
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text('LogIn Page'),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 80,
              width: 300,
              margin: EdgeInsets.all(6),
              padding: EdgeInsets.all(5),

              child: TextField(
                controller: emailController,
                obscureText: false,
                maxLength: 20,

                decoration: InputDecoration(
                  hintText: 'Email',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ),

            const SizedBox(height: 5),

            Container(
              height: 80,
              width: 300,
              margin: EdgeInsets.all(6),
              padding: EdgeInsets.all(5),

              child: TextField(
                controller: passwordController,
                obscureText: isObscured,
                maxLength: 20,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () async {
                      setState(() {
                        isObscured=!isObscured;
                      });
                    },

                    icon: Icon(
                      isObscured ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),

                ),
              ),
            ),

            const SizedBox(height: 5),

            ElevatedButton(
              onPressed: () async {
                if(emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                  try {
                    await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: Duration(seconds: 3),
                          backgroundColor: Colors.green,
                          content: Text('Log In Successfully'),
                        ),
                      );

                      User? currentuser=FirebaseAuth.instance.currentUser;

                      DocumentSnapshot UserDoc=await FirebaseFirestore.instance.collection('users').doc(currentuser!.uid).get();

                      String role=UserDoc['rule'];

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => role=='Student'? Studenthomepage():Teacherhomepage(),
                          ),
                        );
                    }
                  }
                  on FirebaseAuthException catch (e) {
                    if (e.code == 'user-not-found') {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: Duration(seconds: 3),
                          backgroundColor: Colors.red,
                          content: Text('Invalid User'),
                        ),
                      );
                    }
                    else if (e.code == 'wrong-password') {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 3),
                          content: Text('Wrong Password'),
                        ),
                      );
                    }
                    else{
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 3),
                          content: Text('Invalid Users'),
                        ),
                      );
                    }
                  }
                }
                else{
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: Duration(seconds: 3),
                      backgroundColor: Colors.red,
                      content: Text('Please fill both input box carefully'),
                    ),
                  );
                }
              },

              child: Text('LogIn'),
            ),

            const SizedBox(height: 5),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account?"),
                TextButton(
                  onPressed: (){
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Registrationpage(),
                      ),
                    );
                  },

                  child: Text('SignUp'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

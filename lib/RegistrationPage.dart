import 'package:apps2/LoginPage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Registrationpage extends StatefulWidget {
  const Registrationpage({super.key});

  @override
  State<Registrationpage> createState() => _RegistrationpageState();
}

class _RegistrationpageState extends State<Registrationpage> {
  bool isObscured1=true;
  bool isObscured2=true;

  final TextEditingController emailController=TextEditingController();
  final TextEditingController passwordController=TextEditingController();
  final TextEditingController confirmpasswordController=TextEditingController();
  final TextEditingController ruleController=TextEditingController();

  @override
  void dispose(){
    emailController.dispose();
    passwordController.dispose();
    confirmpasswordController.dispose();
    ruleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text('SignUp Page'),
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
                obscureText: isObscured1,
                maxLength: 20,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () async {
                      setState(() {
                        isObscured1 = !isObscured1;
                      });
                    },

                    icon: Icon(
                      isObscured1 ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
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
                controller: confirmpasswordController,
                obscureText: isObscured2,
                maxLength: 20,
                decoration: InputDecoration(
                  hintText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () async {
                      setState(() {
                        isObscured2 = !isObscured2;
                      });
                    },

                    icon: Icon(
                      isObscured2 ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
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
                controller: ruleController,
                obscureText: false,
                maxLength: 20,
                decoration: InputDecoration(
                  hintText: 'Write Teacher/Student'
                ),
              ),
            ),

            const SizedBox(height: 5),

            ElevatedButton(
              onPressed: () async {
                try {
                  if(emailController.text.isNotEmpty && passwordController.text.isNotEmpty &&
                      confirmpasswordController.text.isNotEmpty && ruleController.text.isNotEmpty) {
                    if(ruleController.text.trim()=='Teacher' || ruleController.text.trim()=='Student') {
                      if (passwordController.text ==
                          confirmpasswordController.text) {
                        UserCredential userId = await FirebaseAuth.instance
                            .createUserWithEmailAndPassword(
                          email: emailController.text.trim(),
                          password: passwordController.text.trim(),
                        );

                        String UserId = userId.user!.uid;

                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(
                            UserId)
                            .set({
                          'email': emailController.text.trim(),
                          'rule': ruleController.text.trim(),
                          'createdAt': Timestamp.now(),
                        });

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              duration: Duration(seconds: 3),
                              backgroundColor: Colors.green,
                              content: Text('Account Created Successfully'),
                            ),
                          );

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Loginpage(),
                            ),
                          );
                        }
                      }
                      else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              duration: Duration(seconds: 3),
                              backgroundColor: Colors.red,
                              content: Text('Password are not same'),
                          ),
                        );
                      }
                    }
                    else{
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            duration: Duration(seconds: 3),
                            backgroundColor: Colors.red,
                            content: Text('Please write Student/Teacher carefully')
                        ),
                      );
                    }
                  }
                  else{
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: Duration(seconds: 3),
                        backgroundColor: Colors.red,
                        content: Text('Please fill all input box carefully'),
                      ),
                    );
                  }
                }
                on FirebaseAuthException catch (e) {
                  String errorMessage = 'An unexpected error occurred';

                  if (e.code == 'weak-password') {
                    errorMessage = 'The password provided is too weak. (Minimum 6 characters needed)';
                  }
                  else if (e.code == 'email-already-in-use') {
                    errorMessage = 'An account already exists for that email.';
                  }
                  else if (e.code == 'invalid-email') {
                    errorMessage = 'The email address is not valid.';
                  }
                  else if (e.code == 'operation-not-allowed') {
                    errorMessage = 'Email/password accounts are not enabled in Firebase Console.';
                  }
                  else {
                    errorMessage = e.message ?? errorMessage;
                  }

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 3),
                        backgroundColor: Colors.red,
                        content: Text(errorMessage),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 3),
                        backgroundColor: Colors.red,
                        content: Text('Error: ${e.toString()}'),
                      ),
                    );
                  }
                }
              },

              child: Text('SignUp'),
            ),

            const SizedBox(height: 5),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have an account?'),
                TextButton(
                  onPressed: (){
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Loginpage(),
                      ),
                    );
                  },

                  child: Text('LogIn'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

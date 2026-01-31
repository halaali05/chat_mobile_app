import 'package:chat_mobile_app/screens/users_screen.dart';
import 'package:chat_mobile_app/screens/welcome_screen.dart';
import 'package:chat_mobile_app/widgets/my_button.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationScreen extends StatefulWidget {
  static const String screenRoute = 'registration_screen';
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  String email = '';
  String password = '';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Color.fromARGB(255, 79, 31, 155),
            size: 20,
          ),

          onPressed: () {
            Navigator.pushNamed(context, WelcomeScreen.screenRoute);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 180,
                  child: Image.asset('images/Message_Logo.png'),
                ),
                SizedBox(height: 50),
                TextField(
                  textAlign: TextAlign.center,
                  onChanged: (value) {
                    email = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 20,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: const Color.fromARGB(255, 58, 177, 183),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: const Color.fromARGB(255, 79, 31, 155),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  obscureText: true,
                  textAlign: TextAlign.center,
                  onChanged: (value) {
                    password = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 20,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: const Color.fromARGB(255, 58, 177, 183),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: const Color.fromARGB(255, 79, 31, 155),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                ),
                SizedBox(height: 10),

                // Loading Indicator
                isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Color.fromARGB(255, 79, 31, 155),
                        ),
                      )
                    : MyButton(
                        color: const Color.fromARGB(255, 79, 31, 155),
                        title: 'Register',
                        onPressed: () async {
                          // تحقق من الإدخال
                          if (email.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Please fill all fields')),
                            );
                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          try {
                            print('🔹 Starting registration...');

                            // 1. إنشاء حساب في Authentication
                            final newUser = await _auth
                                .createUserWithEmailAndPassword(
                                  email: email.trim(),
                                  password: password.trim(),
                                );

                            print('✅ Auth user created: ${newUser.user!.uid}');

                            // 2. حفظ في Firestore
                            await _firestore
                                .collection('users')
                                .doc(newUser.user!.uid)
                                .set({
                                  'uid': newUser.user!.uid,
                                  'email': email.trim(),
                                  'createdAt': FieldValue.serverTimestamp(),
                                });

                            print('✅ User saved to Firestore');

                            // 3. الانتقال للصفحة التالية
                            if (mounted) {
                              Navigator.pushReplacementNamed(
                                context,
                                UsersScreen.screenRoute,
                              );
                            }
                          } on FirebaseAuthException catch (e) {
                            print('❌ Auth Error: ${e.code} - ${e.message}');
                            String errorMessage = 'Registration failed';

                            switch (e.code) {
                              case 'email-already-in-use':
                                errorMessage = 'Email already registered';
                                break;
                              case 'weak-password':
                                errorMessage =
                                    'Password too weak (min 6 characters)';
                                break;
                              case 'invalid-email':
                                errorMessage = 'Invalid email format';
                                break;
                              case 'network-request-failed':
                                errorMessage = 'No internet connection';
                                break;
                              case 'operation-not-allowed':
                                errorMessage =
                                    'Email/password sign-in is disabled';
                                break;
                            }

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(errorMessage)),
                              );
                            }
                          } catch (e) {
                            print('❌ General Error: $e');
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: ${e.toString()}'),
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

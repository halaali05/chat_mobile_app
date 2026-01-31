//import 'package:chat_mobile_app/screens/chat_screen.dart';
import 'package:chat_mobile_app/screens/registration_screen.dart';
import 'package:chat_mobile_app/screens/signin_screen.dart';
import 'package:chat_mobile_app/screens/users_screen.dart';
import 'package:chat_mobile_app/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
//import 'screens/welcome_screen.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MessageMe app',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const WelcomeScreen(),
      //initialRoute: WelcomeScreen.screenRoute,
      routes: {
        WelcomeScreen.screenRoute: (context) => const WelcomeScreen(),
        SigninScreen.screenRoute: (context) => const SigninScreen(),
        RegistrationScreen.screenRoute: (context) => const RegistrationScreen(),
        //ChatScreen.screenRoute: (context) => ChatScreen(),
        UsersScreen.screenRoute: (context) => UsersScreen(),
      },
    );
  }
}

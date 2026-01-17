import 'package:flutter/material.dart';
import 'config/paleta_colores.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/Login/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  //Inicializacion de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashFlow',
      home: const LoginScreen(),
    );
  }
}


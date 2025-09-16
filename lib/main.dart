import 'package:flutter/material.dart';
import 'package:sol_car/view/sign_in.dart';
import 'package:toastification/toastification.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
    return const ToastificationWrapper(
      child: MaterialApp(
        title: 'SOL & CAR',
        debugShowCheckedModeBanner: false,
        home: SignIn(),
      ),
    );
  }
}

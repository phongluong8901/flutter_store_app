import 'dart:io';

import 'package:app_web/views/main_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: kIsWeb || Platform.isAndroid
        ? FirebaseOptions(
            apiKey: "AIzaSyD2-OaCAMqDM0gUVEcY296rPizsslWXLys",
            appId: "1:700030374972:web:eaaa41cbe73026b151df39",
            messagingSenderId: "700030374972",
            projectId: "store-app-31f62",
            storageBucket: "store-app-31f62.firebasestorage.app",
          )
        : null,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: MainScreen(),
      builder: EasyLoading.init(),
    );
  }
}

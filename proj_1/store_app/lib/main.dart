import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:store_app/controllers/category_controller.dart';
import 'package:store_app/views/screens/authentication_screens/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:store_app/views/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // Nếu chạy trên Web, Firebase.initializeApp() không cần tham số options
    // nếu bạn đã cài đặt firebase-tools và chạy lệnh firebase configure.
    // Hoặc bạn có thể truyền options vào đây nếu muốn.
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyCuVYR4QGQXJor7d6Ywij2ER3biZw9n5Vg',
        appId:
            '1:700030374972:web:your_web_app_id', // Cần lấy đúng ID web từ Firebase Console
        messagingSenderId: '700030374972',
        projectId: 'store-app-31f62',
        storageBucket: 'store-app-31f62.firebasestorage.app',
      ),
    );
  } else if (Platform.isAndroid) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyCuVYR4QGQXJor7d6Ywij2ER3biZw9n5Vg',
        appId: '1:700030374972:android:bff99f5a5e748ad351df39',
        messagingSenderId: '700030374972',
        projectId: 'store-app-31f62',
        storageBucket: 'store-app-31f62.firebasestorage.app',
      ),
    );
  } else {
    // Dành cho iOS hoặc các nền tảng khác
    await Firebase.initializeApp();
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // home: MainScreen(),
      home: LoginScreen(),
      initialBinding: BindingsBuilder(() {
        Get.put<CategoryController>(CategoryController());
      }),
    );
  }
}

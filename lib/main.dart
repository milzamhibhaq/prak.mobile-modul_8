import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home.dart';
import 'tujuan.dart';

// Tambahkan HttpOverrides untuk bypass masalah SSL
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  // pasang HttpOverrides global
  HttpOverrides.global = MyHttpOverrides();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0081c9)),
        useMaterial3: true,
      ),
      initialRoute: '/', // rute awal aplikasi
      routes: {
        Tujuan.routeName: (context) => const Tujuan(),
        '/': (context) => const Home(),
      },
    );
  }
}

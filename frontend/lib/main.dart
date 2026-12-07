import 'package:flutter/material.dart';

// splash screen
import "./screens/splash_screen.dart";

// core
import "./core/ScrollView.dart";

void main() {
  runApp(
    MaterialApp(
      title: "Watt-A-Tracker",
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF282828),
      ),
      home: const SplashScreen(),
    ),
  );
}

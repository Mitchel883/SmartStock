import 'package:flutter/material.dart';
import 'package:flutter_example_app/screens/login_screen.dart';
import 'package:flutter_example_app/theme/app_theme.dart';

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartStock',
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_example_app/screens/home_screen.dart';

class ExampleApp extends StatelessWidget {
  // Constructor de la clase
  const ExampleApp({super.key});

  @override
  // Método build que construye el widget
  Widget build(BuildContext context) {
    // MaterialApp es el widget que envuelve la aplicación
    return MaterialApp(
      title: "Example App",
      debugShowCheckedModeBanner: false,
      // ThemeData es el widget que define el tema de la aplicación
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const HomeScreen(),
    );
  }
}

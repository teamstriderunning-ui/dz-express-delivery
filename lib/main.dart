import 'package:flutter/material.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const DzExpressApp());
}

class DzExpressApp extends StatelessWidget {
  const DzExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DZ Express Delivery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

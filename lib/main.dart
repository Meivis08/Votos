import 'package:flutter/material.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/login_screen.dart';

void main() {
  runApp(const VoteMvpApp());
}

class VoteMvpApp extends StatelessWidget {
  const VoteMvpApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro y Conteo Referencial',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const LoginScreen(),
    );
  }
}

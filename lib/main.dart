import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/editor_provider.dart';
import 'theme/lumina_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EditorProvider()),
      ],
      child: const LuminaApp(),
    ),
  );
}

class LuminaApp extends StatelessWidget {
  const LuminaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumina Editor',
      debugShowCheckedModeBanner: false,
      theme: LuminaTheme.theme,
      home: const SplashScreen(),
    );
  }
}

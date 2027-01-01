import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const ProviderScope(child: HotdbuyDriverApp()));
}

class HotdbuyDriverApp extends StatelessWidget {
  const HotdbuyDriverApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotdbuy Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashScreen(),
      locale: const Locale('fa', 'IR'),
    );
  }
}

import 'package:flutter/material.dart';

import 'section/Login.dart';

class AppOpening extends StatefulWidget {
  const AppOpening({super.key});

  @override
  State<AppOpening> createState() => _AppOpeningState();
}

class _AppOpeningState extends State<AppOpening> {
  int _screen = 0;

  @override
  void initState() {
    super.initState();
    _advance();
  }

  Future<void> _advance() async {
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() => _screen = 1);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: const LoginScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 550),
          child: Image.asset(
            _screen == 0
                ? 'assets/login/buka_app_1.png'
                : 'assets/login/buka_app_2.png',
            key: ValueKey(_screen),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.fill,
          ),
        ),
      );
}

//

void main() {
  runApp(const TelUParkirApp());
}

class TelUParkirApp extends StatelessWidget {
  const TelUParkirApp({super.key});

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFFB7192B);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tel-U Parkir',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF8F7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: maroon,
          primary: maroon,
          surface: const Color(0xFFFAF8F7),
        ),
        fontFamily: 'Roboto',
      ),
      home: const AppOpening(),
    );
  }
}

class SimplePage extends StatelessWidget {
  final String title;
  final IconData icon;

  const SimplePage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 54, color: const Color(0xFFB7192B)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Halaman ini dapat dikembangkan selanjutnya.',
            style: TextStyle(color: Color(0xFF766866)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'pages/landing_page.dart';

void main() {
  runApp(const AutifyWebApp());
}

/// Root application widget.
class AutifyWebApp extends StatelessWidget {
  const AutifyWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Autify — Analisi Dati per Autismo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'InterLocal',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff87d8cf),
          brightness: Brightness.dark,
        ),
      ),
      home: const LandingPage(),
    );
  }
}

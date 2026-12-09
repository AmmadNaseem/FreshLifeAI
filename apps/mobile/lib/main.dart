import 'package:flutter/material.dart';

import 'screens/produce_screen.dart';

void main() => runApp(const FreshLifeApp());

class FreshLifeApp extends StatelessWidget {
  const FreshLifeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FreshLife AI',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff21563f)),
      scaffoldBackgroundColor: const Color(0xfff7f8f2),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xfff7f8f2)),
      cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
    ),
    home: const ProduceScreen(),
  );
}

import 'package:flutter/material.dart';
import 'screens/map_screen.dart';

void main() {
  runApp(const PoiMapApp());
}

class PoiMapApp extends StatelessWidget {
  const PoiMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapScreen(),
    );
  }
}
import 'package:flutter/material.dart';

void main() {
  runApp(const InventariosApp());
}

class InventariosApp extends StatelessWidget {
  const InventariosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventarios',
      home: Scaffold(
        appBar: AppBar(title: const Text('Inventarios')),
        body: const Center(child: Text('Inventarios')),
      ),
    );
  }
}

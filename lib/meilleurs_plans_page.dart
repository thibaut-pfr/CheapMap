import 'package:flutter/material.dart';

class MeilleursPlansPage extends StatelessWidget {
  const MeilleursPlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meilleurs Plans'),
        backgroundColor: Colors.deepOrange,
      ),
      body: const Center(
        child: Text(
          'Voici les meilleurs plans !',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

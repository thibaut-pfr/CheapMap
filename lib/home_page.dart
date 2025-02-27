import 'package:flutter/material.dart';
import 'navigation_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Page")),
      // Adding the hamburger menu drawer
      drawer: const NavigationDrawers(),
      body: Center(
        child: const Text("Welcome to the Home Page"),
      ),
    );
  }
}
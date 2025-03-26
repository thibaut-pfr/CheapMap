import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'home_page.dart';
import 'map.dart';
import 'third_page.dart'; // Connexion
import 'register_file.dart'; // Inscription
import 'login_page.dart'; // Nouvelle page de connexion avec 3 boutons
import 'meilleurs_plans_page.dart'; // Nouvelle page Meilleur Plan

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Initialisation avant Firebase
  await Firebase.initializeApp(); // 🔥 Initialisation Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
      ),
      home: const MainScreen(), // Page principale
    );
  }
}

class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Index de la tab sélectionnée

  final List<Widget> _pages = [
    const HomePage(),  // Accueil
    const SecondPage(),   // Carte
    const LoginPage(), // Page de connexion avec 3 boutons
    const MeilleursPlansPage(), // Page Meilleur Plan
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index; // Mise à jour de l'index sélectionné
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex], // Affichage de la page active
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.pink, // Couleur sélectionnée
        unselectedItemColor: Colors.grey, // Couleur non sélectionnée
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            label: 'Login',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Best Plan',
          ),
        ],
      ),
    );
  }
}
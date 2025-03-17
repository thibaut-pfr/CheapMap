import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'home_page.dart';
import 'map.dart'; // Assurez-vous que le fichier "map.dart" définit bien une classe "MapPage"
import 'third_page.dart'; // Connexion
import 'register_file.dart'; // Inscription
import 'meilleurs_plans_page.dart';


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
      home: const MainScreen(), // Home page screen
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Index de la tab sélectionnée

  // 🔥 Assurez-vous que ces classes existent bien dans leurs fichiers respectifs
  final List<Widget> _pages = [
    const HomePage(),
    const SecondPage(),
    const ThirdPage(),
    const MeilleursPlansPage(),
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
            icon: Icon(Icons.local_offer), // Icon for "Meilleurs Plans"
            label: 'Meilleurs Plans',
          ),
        ],
      ),
    );
  }
}

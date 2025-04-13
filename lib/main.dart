import 'package:cheap_map/register_file.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'home_page.dart';
import 'map.dart';
import 'login_page.dart';
import 'meilleurs_plans_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CheapMap',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  String? _selectedBarName;

  // List of app pages
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _initPages();
  }

  void _initPages() {
    _pages = [
      // Home Page
      HomePage(
        onNavigateToMap: () => setState(() => _currentIndex = 1),
        onNavigateToPlans: () => setState(() => _currentIndex = 2),
        onNavigateToBarDetails: (barName) {
          setState(() {
            _selectedBarName = barName;
            _currentIndex = 1; // Switch to map page
          });
        },
      ),
      
      // Map Page with selected bar name support
      CustomMap(initialBarName: _selectedBarName),
      
      // Meilleurs Plans Page with navigation callback
      MeilleursPlansPage(
        onNavigateToMap: (barName) {
          setState(() {
            _selectedBarName = barName;
            _currentIndex = 1;
          });
        },
      ),
      
      // Login/Account Page
      LoginPage(),
    ];
  }

  // When page changes, clear the selected bar if going to map normally
  void _onPageChanged(int index) {
    // Only clear selected bar if navigating to the map page directly
    // This preserves the selected bar when navigating from HomePage
    if (index == 1 && _currentIndex != 1) {
      setState(() {
        _selectedBarName = null;
      });
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // When _selectedBarName changes, we need to update the Map page
    if (_selectedBarName != null && _currentIndex == 1) {
      _pages[1] = CustomMap(initialBarName: _selectedBarName);
    }
    
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onPageChanged,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Meilleurs Plans',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Compte',
          ),
        ],
      ),
    );
  }
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'home_page.dart';
import 'map.dart';
import 'login_page.dart';
import 'meilleurs_plans_page.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notifications_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await dotenv.load();

  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // 🔥 Enregistrement du token FCM
  final user = FirebaseAuth.instance.currentUser;
  final token = await messaging.getToken();
  if (user != null && token != null) {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({'fcmToken': token}, SetOptions(merge: true));
  }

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
    monitorPromotions(); // Appel de la fonction pour surveiller les promotions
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

  // Fonction qui surveille les promotions ajoutées
  void monitorPromotions() {
    FirebaseFirestore.instance.collection('promotions').snapshots().listen((snapshot) async {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final promotion = change.doc.data();
          final barId = promotion?['barId'];

          // Récupérer les utilisateurs qui suivent ce bar
          final followsSnapshot = await FirebaseFirestore.instance
              .collection('follows')
              .where(barId, isEqualTo: true)
              .get();

          final tokens = followsSnapshot.docs
              .map((doc) => doc.data()['fcmToken'] as String?)
              .where((token) => token != null)
              .cast<String>()
              .toList();

          // Envoyer une notification si des tokens sont trouvés
          if (tokens.isNotEmpty) {
            await sendNotification(
              'Nouvelle promotion !',
              'Une nouvelle promotion est disponible pour ${promotion?['barName']}.',
              tokens,
            );
          }
        }
      }
    });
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

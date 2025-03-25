import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'main.dart';
import 'login_page.dart';

class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  static const String mapboxAccessToken = 'pk.eyJ1IjoiZ3JvdXBlMTQiLCJhIjoiY203a2l1eWtwMDE1ejJrcjFoYTE1cHpkaCJ9.0-pcBMgJT0098Y3RsH631Q';

  MapboxMap? mapboxMap;
  int _selectedIndex = 1; // L'index pour la page "Carte"

  @override
  Widget build(BuildContext context) {
    MapboxOptions.setAccessToken(mapboxAccessToken);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte'),
        backgroundColor: Color(0xFF673AB7),
      ),
      body: Stack(
        children: [
          MapWidget(
            onMapCreated: _onMapCreated,
          ),
          // Vous pouvez ajouter d'autres widgets superposés à la carte ici
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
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
            icon: Icon(Icons.account_circle),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _onMapCreated(MapboxMap map) {
    setState(() {
      mapboxMap = map;
    });

    // Centrer correctement la carte sur LLN
    mapboxMap?.setCamera(CameraOptions(
      center: Point(coordinates: Position(4.6118, 50.6666)), // Longitude, Latitude
      zoom: 14, // Zoom plus proche
      bearing: 0,
      pitch: 0,
    ));

    // Appliquer les paramètres de gestes
    mapboxMap?.gestures.updateSettings(GesturesSettings(
      scrollEnabled: true,
      pinchToZoomEnabled: true,
      rotateEnabled: true,
      pitchEnabled: true,
      doubleTapToZoomInEnabled: true,
      doubleTouchToZoomOutEnabled: false,
      quickZoomEnabled: true,
    ));
  }

  // Gestion des événements du BottomNavigationBar
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Ajouter des actions pour chaque option du menu si nécessaire
    if (index == 0) {
      // Naviguer vers la page d'accueil, par exemple
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else if (index == 2) {
      // Naviguer vers le profil ou la page de connexion
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }
}

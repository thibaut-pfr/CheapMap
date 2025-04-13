import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Importation de FirebaseAuth
import 'home_page.dart';
import 'map.dart'; // Page de la carte
import 'third_page.dart'; // Connexion avec email
import 'main.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  // Méthode de connexion avec Google
  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      _navigateToMainScreen(context);
    } catch (e) {
      print('Erreur Google : $e');
    }
  }

  // Méthode de connexion avec Facebook
  Future<void> _signInWithFacebook(BuildContext context) async {
    try {
      final result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        _navigateToMainScreen(context);
      } else {
        print('Erreur Facebook : ${result.message}');
      }
    } catch (e) {
      print('Erreur Facebook : $e');
    }
  }

  // Afficher une bulle de notification en haut à droite
  void _showBubblePopup(BuildContext context) {
    OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 120, // Position en haut
        right: 20, // Aligné à droite
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5),
              ],
            ),
            child: const Text(
              'Bienvenue ! 🎉',
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(overlayEntry);

    // Retirer la bulle après 3 secondes
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  // Redirection vers l'écran principal avec le menu visible
  void _navigateToMainScreen(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen(initialIndex: 1)),
    ).then((_) {
      // S'assurer que le popup s'affiche après la navigation
      Future.delayed(const Duration(milliseconds: 500), () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showBubblePopup(context);
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Vérification de l'état de l'utilisateur
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Se connecter'),
        backgroundColor: Color(0xFF673AB7),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Affichage de l'email de l'utilisateur si connecté
              if (user != null)
                Text(
                  'Connecté en tant que : ${user.email}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              if (user==null)
                Text(
                  'Connecté en tant que : pas connecté',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              const SizedBox(height: 30),
              const Text(
                'Se connecter',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Bouton Google
              ElevatedButton.icon(
                onPressed: () => _signInWithGoogle(context),
                icon: Image.asset('assets/google.png', height: 30),
                label: const Text('Se connecter avec Google'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  elevation: 3,
                ),
              ),
              const SizedBox(height: 20),
              // Bouton Facebook
              ElevatedButton.icon(
                onPressed: () => _signInWithFacebook(context),
                icon: Image.asset('assets/facebook.png', height: 30),
                label: const Text('Se connecter avec Facebook'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  elevation: 3,
                ),
              ),
              const SizedBox(height: 20),
              // Bouton Email
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ThirdPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white60,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  elevation: 3,
                ),
                child: const Text('Se connecter avec Email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

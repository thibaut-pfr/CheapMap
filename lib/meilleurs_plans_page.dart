import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

class MeilleursPlansPage extends StatefulWidget {
  const MeilleursPlansPage({super.key});

  @override
  _MeilleursPlansPageState createState() => _MeilleursPlansPageState();
}

class _MeilleursPlansPageState extends State<MeilleursPlansPage> with SingleTickerProviderStateMixin {
  final List<String> bars = const [
    'Dude',
    'Good News',
    'Beer bar',
    'Brasse-temps',
    'Ginette',
  ];

  final List<String> prices = const [
    '€ - Bières dès 4€',
    '€€ - Cocktails dès 8€',
    '€ - Pintes dès 5€',
    '€€ - Spécialités dès 7€',
    '€€€ - Sélection premium dès 10€',
  ];

  final Map<String, int> likes = {};
  final Map<String, int> dislikes = {};

  double _opacity = 0.0;
  User? _user; // Variable pour stocker l'utilisateur connecté

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser; // Vérification de l'utilisateur connecté
    for (var bar in bars) {
      likes[bar] = 0;
      dislikes[bar] = 0;
    }
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _opacity = 1.0;
      });
      // Charger les likes et dislikes depuis Firestore
      _loadLikesAndDislikes();
    });
  }

  Future<void> _loadLikesAndDislikes() async {
    for (var bar in bars) {
      var barDoc = await FirebaseFirestore.instance.collection('bars').doc(bar).get();
      var barData = barDoc.data();

      // Chargement des likes et dislikes totaux
      setState(() {
        likes[bar] = barData?['like'] ?? 0;
        dislikes[bar] = barData?['dislike'] ?? 0;
      });
    }
  }

  Future<void> _incrementLike(String bar) async {
    // Vérification si l'utilisateur est bien connecté à chaque appel
    _user = FirebaseAuth.instance.currentUser;
    if (_user == null) {
      _showLoginDialog(); // Afficher la fenêtre de connexion si l'utilisateur n'est pas connecté
      return;
    }

    // Vérification si l'utilisateur a déjà liké ou disliké ce bar
    final userDoc = await FirebaseFirestore.instance
        .collection('bars')
        .doc(bar)
        .collection('interactions')
        .doc(_user!.uid)
        .get();

    if (userDoc.exists) {
      // Si l'utilisateur a déjà interagi avec ce bar
      _showMessageDialog('Vous avez déjà liké ou disliké ce bar');
    } else {
      // Mise à jour du nombre de likes dans le document de ce bar
      await FirebaseFirestore.instance.collection('bars').doc(bar).update({
        'like': FieldValue.increment(1), // Incrémente le nombre de likes
      });

      // Enregistrement de l'interaction de l'utilisateur
      await FirebaseFirestore.instance
          .collection('bars')
          .doc(bar)
          .collection('interactions')
          .doc(_user!.uid)
          .set({'like': true, 'dislike': false}); // L'utilisateur a liké

      setState(() {
        likes[bar] = (likes[bar] ?? 0) + 1;
      });
    }
  }

  Future<void> _incrementDislike(String bar) async {
    // Vérification si l'utilisateur est bien connecté à chaque appel
    _user = FirebaseAuth.instance.currentUser;
    if (_user == null) {
      _showLoginDialog(); // Afficher la fenêtre de connexion si l'utilisateur n'est pas connecté
      return;
    }

    // Vérification si l'utilisateur a déjà liké ou disliké ce bar
    final userDoc = await FirebaseFirestore.instance
        .collection('bars')
        .doc(bar)
        .collection('interactions')
        .doc(_user!.uid)
        .get();

    if (userDoc.exists) {
      // Si l'utilisateur a déjà interagi avec ce bar
      _showMessageDialog('Vous avez déjà liké ou disliké ce bar');
    } else {
      // Mise à jour du nombre de dislikes dans le document de ce bar
      await FirebaseFirestore.instance.collection('bars').doc(bar).update({
        'dislike': FieldValue.increment(1), // Incrémente le nombre de dislikes
      });

      // Enregistrement de l'interaction de l'utilisateur
      await FirebaseFirestore.instance
          .collection('bars')
          .doc(bar)
          .collection('interactions')
          .doc(_user!.uid)
          .set({'like': false, 'dislike': true}); // L'utilisateur a disliké

      setState(() {
        dislikes[bar] = (dislikes[bar] ?? 0) + 1;
      });
    }
  }

  // Affichage de la boîte de dialogue pour se connecter
  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Veuillez vous connecter'),
        content: const Text('Vous devez être connecté pour liker ou disliker un bar.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Vous pouvez ici rediriger l'utilisateur vers la page de connexion
            },
            child: const Text('Se connecter'),
          ),
        ],
      ),
    );
  }

  // Affichage de la boîte de dialogue d'erreur
  void _showMessageDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erreur'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B1F3A), Color(0xFF4A3F75), Color(0xFF2E2E2E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Meilleurs Bars',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.0,
                      shadows: [
                        Shadow(color: Colors.black54, offset: Offset(2, 2), blurRadius: 4)
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: AnimatedOpacity(
                    opacity: _opacity,
                    duration: const Duration(seconds: 1),
                    child: ListView.builder(
                      itemCount: bars.length,
                      itemBuilder: (context, index) {
                        return Card(
                          color: Colors.white.withOpacity(0.9),
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 12,
                          shadowColor: Colors.black54,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  bars[index],
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  prices[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.thumb_up, color: Colors.green),
                                      onPressed: () => _incrementLike(bars[index]),
                                    ),
                                    Text(
                                      '${likes[bars[index]]}',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 15),
                                    IconButton(
                                      icon: Icon(Icons.thumb_down, color: Colors.red),
                                      onPressed: () => _incrementDislike(bars[index]),
                                    ),
                                    Text(
                                      '${dislikes[bars[index]]}',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                // Affichage des compteurs totaux de likes et dislikes sous les boutons
                                const SizedBox(height: 10),
                                Text(
                                  'Total Likes: ${likes[bars[index]]} | Total Dislikes: ${dislikes[bars[index]]}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
    'Ginette'
  ];

  final List<String> prices = const [
    '€ - Bières dès 4€',
    '€€ - Cocktails dès 8€',
    '€ - Pintes dès 5€',
    '€€ - Spécialités dès 7€',
    '€€€ - Sélection premium dès 10€'
  ];

  final Map<String, int> likes = {};
  final Map<String, int> dislikes = {};

  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    for (var bar in bars) {
      likes[bar] = 0;
      dislikes[bar] = 0;
    }
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _opacity = 1.0;
      });
    });
  }

  void _incrementLike(String bar) {
    setState(() {
      likes[bar] = (likes[bar] ?? 0) + 1;
    });
  }

  void _incrementDislike(String bar) {
    setState(() {
      dislikes[bar] = (dislikes[bar] ?? 0) + 1;
    });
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

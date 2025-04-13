import 'package:flutter/material.dart';
import 'dart:ui';

class MeilleursPlansPage extends StatefulWidget {
  // Add the navigation callback parameter
  final Function(String barName)? onNavigateToMap;
  
  const MeilleursPlansPage({
    super.key,
    this.onNavigateToMap
  });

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
      appBar: AppBar(
        title: const Text('Meilleurs Plans'),
        backgroundColor: Colors.deepPurple.shade700,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade700.withOpacity(0.8),
              Colors.deepPurple.shade900.withOpacity(0.9),
            ],
          ),
        ),
        child: AnimatedOpacity(
          opacity: _opacity,
          duration: const Duration(milliseconds: 800),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: bars.length,
            itemBuilder: (context, index) {
              final bar = bars[index];
              
              return Card(
                color: Colors.white.withOpacity(0.9),
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 12,
                shadowColor: Colors.black54,
                // Add InkWell for tap detection
                child: InkWell(
                  // When tapped, navigate to map with this bar
                  onTap: () {
                    if (widget.onNavigateToMap != null) {
                      widget.onNavigateToMap!(bar);
                    }
                  },
                  // Your existing card content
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
                        // Add a subtle indicator that this is tappable
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'Voir sur la carte',
                              style: TextStyle(
                                color: Colors.deepPurple.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.map,
                              color: Colors.deepPurple.shade700,
                              size: 14,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

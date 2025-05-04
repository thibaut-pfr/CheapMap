import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

final logger = Logger();

class MeilleursPlansPage extends StatefulWidget {
  // Navigation callback parameter
  final Function(String barName)? onNavigateToMap;
  
  const MeilleursPlansPage({
    super.key,
    this.onNavigateToMap
  });

  @override
  _MeilleursPlansPageState createState() => _MeilleursPlansPageState();
}

class _MeilleursPlansPageState extends State<MeilleursPlansPage> with SingleTickerProviderStateMixin {
  // Animation control
  double _opacity = 0.0;
  bool _isLoading = true;
  
  // Data storage
  List<Map<String, dynamic>> _allPromotions = [];
  List<Map<String, dynamic>> _filteredPromotions = [];
  
  // Filter states
  String _selectedCategory = "Tous";
  String _sortBy = "Popularité"; // Other options: "Récent", "Nom A-Z"

  // Category options
  final List<String> _categories = ["Tous", "Bar", "Restaurant"];
  final List<String> _sortOptions = ["Popularité", "Récent", "Nom A-Z"];
  
  // Map of shop IDs to types (bar or restaurant)
  final Map<String, String> _shopIdToType = {
    'dude_id': 'Bar',
    'goodnews_id': 'Bar',
    'beerbar_id': 'Bar',
    'brasstemps_id': 'Bar',
    'ginette_id': 'Bar',
    'delices_id': 'Restaurant',
  };
  
  // Map shop IDs to names (from map.dart)
  final Map<String, String> _shopIdToName = {
    'dude_id': 'Dude',
    'goodnews_id': 'Good News',
    'beerbar_id': 'Beer Bar',
    'brasstemps_id': 'Brasse Temps',
    'ginette_id': 'Ginette',
    'delices_id': 'Delices',
  };
  
  // Map of bar names to their images and colors
  final Map<String, Map<String, dynamic>> _barDetails = {
    'Dude': {
      'image': 'assets/image/dude.jpg',
      'color': Color(0xFFFF5252),
    },
    'Good News': {
      'image': 'assets/image/good_news.jpg',
      'color': Color(0xFF66BB6A),
    },
    'Beer Bar': {
      'image': 'assets/image/beer_bar.jpg',
      'color': Color(0xFF42A5F5),
    },
    'Brasse Temps': {
      'image': 'assets/image/brasse_temps.jpg',
      'color': Color(0xFFFFB300),
    },
    'Ginette': {
      'image': 'assets/image/ginette.jpg',
      'color': Color(0xFFAB47BC),
    },
    'Delices': {
      'image': 'assets/image/delices.jpg',
      'color': Color(0xFF9C27B0),
    },
  };

  @override
  void initState() {
    super.initState();
    
    // Fetch data from Firebase
    _fetchAllPromotions();
    
    // Animation
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _opacity = 1.0;
      });
    });
  }

  // Fetch all promotions from Firebase
  Future<void> _fetchAllPromotions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get all promotions from Firebase
      final promotionsSnapshot = await FirebaseFirestore.instance
          .collection('promotions')
          .get();
      
      // Process promotions
      final List<Map<String, dynamic>> allPromotions = [];
      
      for (var doc in promotionsSnapshot.docs) {
        final data = doc.data();
        final shopId = data['id_shop'] as String?;
        
        // Skip if no shopId or can't map to a name
        if (shopId == null || !_shopIdToName.containsKey(shopId)) {
          continue;
        }
        
        // Get establishment details
        final shopName = _shopIdToName[shopId]!;
        final shopType = _shopIdToType[shopId] ?? 'Unknown';
        
        // Get promotion details
        final likes = data['like'] as int? ?? 0;
        final dislikes = data['dislike'] as int? ?? 0;
        final title = data['title'] as String? ?? 'No Title';
        final description = data['description'] as String? ?? 'No Description';
        final createdAt = data['createdAt'] as Timestamp? ?? Timestamp.now();
        
        // Calculate a ratio (avoid division by zero)
        // Higher ratio = better promotion
        double ratio;
        if (likes + dislikes == 0) {
          ratio = 0; // No votes yet
        } else if (dislikes == 0) {
          ratio = likes * 2.0; // All likes, no dislikes (extra boost)
        } else {
          ratio = likes / (likes + dislikes);
        }
        
        // Get bar image and color from our mapping
        final barImage = _barDetails[shopName]?['image'] as String? ?? 'assets/image/default_bar.jpg';
        final barColor = _barDetails[shopName]?['color'] as Color? ?? Color(0xFF9E9E9E);
        
        allPromotions.add({
          'name': shopName, 
          'upvotes': likes,
          'downvotes': dislikes,
          'ratio': ratio,
          'title': title,
          'description': description,
          'image': barImage,
          'color': barColor,
          'promotionId': doc.id,
          'shopType': shopType,
          'createdAt': createdAt,
        });
      }
      
      // Default sort by ratio (popularity)
      allPromotions.sort((a, b) => (b['ratio'] as double).compareTo(a['ratio'] as double));
      
      // Update state
      setState(() {
        _allPromotions = allPromotions;
        _filteredPromotions = List.from(allPromotions);
        _isLoading = false;
      });
      
    } catch (e) {
      logger.e('Error fetching promotions: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Apply filters and sort to promotions
  void _applyFilters() {
    setState(() {
      // Filter by category
      if (_selectedCategory == "Tous") {
        _filteredPromotions = List.from(_allPromotions);
      } else {
        _filteredPromotions = _allPromotions
            .where((promo) => promo['shopType'] == _selectedCategory)
            .toList();
      }
      
      // Apply sorting
      switch (_sortBy) {
        case "Popularité":
          _filteredPromotions.sort((a, b) => (b['ratio'] as double).compareTo(a['ratio'] as double));
          break;
        case "Récent":
          _filteredPromotions.sort((a, b) => (b['createdAt'] as Timestamp).compareTo(a['createdAt'] as Timestamp));
          break;
        case "Nom A-Z":
          _filteredPromotions.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
          break;
      }
    });
  }

  void _navigateToBarOnMap(String barName) {
    if (widget.onNavigateToMap != null) {
      widget.onNavigateToMap!(barName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        child: SafeArea(
          child: Column(
            children: [
              // Header with title and filters
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title section
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'Meilleurs Plans',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          onPressed: _fetchAllPromotions,
                        )
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Filter section
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // Category filter
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              icon: const Icon(Icons.filter_list, color: Colors.white, size: 16),
                              underline: Container(),
                              dropdownColor: Colors.deepPurple.shade800,
                              style: const TextStyle(color: Colors.white),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _selectedCategory = newValue;
                                  });
                                  _applyFilters();
                                }
                              },
                              items: _categories
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                          
                          const SizedBox(width: 10),
                          
                          // Sorting filter
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: DropdownButton<String>(
                              value: _sortBy,
                              icon: const Icon(Icons.sort, color: Colors.white, size: 16),
                              underline: Container(),
                              dropdownColor: Colors.deepPurple.shade800,
                              style: const TextStyle(color: Colors.white),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _sortBy = newValue;
                                  });
                                  _applyFilters();
                                }
                              },
                              items: _sortOptions
                                  .map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                          
                          const SizedBox(width: 10),
                          
                          // Results count
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_filteredPromotions.length} résultats',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Results list - Using built-in Flutter animations
              Expanded(
                child: AnimatedOpacity(
                  opacity: _opacity,
                  duration: const Duration(milliseconds: 800),
                  child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : _filteredPromotions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.sentiment_dissatisfied, color: Colors.white70, size: 60),
                              const SizedBox(height: 16),
                              const Text(
                                'Aucune promotion disponible',
                                style: TextStyle(fontSize: 18, color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: _fetchAllPromotions,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.deepPurple,
                                ),
                                child: const Text('Actualiser'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          itemCount: _filteredPromotions.length,
                          itemBuilder: (context, index) {
                            final promo = _filteredPromotions[index];
                            return AnimatedOpacity(
                              duration: Duration(milliseconds: 500),
                              opacity: _opacity,
                              curve: Curves.easeInOut,
                              child: Container(
                                margin: EdgeInsets.only(
                                  top: 8.0,
                                  bottom: 8.0,
                                ),
                                child: _buildPromotionCard(promo, index),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromotionCard(Map<String, dynamic> promo, int index) {
    // Calculate badge content based on ranking
    String? badgeText;
    Color? badgeColor;
    
    if (index == 0 && _sortBy == "Popularité") {
      badgeText = "🏆 TOP 1";
      badgeColor = Colors.amber;
    } else if (index <= 2 && _sortBy == "Popularité") {
      badgeText = "🏅 TOP ${index+1}";
      badgeColor = Colors.amber.shade200;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 8,
        shadowColor: Colors.black38,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: () => _navigateToBarOnMap(promo['name']),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image with overlay
              Stack(
                children: [
                  // Image
                  SizedBox(
                    height: 140,
                    child: Hero(
                      tag: 'promo_${promo['promotionId']}',
                      child: Image.asset(
                        promo['image'],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  
                  // Gradient overlay
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  
                  // Shop name
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Row(
                      children: [
                        Text(
                          promo['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Colors.black, blurRadius: 3)],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          promo['shopType'] == 'Bar' ? Icons.sports_bar : Icons.restaurant,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                  
                  // Likes/Dislikes
                  Positioned(
                    bottom: 10,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.thumb_up, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            promo['upvotes'].toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.thumb_down, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            promo['downvotes'].toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Promotion title
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: promo['color'].withOpacity(0.8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        promo['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  // Badge for top rankings
                  if (badgeText != null)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badgeText,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              
              // Promotion details
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    Text(
                      promo['description'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                        height: 1.4,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Action row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Shop type badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: promo['shopType'] == 'Bar' 
                                ? Colors.amber.withOpacity(0.2) 
                                : Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: promo['shopType'] == 'Bar' 
                                  ? Colors.amber.shade300 
                                  : Colors.green.shade300,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            promo['shopType'],
                            style: TextStyle(
                              fontSize: 12,
                              color: promo['shopType'] == 'Bar' 
                                  ? Colors.amber.shade800 
                                  : Colors.green.shade800,
                            ),
                          ),
                        ),
                        
                        // View on map button
                        TextButton.icon(
                          onPressed: () => _navigateToBarOnMap(promo['name']),
                          icon: const Icon(Icons.map, size: 16),
                          label: const Text('Voir sur la carte'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.deepPurple.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

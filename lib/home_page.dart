import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

final logger = Logger();

class HomePage extends StatefulWidget {
  final VoidCallback? onNavigateToMap;
  final VoidCallback? onNavigateToPlans;
  final Function(String barName)? onNavigateToBarDetails;
  const HomePage({
    super.key, 
    this.onNavigateToMap, 
    this.onNavigateToPlans,
    this.onNavigateToBarDetails,
  });
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  double _opacity = 0.0;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoScrollTimer;
  
  // For Firebase data
  bool _isLoading = true;
  List<Map<String, dynamic>> _popularBars = [];
  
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

  // Map shop IDs to names (from map.dart)
  final Map<String, String> _shopIdToName = {
    'dude_id': 'Dude',
    'goodnews_id': 'Good News',
    'beerbar_id': 'Beer Bar',
    'brasstemps_id': 'Brasse Temps',
    'ginette_id': 'Ginette',
    'delices_id': 'Delices',
  };

  @override
  void initState() {
    super.initState();
    // Animation d'apparition
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _opacity = 1.0;
      });
    });
    
    // Fetch data from Firebase
    _fetchTopPromotions();
    
    // Page transition timer for auto-scrolling promotions
    _pageController.addListener(() {
      if (!_pageController.hasClients) return;
      
      int next = _pageController.page?.round() ?? 0;
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }
  
  // Fetch top promotions from Firebase
  Future<void> _fetchTopPromotions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get all promotions from Firebase
      final promotionsSnapshot = await FirebaseFirestore.instance
          .collection('promotions')
          .get();
      
      // Process and calculate ratio for each promotion
      final List<Map<String, dynamic>> allPromotions = [];
      
      for (var doc in promotionsSnapshot.docs) {
        final data = doc.data();
        final shopId = data['id_shop'] as String?;
        
        // Skip if no shopId or can't map to a name
        if (shopId == null || !_shopIdToName.containsKey(shopId)) {
          continue;
        }
        
        final shopName = _shopIdToName[shopId]!;
        final likes = data['like'] as int? ?? 0;
        final dislikes = data['dislike'] as int? ?? 0;
        final title = data['title'] as String? ?? 'No Title';
        final description = data['description'] as String? ?? 'No Description';
        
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
        });
      }
      
      // Sort by ratio (highest first)
      allPromotions.sort((a, b) => (b['ratio'] as double).compareTo(a['ratio'] as double));
      
      // Take only top 3
      final topPromotions = allPromotions.take(3).toList();
      
      // Update state
      setState(() {
        _popularBars = topPromotions;
        _isLoading = false;
      });
      
      // Start auto-scroll if we have promotions
      if (_popularBars.isNotEmpty) {
        _startAutoScroll();
      }
      
      logger.d('Loaded ${_popularBars.length} top promotions');
      
    } catch (e) {
      logger.e('Error fetching promotions: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        if (_currentPage < _popularBars.length - 1) {
          _pageController.animateToPage(
            _currentPage + 1,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
        } else {
          _pageController.animateToPage(
            0,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }
  
  @override
  void dispose() {
    _pageController.dispose();
    _autoScrollTimer?.cancel();
    super.dispose();
  }
  
  void _navigateToBarOnMap(String barName) {
    if (widget.onNavigateToBarDetails != null) {
      widget.onNavigateToBarDetails!(barName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header section with app logo and welcome text
          SliverAppBar(
            expandedHeight: 320,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Background gradient
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1B1F3A), Color(0xFF4A3F75), Color(0xFF2E2E2E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  
                  // Blurred overlay
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(color: Colors.black.withOpacity(0.2)),
                  ),
                  
                  // Header content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo with animation
                        AnimatedOpacity(
                          opacity: _opacity,
                          duration: const Duration(seconds: 1),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset('assets/image/deals.png', height: 150),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Welcome text
                        AnimatedOpacity(
                          opacity: _opacity,
                          duration: const Duration(milliseconds: 1500),
                          child: const Text(
                            'Bienvenue sur CheapMap',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.2,
                              shadows: [Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 3)],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AnimatedOpacity(
                          opacity: _opacity,
                          duration: const Duration(seconds: 2),
                          child: const Text(
                            'Découvrez les meilleures offres à Louvain-la-Neuve',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // App Description
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.deepPurple),
                      const SizedBox(width: 10),
                      Text(
                        'À propos de l\'application',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'CheapMap vous aide à trouver les meilleurs bars et restaurants à Louvain-la-Neuve. '
                    'Découvrez les promotions spéciales, les happy hours et les événements à ne pas manquer!',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  // Feature highlights
                  _buildFeatureItem(
                    icon: Icons.map_outlined, 
                    title: 'Carte interactive', 
                    description: 'Localisez tous les établissements autour de vous'
                  ),
                  _buildFeatureItem(
                    icon: Icons.star_outline, 
                    title: 'Promotions populaires', 
                    description: 'Classées selon les avis des utilisateurs'
                  ),
                  _buildFeatureItem(
                    icon: Icons.notifications_outlined, 
                    title: 'Alertes d\'offres', 
                    description: 'Soyez informé des nouvelles promotions'
                  ),
                ],
              ),
            ),
          ),
          
          // Promotions headline
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              color: Colors.grey.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_fire_department, color: Colors.orange.shade700),
                          const SizedBox(width: 10),
                          Text(
                            'Top 3 Promotions',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple.shade800,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: widget.onNavigateToPlans,
                        child: const Text('Voir tout'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Les offres les mieux notées par la communauté',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          
          // Promotions carousel
          SliverToBoxAdapter(
            child: Container(
              height: 300,
              color: Colors.grey.shade50,
              padding: const EdgeInsets.only(bottom: 20),
              child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _popularBars.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline, size: 50, color: Colors.grey.shade400),
                          const SizedBox(height: 15),
                          const Text(
                            'Aucune promotion disponible pour le moment',
                            style: TextStyle(color: Colors.grey),
                          ),
                          TextButton(
                            onPressed: _fetchTopPromotions,
                            child: const Text('Rafraîchir'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _popularBars.length,
                            itemBuilder: (context, index) {
                              final bar = _popularBars[index];
                              return _buildPromotionCard(bar);
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Page indicator dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _popularBars.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 8,
                              width: _currentPage == index ? 24 : 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index 
                                  ? Colors.deepPurple.shade700
                                  : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          
          // Bottom buttons
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: Column(
                children: [
                  // Explorer button
                  ElevatedButton(
                    onPressed: widget.onNavigateToMap,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      backgroundColor: Colors.deepPurple.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                      shadowColor: Colors.deepPurple.withOpacity(0.3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.map, color: Colors.white),
                        const SizedBox(width: 10),
                        const Text(
                          'Explorer la Carte',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  // Meilleurs Plans button
                  OutlinedButton(
                    onPressed: widget.onNavigateToPlans,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      side: BorderSide(color: Colors.deepPurple.shade700, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Colors.deepPurple.shade700),
                        const SizedBox(width: 10),
                        Text(
                          'Voir les Meilleurs Plans',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.deepPurple.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionCard(Map<String, dynamic> promo) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (promo['color'] as Color).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: () => _navigateToBarOnMap(promo['name']), // Navigate to map with this bar
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bar image
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(promo['image']),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Gradient overlay for better text visibility
                      Container(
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
                      // Promotion title
                      Positioned(
                        top: 12,
                        left: 15,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (promo['color'] as Color).withOpacity(0.8),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            promo['title'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      // Bar name and voting controls
                      Positioned(
                        bottom: 12,
                        left: 15,
                        right: 15,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              promo['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                shadows: [Shadow(color: Colors.black54, blurRadius: 2)],
                              ),
                            ),
                            // Voting container with thumbs up/down
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  // Thumbs up
                                  Row(
                                    children: [
                                      const Icon(Icons.thumb_up, color: Colors.white, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        promo['upvotes'].toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 10),
                                  // Thumbs down
                                  Row(
                                    children: [
                                      const Icon(Icons.thumb_down, color: Colors.white, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        promo['downvotes'].toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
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
                      // "Tap to view on map" hint
                      Positioned(
                        top: 12,
                        right: 15,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.map, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              const Text(
                                'Voir sur la carte',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Promotion description
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.local_offer_outlined, color: promo['color'], size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        promo['description'],
                        style: const TextStyle(fontSize: 14),
                      ),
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
  
  void _showBarDetails(Map<String, dynamic> promo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Bar image with back button
            Stack(
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(promo['image']),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                ),
                // Close button
                Positioned(
                  top: 15,
                  right: 15,
                  child: ClipOval(
                    child: Container(
                      color: Colors.black38,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
                // Promotion title
                Positioned(
                  top: 15,
                  left: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (promo['color'] as Color).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      promo['title'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                // Bar name and thumbs up/down
                Positioned(
                  bottom: 15,
                  left: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          promo['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            // Thumbs up
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.thumb_up, color: Colors.white, size: 18),
                                  const SizedBox(width: 5),
                                  Text(
                                    promo['upvotes'].toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Thumbs down
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.thumb_down, color: Colors.white, size: 18),
                                  const SizedBox(width: 5),
                                  Text(
                                    promo['downvotes'].toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Promotion
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: promo['color'].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: promo['color'].withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.local_offer_outlined, color: promo['color']),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              promo['description'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: promo['color'],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    
                    // Bar details
                    const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    
                    _buildDetailRow(Icons.access_time, 'Horaires', '11:00 - 02:00'),
                    _buildDetailRow(Icons.location_on, 'Adresse', 'Place des Sciences, LLN'),
                    _buildDetailRow(Icons.phone, 'Téléphone', '+32 10 45 XX XX'),
                    _buildDetailRow(Icons.info_outline, 'Catégorie', 'Bar & Restaurant'),

                    const SizedBox(height: 25),
                    
                    // Description
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Un espace convivial où vous pourrez profiter de notre sélection de bières belges et internationales. Ambiance garantie tous les soirs avec musique et espace pour danser.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            icon: const Icon(Icons.directions),
                            label: const Text('Itinéraire'),
                            onPressed: () {
                              Navigator.pop(context);
                              _navigateToBarOnMap(promo['name']);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.calendar_today, color: Colors.white),
                            label: const Text('Plus d\'offres', style: TextStyle(color: Colors.white)),
                            onPressed: widget.onNavigateToPlans,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: promo['color'],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem({required IconData icon, required String title, required String description}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.deepPurple, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.grey.shade700, size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

final logger = Logger();
class CustomMap extends StatefulWidget {
  final String? initialBarName;

  const CustomMap({
    super.key,
    this.initialBarName,
  });

  @override
  State<CustomMap> createState() => _CustomMapState();
}

class MarkerInfo {
  final double longitude;
  final double latitude;
  final String name;
  final String type;

  const MarkerInfo(this.longitude, this.latitude, this.name, this.type);
}

class MyPointAnnotationClickListener implements OnPointAnnotationClickListener {
  final BuildContext context;
  MyPointAnnotationClickListener(this.context);

  final Map<String, String> markerDescriptions = {
    "Dude": "Popular student bar with a variety of drinks and a lively atmosphere. Open until 2am on weekends.",
    "Good News": "Relaxed café-bar with a good selection of beers and a laid-back environment. Offers food options too.",
    "Beer Bar": "Specialty craft beer bar with over 50 Belgian beers. Great for beer enthusiasts.",
    "Brasse Temps": "A small brewery where they make their own beer. It has a friendly, cozy feel, great for hanging out with friends.",
    "Ginette": "A cool cocktail bar where they make creative drinks. It's a nice spot for a fun night out or a special occasion.",
    "Delices" : "Délices is a cozy restaurant in Louvain-la-Neuve, offering a variety of delicious homemade dishes",
    "High Five": "Lively café, known for its variety of coffee styles and on-site artisanal roasting.",
    "Rabelais": "Restaurant with non-stop service and bar, featuring a well-located and pleasant terrace.",
    "Chez Moustache": "Small local fry shop known for its affordable prices and friendly atmosphere.",
    "Delhaize": "Central supermarket in Louvain-la-Neuve, convenient for daily grocery shopping.",
    "Spar": "Neighborhood convenience store open every day, perfect for last-minute purchases.",
  };

  final Map<String, List<String>> markerImages = {
    "Dude": ["assets/image/dude.jpg", "assets/image/dude2.jpg", "assets/image/dude3.jpg"],
    "Good News": ["assets/image/good_news.jpg", "assets/image/good_news2.jpg", "assets/image/good_news3.jpg"],
    "Beer Bar": ["assets/image/beer_bar.jpg", "assets/image/beer_bar2.jpg", "assets/image/beer_bar3.jpg"],
    "Brasse Temps": ["assets/image/brasse_temps.jpg", "assets/image/brasse_temps_bieres.jpg"],
    "Ginette": ["assets/image/ginette.jpg"],
    "Delices" : ["assets/image/delices.jpg", "assets/image/delices2.jpg"],
    "High Five": ["assets/image/high_five.jpg"],
    "Rabelais": ["assets/image/rabelais.jpg"],
    "Chez Moustache": ["assets/image/moustache.jpg"],
    "Delhaize": ["assets/image/delhaize.jpg"],
    "Spar": ["assets/image/spar.jpg"],
  };

  final Map<String, String> shopIds = {
    "Dude": "dude_id",
    "Good News": "goodnews_id",
    "Beer Bar": "beerbar_id",
    "Brasse Temps": "brasstemps_id",
    "Ginette": "ginette_id",
    "Delices": "delices_id",
    "High Five": "highfive_id",
    "Rabelais": "rabelais_id",
    "Chez Moustache": "moustache_id",
    "Delhaize": "delhaize_id",
    "Spar": "spar_id",
  };

  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    final markerName = annotation.textField ?? "Unknown";
    final description = markerDescriptions[markerName] ?? "No information available.";
    final imageList = markerImages[markerName];
    final shopId = shopIds[markerName] ?? "unknown_id";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final PageController pageController = PageController();
        final ValueNotifier<int> currentPageNotifier = ValueNotifier<int>(0);

        return AlertDialog(
          title: Text(markerName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (imageList != null && imageList.isNotEmpty)
                  Column(
                    children: [
                      Container(
                        height: 150,
                        width: double.maxFinite,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: PageView.builder(
                            controller: pageController,
                            itemCount: imageList.length,
                            onPageChanged: (index) {
                              currentPageNotifier.value = index;
                            },
                            itemBuilder: (context, index) {
                              return Image.asset(
                                imageList[index],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(child: Icon(Icons.broken_image, size: 40));
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<int>(
                        valueListenable: currentPageNotifier,
                        builder: (context, currentPage, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              imageList.length,
                                  (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: currentPage == index ? Theme.of(context).primaryColor : Colors.grey.shade300,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                Text(description),
                const SizedBox(height: 16),
                const Text("Address: University area, Louvain-la-Neuve", style: TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Close"),
            ),
            TextButton(
              onPressed: () async {
              Navigator.of(context).pop();
              final lat = annotation.geometry.coordinates.lat;
              final lon = annotation.geometry.coordinates.lng;
              final googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&travelmode=walking';

              if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
                await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Could not launch Google Maps")),
                );
              }
            },
              child: const Text("Get Directions"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showPromotionsList(context, shopId, markerName);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: const Text("View Promotions"),
            ),
            StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showCreatePromotionDialog(context, shopId, markerName);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.pink,
                    ),
                    child: const Text("Create Promotion"),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
        );
      },
    );

    return true;
  }
  void _showCreatePromotionDialog(BuildContext context, String shopId, String shopName) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));
    
    final dateFormat = DateFormat('dd MMM yyyy - HH:mm');
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Create Promotion for $shopName'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g., Happy Hour',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'e.g., 30% off',
                      ),
                    ),
                    const SizedBox(height: 24),
                    ListTile(
                      title: const Text('Start Date'),
                      subtitle: Text(dateFormat.format(startDate)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: startDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        
                        if (date != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(startDate),
                          );
                          
                          if (time != null) {
                            setState(() {
                              startDate = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                    ),
                    ListTile(
                      title: const Text('End Date'),
                      subtitle: Text(dateFormat.format(endDate)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: endDate,
                          firstDate: startDate,
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        
                        if (date != null) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(endDate),
                          );
                          
                          if (time != null) {
                            setState(() {
                              endDate = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    if (titleController.text.isEmpty || descriptionController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }
                    
                    try {
                      await FirebaseFirestore.instance.collection('promotions').add({
                        'title': titleController.text,
                        'description': descriptionController.text,
                        'id_shop': shopId,
                        'startDate': Timestamp.fromDate(startDate),
                        'endDate': Timestamp.fromDate(endDate),
                        'like': 0,
                        'dislike': 0,
                        'createdBy': FirebaseAuth.instance.currentUser?.uid,
                        'createdAt': Timestamp.now(),
                      });
                      
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Promotion created successfully!')),
                        );
                      }
                    } catch (e) {
                      logger.e('Error creating promotion: $e');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error creating promotion: $e')),
                        );
                      }
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.pink,
                  ),
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPromotionsList(BuildContext context, String shopId, String shopName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            width: double.maxFinite,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Promotions at $shopName',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('promotions')
                        .where('id_shop', isEqualTo: shopId)
                        .orderBy('endDate')
                        .orderBy(FieldPath.documentId)  // Add this line to match the index
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final promotions = snapshot.data?.docs ?? [];
                      
                      final currentTimestamp = Timestamp.now();
                      final activePromotions = promotions.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final endDate = data['endDate'] as Timestamp;
                        return endDate.compareTo(currentTimestamp) > 0;
                      }).toList();

                      if (activePromotions.isEmpty) {
                        return const Center(
                          child: Text(
                            'No promotions available for this location',
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: activePromotions.length,
                        itemBuilder: (context, index) {
                          final promotion = activePromotions[index].data() as Map<String, dynamic>;
                          final promotionId = activePromotions[index].id;
                          final title = promotion['title'] ?? 'No title';
                          final description = promotion['description'] ?? '';
                          final startDate = promotion['startDate'] as Timestamp;
                          final endDate = promotion['endDate'] as Timestamp;
                          final likes = promotion['like'] ?? 0;
                          final dislikes = promotion['dislike'] ?? 0;

                          final dateFormat = DateFormat('dd MMM yyyy - HH:mm');
                          final startFormatted = dateFormat.format(startDate.toDate());
                          final endFormatted = dateFormat.format(endDate.toDate());

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(Icons.calendar_today, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Valid from $startFormatted to $endFormatted',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      _buildVoteButton(
                                        context: context,
                                        icon: Icons.thumb_up,
                                        count: likes,
                                        promotionId: promotionId,
                                        isLike: true,
                                        color: Colors.green,
                                      ),
                                      const SizedBox(width: 16),
                                      _buildVoteButton(
                                        context: context,
                                        icon: Icons.thumb_down,
                                        count: dislikes,
                                        promotionId: promotionId,
                                        isLike: false,
                                        color: Colors.red,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVoteButton({
    required BuildContext context,
    required IconData icon,
    required int count,
    required String promotionId,
    required bool isLike,
    required Color color,
  }) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final isLoggedIn = snapshot.hasData && snapshot.data != null;
        final userId = snapshot.data?.uid;

        return FutureBuilder<DocumentSnapshot>(
          future: isLoggedIn
              ? FirebaseFirestore.instance
                  .collection('promotions')
                  .doc(promotionId)
                  .collection('votes')
                  .doc(userId)
                  .get()
              : null,
          builder: (context, voteSnapshot) {
            // Check if user has already voted
            bool hasVoted = false;
            String? previousVote;
            
            if (isLoggedIn && voteSnapshot.hasData && voteSnapshot.data!.exists) {
              final voteData = voteSnapshot.data!.data() as Map<String, dynamic>?;
              previousVote = voteData?['vote'] as String?;
              hasVoted = previousVote != null;
            }

            return TextButton.icon(
              icon: Icon(
                icon,
                color: hasVoted && previousVote == (isLike ? 'like' : 'dislike')
                    ? color
                    : Colors.grey,
              ),
              label: Text(
                count.toString(),
                style: TextStyle(
                  color: hasVoted && previousVote == (isLike ? 'like' : 'dislike')
                      ? color
                      : Colors.grey,
                ),
              ),
              onPressed: () => _handleVote(
                context: context,
                isLike: isLike,
                promotionId: promotionId,
                hasVoted: hasVoted,
                previousVote: previousVote,
                currentDislikes: isLike ? null : count,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleVote({
    required BuildContext context,
    required bool isLike,
    required String promotionId,
    required bool hasVoted,
    required String? previousVote,
    int? currentDislikes,
  }) async {
    // Check if user is logged in
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      // Prompt user to log in
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to vote on promotions'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final voteType = isLike ? 'like' : 'dislike';
    final userId = user.uid;
    final voteRef = FirebaseFirestore.instance
        .collection('promotions')
        .doc(promotionId)
        .collection('votes')
        .doc(userId);
    final promotionRef = FirebaseFirestore.instance
        .collection('promotions')
        .doc(promotionId);

    try {
      // Start a transaction to handle voting logic
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // Get the current promotion data
        final promotionDoc = await transaction.get(promotionRef);
        if (!promotionDoc.exists) {
          throw Exception('Promotion not found');
        }

        final promotionData = promotionDoc.data() as Map<String, dynamic>;
        int likes = promotionData['like'] ?? 0;
        int dislikes = promotionData['dislike'] ?? 0;

        // If user has already voted
        if (hasVoted) {
          if (previousVote == voteType) {
            // User is canceling their previous vote
            if (isLike) {
              likes--;
            } else {
              dislikes--;
            }
            // Delete the vote record
            transaction.delete(voteRef);
          } else {
            // User is changing their vote (like to dislike or vice versa)
            if (isLike) {
              likes++;
              dislikes--;
            } else {
              likes--;
              dislikes++;
            }
            // Update the vote record
            transaction.set(voteRef, {'vote': voteType});
          }
        } else {
          // New vote
          if (isLike) {
            likes++;
          } else {
            dislikes++;
          }
          // Save the vote record
          transaction.set(voteRef, {'vote': voteType});
        }

        // Update the promotion with new counts
        transaction.update(promotionRef, {
          'like': likes,
          'dislike': dislikes,
        });

        // Check if promotion should be deleted (2 or more dislikes)
        if (dislikes >= 2) {
          // We can't delete in a transaction, so we'll return this info
          return true; // Return true if promotion should be deleted
        }
        return false; // Don't delete
      });

      // Check if we need to delete the promotion (outside transaction)
      final deletePromotion = await FirebaseFirestore.instance.runTransaction((transaction) async {
        final doc = await transaction.get(promotionRef);
        if (!doc.exists) return false;
        
        final data = doc.data() as Map<String, dynamic>;
        return (data['dislike'] ?? 0) >= 2;
      });

      if (deletePromotion) {
        // Delete all votes subcollection first
        final votesSnapshot = await FirebaseFirestore.instance
            .collection('promotions')
            .doc(promotionId)
            .collection('votes')
            .get();
            
        for (var doc in votesSnapshot.docs) {
          await doc.reference.delete();
        }
        
        // Then delete the promotion
        await promotionRef.delete();
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Promotion removed due to negative feedback')),
          );
        }
      }
    } catch (e) {
      logger.e('Error handling vote: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing your vote: $e')),
        );
      }
    }
  }
}

class _CustomMapState extends State<CustomMap> {
  static final String mapboxAccessToken = dotenv.get("MAPBOX_ACCESS_TOKEN");

  MapboxMap? mapboxMap;
  PointAnnotationManager? pointAnnotationManager;
  List<MarkerInfo> allMarkers = [];
  List<String> availableCategories = [];
  Map<String, bool> selectedCategories = {};
  String? barToFocus;

  @override
  void initState() {
    super.initState();
    
    // Store the bar to focus if provided
    barToFocus = widget.initialBarName;
    
    _initializeData();
  }
  
  @override
  void didUpdateWidget(CustomMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // If the initial bar name changes, update focus
    if (widget.initialBarName != oldWidget.initialBarName && widget.initialBarName != null) {
      barToFocus = widget.initialBarName;
      _focusOnBarIfReady();
    }
  }

  void _initializeData() {
    allMarkers = [
      MarkerInfo(4.619127, 50.667955, "Dude", "bar"),
      MarkerInfo(4.617824, 50.668206, "Good News", "bar"),
      MarkerInfo(4.613844, 50.669159, "Beer Bar", "bar"),
      MarkerInfo(4.6165067, 50.6685565, "Brasse Temps", "bar"),
      MarkerInfo(4.6150753, 50.6696391, "Ginette", "bar"),
      MarkerInfo(4.6148396, 50.6693556, "Delices", "restaurant"),
      MarkerInfo(4.6168677858272105,50.668429030299514, "High Five", "bar"),
      MarkerInfo(4.613277494764232,50.668917405579826, "Rabelais", "restaurant"),
      MarkerInfo(4.6172612542988425,50.668350671548744, "Chez Moustache", "restaurant"),
      MarkerInfo( 4.617533893917409,50.67155710796938, "Delhaize", "bar"),
      MarkerInfo( 4.612483261338634,50.66970004649759, "Spar", "bar"),
    ];

    availableCategories = allMarkers.map((m) => m.type).toSet().toList();
    selectedCategories = {
      for (var category in availableCategories) category: true,
    };
    if (mapboxMap != null) {
      _filterMarkers();
      _focusOnBarIfReady();
    }
  }
  
  // New method to focus on a bar by name
  void _focusOnBarIfReady() {
    if (mapboxMap != null && barToFocus != null) {
      // Find marker with matching name
      final marker = allMarkers.firstWhere(
        (marker) => marker.name == barToFocus,
        orElse: () => allMarkers.first,
      );
      
      // Center the map on that marker
      mapboxMap!.setCamera(
        CameraOptions(
          center: Point(coordinates: Position(marker.longitude, marker.latitude)),
          zoom: 16.0,
          bearing: 0,
          pitch: 45,
        ),
      );
      
      // Add a small delay before showing the popup to ensure the map is ready
      Future.delayed(const Duration(milliseconds: 300), () {
        _showBarInfoDialog(marker.name);
      });
      
      // Clear the focus so it only happens once
      barToFocus = null;
    }
  }
  
  // New method to show the bar info dialog
  void _showBarInfoDialog(String barName) {
    final listener = MyPointAnnotationClickListener(context);
    final description = listener.markerDescriptions[barName] ?? "No information available.";
    final imageList = listener.markerImages[barName];
    final shopId = listener.shopIds[barName] ?? "unknown_id";
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final PageController pageController = PageController();
        final ValueNotifier<int> currentPageNotifier = ValueNotifier<int>(0);

        return AlertDialog(
          title: Text(barName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (imageList != null && imageList.isNotEmpty)
                  Column(
                    children: [
                      Container(
                        height: 150,
                        width: double.maxFinite,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: PageView.builder(
                            controller: pageController,
                            itemCount: imageList.length,
                            onPageChanged: (index) {
                              currentPageNotifier.value = index;
                            },
                            itemBuilder: (context, index) {
                              return Image.asset(
                                imageList[index],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(child: Icon(Icons.broken_image, size: 40));
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<int>(
                        valueListenable: currentPageNotifier,
                        builder: (context, currentPage, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              imageList.length,
                              (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: currentPage == index ? Theme.of(context).primaryColor : Colors.grey.shade300,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                Text(description),
                const SizedBox(height: 16),
                const Text("Address: University area, Louvain-la-Neuve", style: TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Close"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Directions to $barName")));
              },
              child: const Text("Get Directions"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                listener._showPromotionsList(context, shopId, barName);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: const Text("View Promotions"),
            ),
            StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null) {
                  return TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      listener._showCreatePromotionDialog(context, shopId, barName);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.pink,
                    ),
                    child: const Text("Create Promotion"),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    MapboxOptions.setAccessToken(mapboxAccessToken);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Map View"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          )
        ]
      ),
      body: Stack(
        children: [
          MapWidget(onMapCreated: _onMapCreated),
        ],
      )
    );
  }

  void _showSearchDialog() {
    showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: const EdgeInsets.all(16.0),
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Filter Categories",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: availableCategories.map((category) {
                      return CheckboxListTile(
                        title: Text(category),
                        value: selectedCategories[category] ?? false,
                        onChanged: (bool? value) {
                          setState(() {
                            selectedCategories[category] = value ?? false;
                          });
                          _filterMarkers();
                        },
                      );
                    }).toList(),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Apply Filters"),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  }

  void _onMapCreated(MapboxMap map) async {
    setState(() => mapboxMap = map);

    mapboxMap?.setCamera(CameraOptions(
      center: Point(coordinates: Position(4.6118, 50.6666)),
      zoom: 14,
      bearing: 0,
      pitch: 0,
    ));

    mapboxMap?.gestures.updateSettings(GesturesSettings(
      scrollEnabled: true,
      pinchToZoomEnabled: true,
      rotateEnabled: true,
      pitchEnabled: true,
      doubleTapToZoomInEnabled: true,
      doubleTouchToZoomOutEnabled: false,
      quickZoomEnabled: true,
    ));

    var annotationManager = await mapboxMap?.annotations.createPointAnnotationManager();
    if (annotationManager != null) {
      pointAnnotationManager = annotationManager;
      pointAnnotationManager?.addOnPointAnnotationClickListener(MyPointAnnotationClickListener(context));
    }

    _filterMarkers();
    
    // Check if we need to focus on a specific bar
    _focusOnBarIfReady();
  }

  Future<void> _filterMarkers() async {
    await pointAnnotationManager?.deleteAll();

    final filteredMarkers = allMarkers.where((marker){
      return selectedCategories[marker.type] ?? false;
    }).toList();

    _addMarkers(filteredMarkers);
  }

  Future<void> _addMarkers(List<MarkerInfo> markers) async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null){
      logger.d('Currently logged in as : ${currentUser.email}');
    }
    final ByteData bytesBar = await rootBundle.load('assets/image/pin_rouge.png');
    final ByteData bytesRestaurant = await rootBundle.load('assets/image/resto.jpg');

    final Uint8List imageBar = bytesBar.buffer.asUint8List();
    final Uint8List imageRestaurant = bytesRestaurant.buffer.asUint8List();

    for (final marker in markers) {
      Uint8List icon = imageBar;
      if (marker.type == "restaurant"){
          icon = imageRestaurant;
      }
      await pointAnnotationManager?.create(PointAnnotationOptions(
        geometry: Point(coordinates: Position(marker.longitude, marker.latitude)),
        textField: marker.name,
        textSize: 14,
        iconSize: 1.5,
        image: icon,
        textColor: Colors.black.toARGB32(),
      ));
    }
  }
}


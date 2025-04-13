import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';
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
  };

  final Map<String, List<String>> markerImages = {
    "Dude": ["assets/image/dude.jpg", "assets/image/dude2.jpg", "assets/image/dude3.jpg"],
    "Good News": ["assets/image/good_news.jpg", "assets/image/good_news2.jpg", "assets/image/good_news3.jpg"],
    "Beer Bar": ["assets/image/beer_bar.jpg", "assets/image/beer_bar2.jpg", "assets/image/beer_bar3.jpg"],
    "Brasse Temps": ["assets/image/brasse_temps.jpg", "assets/image/brasse_temps_bieres.jpg"],
    "Ginette": ["assets/image/ginette.jpg"],
    "Delices" : ["assets/image/delices.jpg", "assets/image/delices2.jpg"],
  };
// test pipeline

  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    final markerName = annotation.textField ?? "Unknown";
    final description = markerDescriptions[markerName] ?? "No information available.";
    final imageList = markerImages[markerName];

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
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Directions to $markerName")));
              },
              child: const Text("Get Directions"),
            ),
          ],
        );
      },
    );

    return true;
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

import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter/services.dart';
class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}
class MarkerInfo{
  final double longitude;
  final double latitude;
  final String name;
  const MarkerInfo(this.longitude,this.latitude,this.name);
}

class MyPointAnnotationClickListener implements OnPointAnnotationClickListener {
  final BuildContext context;
  MyPointAnnotationClickListener(this.context);
  
  // Map of marker names to descriptions
  final Map<String, String> markerDescriptions = {
    "Dude": "Popular student bar with a variety of drinks and a lively atmosphere. Open until 2am on weekends.",
    "Good News": "Relaxed café-bar with a good selection of beers and a laid-back environment. Offers food options too.",
    "Beer Bar": "Specialty craft beer bar with over 50 Belgian beers. Great for beer enthusiasts.",
  };

  // Map of marker names to image paths (multiple images per marker)
  final Map<String, List<String>> markerImages = {
    "Dude": [
      "assets/image/dude.jpg",
      "assets/image/dude2.jpg",
      "assets/image/dude3.jpg",
    ],
    "Good News": [
      "assets/image/good_news.jpg",
      "assets/image/good_news2.jpg",
      "assets/image/good_news3.jpg",
    ],
    "Beer Bar": [
      "assets/image/beer_bar.jpg",
      "assets/image/beer_bar2.jpg",
      "assets/image/beer_bar3.jpg",
    ],
  };

    // Map of marker names to descriptions
  final Map<String, String> markerAddresses = {
    "Dude": "Place des Sciences 3a",
    "Good News": "Rue des Wallons 64",
    "Beer Bar": "Grand-Rue 5",
  };
  

@override
bool onPointAnnotationClick(PointAnnotation annotation) {
  final markerName = annotation.textField ?? "Unknown";
  final description = markerDescriptions[markerName] ?? "No information available.";
  final imageList = markerImages[markerName] ?? [];
  final address = markerAddresses[markerName] ?? "No address available.";
  
  // Show a dialog instead of a snackbar
  showDialog(
    context: context,
    builder: (BuildContext context) {
      // Create page controller outside of builder to avoid recreation issues
      final PageController pageController = PageController();
      // Create a value notifier to track the current page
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
                                return Center(
                                  child: Icon(Icons.broken_image, size: 40),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Image indicator dots using ValueListenableBuilder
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
                                color: currentPage == index
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        );
                      }
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              Text(description),
              const SizedBox(height: 16),
              Text("Address : $address", style: TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
            },
            child: const Text("Close"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Directions to $markerName")),
              );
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

class _SecondPageState extends State<SecondPage> {
  static const String mapboxAccessToken = 'pk.eyJ1IjoiZ3JvdXBlMTQiLCJhIjoiY203a2l1eWtwMDE1ejJrcjFoYTE1cHpkaCJ9.0-pcBMgJT0098Y3RsH631Q';

  MapboxMap? mapboxMap;
  PointAnnotationManager? pointAnnotationManager;

  @override
  Widget build(BuildContext context) {
    MapboxOptions.setAccessToken(mapboxAccessToken);

    return Scaffold(
      body: MapWidget(
        onMapCreated: _onMapCreated, // Initialisation de la carte
      ),
    );
  }

  void _onMapCreated(MapboxMap map)  async{
    setState(() {
      mapboxMap = map;
    });


    // Centrer la carte sur LLN (Louvain-la-Neuve)
    mapboxMap?.setCamera(CameraOptions(
      center: Point(coordinates: Position(4.6118, 50.6666)), // Longitude, Latitude pour LLN
      zoom: 14, // Zoom ajusté pour bien voir la zone
      bearing: 0,
      pitch: 0,
    ));

    // Activer les gestes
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
    final List<MarkerInfo> markers = [
        MarkerInfo(4.619127, 50.667955, "Dude"),
        MarkerInfo(4.617824, 50.668206, "Good News"),
        MarkerInfo(4.613844, 50.669159, "Beer Bar"),
      ];
      _addMarkers(markers);
  }
  Future<void> _addMarkers(List<MarkerInfo> markers) async{
      final ByteData bytes = await rootBundle.load('assets/image/pin_rouge.png');
      final Uint8List image= bytes.buffer.asUint8List();
      for (final marker in markers){
        await pointAnnotationManager?.create(PointAnnotationOptions(
          geometry: Point(coordinates: Position(marker.longitude, marker.latitude)), // Coordonnées réelles du Dude Bar
          textField: marker.name, // Nom affiché
          textSize: 14, // Taille du texte en grand
          iconSize: 2.0, // Taille de l'icône
          image: image,
          textColor: Colors.black.toARGB32(), // Texte en noir
        ));
      }
  }
}

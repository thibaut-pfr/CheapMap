import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'navigation_drawer.dart';

class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  static const String mapboxAccessToken = 'TOKEN';
  
  MapboxMap? mapboxMap;

  @override
  Widget build(BuildContext context) {
    MapboxOptions.setAccessToken(mapboxAccessToken);

    return Scaffold(
      appBar: AppBar(title: const Text("Second Page")),
      drawer: const NavigationDrawers(),
      body: MapWidget(
        onMapCreated: _onMapCreated, // Initialize the map and set gesture settings
      ),
    );
  }

  void _onMapCreated(MapboxMap map) {
    setState(() {
      mapboxMap = map;
    });

    // Set initial camera position
    mapboxMap?.setCamera(CameraOptions(
      center: Point(coordinates: Position(50.6666, 4.6118)),
      zoom: 2,
      bearing: 0,
      pitch: 0,
    ));

    // Apply gesture settings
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
}
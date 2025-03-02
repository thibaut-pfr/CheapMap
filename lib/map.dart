import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  static const String mapboxAccessToken = 'pk.eyJ1IjoiZ3JvdXBlMTQiLCJhIjoiY203a2l1eWtwMDE1ejJrcjFoYTE1cHpkaCJ9.0-pcBMgJT0098Y3RsH631Q';
  
  MapboxMap? mapboxMap;

  @override
  Widget build(BuildContext context) {
    MapboxOptions.setAccessToken(mapboxAccessToken);

    return Scaffold(
      body: MapWidget(
        onMapCreated: _onMapCreated, // Initialize the map and set gesture settings
      ),
    );
  }

  void _onMapCreated(MapboxMap map) {
    setState(() {
      mapboxMap = map;
    });

    // Centrer correctement la carte sur LLN
    mapboxMap?.setCamera(CameraOptions(
      center: Point(coordinates: Position(4.6118, 50.6666)), // Longitude, Latitude
      zoom: 14, // Zoom plus proche
      bearing: 0,
      pitch: 0,
    ));

    // Appliquer les paramètres de gestes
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
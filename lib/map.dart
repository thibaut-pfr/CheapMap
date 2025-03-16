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
  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    
    final markerName = annotation.textField ?? "Unknown";
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Clicked on $markerName"))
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

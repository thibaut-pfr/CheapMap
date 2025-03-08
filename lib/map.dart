import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';
class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}


class MyPointAnnotationClickListener implements OnPointAnnotationClickListener {
  final BuildContext context;
  MyPointAnnotationClickListener(this.context);
  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    
    final markerName = annotation.textField ?? "Unknown";
    print("Marker clicked: $markerName");
    
   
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

  void _onMapCreated(MapboxMap map) {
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

    // Ajouter le marqueur du Dude Bar à sa vraie position
    _addDudeMarker();
    // Ajouter le marqueur du Good News à sa vraie position
    _addGoodNewsMarker();
    // Ajouter le marqueur du Beer Bar à sa vraie position
    _addBeerbarMarker();
  }

  Future<void> _addDudeMarker() async {
    // Récupérer le gestionnaire d'annotations
    final ByteData bytes = await rootBundle.load('assets/image/pin_rouge.png');
     final Uint8List image= bytes.buffer.asUint8List();

    var annotationManager = await mapboxMap?.annotations.createPointAnnotationManager();
    if (annotationManager != null) {
      pointAnnotationManager = annotationManager;
      pointAnnotationManager?.addOnPointAnnotationClickListener(MyPointAnnotationClickListener(context));
      // Ajouter un marqueur avec le nom en grand à la vraie position
      await annotationManager.create(PointAnnotationOptions(
        geometry: Point(coordinates: Position(4.619127, 50.667955)), // Coordonnées réelles du Dude Bar
        textField: "Dude", // Nom affiché
        textSize: 14, // Taille du texte en grand
        iconSize: 5.0, // Taille de l'icône
        image: image,
        textColor: Colors.black.toARGB32(), // Texte en noir
      ));
    }
  }

  Future<void> _addGoodNewsMarker() async {


    final ByteData bytes = await rootBundle.load('assets/image/pin_rouge.png');
     final Uint8List image= bytes.buffer.asUint8List();

    // Récupérer le gestionnaire d'annotations
    var annotationManager = await mapboxMap?.annotations.createPointAnnotationManager();

    if (annotationManager != null) {
      pointAnnotationManager = annotationManager;

      // Ajouter un marqueur avec le nom en grand à la vraie position pour Good News
      await annotationManager.create(PointAnnotationOptions(
        geometry: Point(coordinates: Position(4.617824, 50.668206)), // Coordonnées réelles de Good News
        textField: "Good News", // Nom affiché
        textSize: 14, // Taille du texte en grand
        iconSize: 5.0, // Taille de l'icône
        image: image,
        textColor: Colors.black.toARGB32(), // Texte en noir
      ));
    }
  }

  Future<void> _addBeerbarMarker() async {

        final ByteData bytes = await rootBundle.load('assets/image/pin_rouge.png');
     final Uint8List image= bytes.buffer.asUint8List();

    // Récupérer le gestionnaire d'annotations


    var annotationManager = await mapboxMap?.annotations.createPointAnnotationManager();

    if (annotationManager != null) {
      pointAnnotationManager = annotationManager;

      // Ajouter un marqueur avec le nom en grand à la vraie position pour Beer Bar
      await annotationManager.create(PointAnnotationOptions(
        geometry: Point(coordinates: Position(4.613844, 50.669159)), // Coordonnées réelles du Beer Bar
        textField: "Beer Bar", // Nom affiché
        textSize: 14, // Taille du texte en grand
        iconSize: 5.0, // Taille de l'icône
        image: image,
        textColor: Colors.black.toARGB32(), // Texte en noir
      ));
    }
  }
}

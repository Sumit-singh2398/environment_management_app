import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class NearbyDustbinPage extends StatefulWidget {
  @override
  _NearbyDustbinPageState createState() => _NearbyDustbinPageState();
}

class _NearbyDustbinPageState extends State<NearbyDustbinPage> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  // Default Jaipur
  CameraPosition _initialPosition = CameraPosition(
    target: LatLng(26.9124, 75.7873),
    zoom: 14,
  );

  @override
  void initState() {
    super.initState();
    _setStaticMarkers(); // pehle se diye hue markers
    _getCurrentLocation(); // user ka current location bhi fetch karo
  }

  // Static markers add karne ka function
  void _setStaticMarkers() {
    _markers.addAll([
      Marker(
        markerId: MarkerId("park_road"),
        position: LatLng(26.9124, 75.7873),
        infoWindow: InfoWindow(title: "Dustbin near Park Road"),
      ),
      Marker(
        markerId: MarkerId("noida_sector_62"),
        position: LatLng(28.6265, 77.3724),
        infoWindow: InfoWindow(title: "Dustbin near Noida Sector 62"),
      ),
      Marker(
        markerId: MarkerId("noida_sector_63"),
        position: LatLng(28.6270, 77.3740),
        infoWindow: InfoWindow(title: "Dustbin near Noida Sector 63"),
      ),
      Marker(
        markerId: MarkerId("noida_sector_61"),
        position: LatLng(28.6250, 77.3705),
        infoWindow: InfoWindow(title: "Dustbin near Noida Sector 61"),
      ),
    ]);
  }

  // Current location get karne ka function
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Service enabled?
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("Location services are disabled.");
      return;
    }

    // Permission check
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("Location permission denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("Location permission permanently denied.");
      return;
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Marker for current user location
    
    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId("my_location"),
          position: LatLng(position.latitude, position.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(title: "You are here"),
        ),
      );

      // Move camera to current location
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          16,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nearby Dustbins")),
      body: GoogleMap(
        initialCameraPosition: _initialPosition,
        markers: _markers,
        myLocationEnabled: true, // Google ka blue dot bhi show hoga
        onMapCreated: (controller) {
          _mapController = controller;
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        child: Icon(Icons.my_location),
      ),
    );
  }
}

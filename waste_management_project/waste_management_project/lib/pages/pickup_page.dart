import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../widgets/custom_appbar.dart';

class PickupPage extends StatefulWidget {
  @override
  _PickupPageState createState() => _PickupPageState();
}

class _PickupPageState extends State<PickupPage> {
  final TextEditingController addressController = TextEditingController();
  String wasteType = "Plastic";
  File? _image;
  bool _gettingLocation = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation(); // Auto-fill address on page open
  }

  // 📍 Get current location and fill address
  Future<void> _getCurrentLocation() async {
    setState(() => _gettingLocation = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location services are disabled.")),
      );
      setState(() => _gettingLocation = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _gettingLocation = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location permission permanently denied.")),
      );
      setState(() => _gettingLocation = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String currentAddress =
            "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}";
        addressController.text = currentAddress;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error getting location: $e"),
        backgroundColor: Colors.red,
      ));
    } finally {
      setState(() => _gettingLocation = false);
    }
  }

  // 📸 Image capture
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });

      // 🔮 Dummy AI prediction (replace with real AI model/API later)
      String prediction = await _predictWasteType(_image!);
      setState(() {
        wasteType = prediction;
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("AI Prediction: $prediction"),
        backgroundColor: Colors.green,
      ));
    }
  }

  // Dummy AI Logic
  Future<String> _predictWasteType(File image) async {
    List<String> categories = ["Plastic", "Organic", "E-Waste", "Glass"];
    return categories[DateTime.now().second % 4]; // random pick
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Request Pickup"),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // 📍 Address field with manual edit + live location button
            TextField(
              controller: addressController,
              decoration: InputDecoration(
                labelText: "Pickup Address",
                prefixIcon: Icon(Icons.location_on),
                suffixIcon: _gettingLocation
                    ? CircularProgressIndicator()
                    : IconButton(
                        icon: Icon(Icons.my_location),
                        onPressed: _getCurrentLocation,
                      ),
              ),
            ),
            SizedBox(height: 20),

            // 📸 Camera button
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: Icon(Icons.camera_alt),
                  label: Text("Click Waste Photo"),
                ),
                SizedBox(width: 10),
                _image != null
                    ? Image.file(_image!, height: 60, width: 60, fit: BoxFit.cover)
                    : Text("No Image"),
              ],
            ),
            SizedBox(height: 20),

            // Waste type (AI filled but editable)
            DropdownButtonFormField<String>(
              value: wasteType,
              items: ["Plastic", "Organic", "E-Waste", "Glass"]
                  .map((type) =>
                      DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (val) => setState(() => wasteType = val!),
              decoration: InputDecoration(
                labelText: "Waste Type",
                prefixIcon: Icon(Icons.category),
              ),
            ),
            SizedBox(height: 30),

            // Submit button
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseFirestore.instance.collection('pickups').add({
                    'address': addressController.text,
                    'wasteType': wasteType,
                    'userId': FirebaseAuth.instance.currentUser?.uid,
                    'timestamp': FieldValue.serverTimestamp(),
                  });
                  showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                            title: Text("Success"),
                            content: Text("Pickup requested successfully!"),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
                                  child: Text("OK"))
                            ],
                          ));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("Error: $e"),
                    backgroundColor: Colors.red,
                  ));
                }
              },
              child: Text("Submit Request", style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }
}

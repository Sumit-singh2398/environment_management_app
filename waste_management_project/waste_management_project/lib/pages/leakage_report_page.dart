import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../widgets/custom_appbar.dart';

class LeakageReportPage extends StatefulWidget {
  @override
  _LeakageReportPageState createState() => _LeakageReportPageState();
}

class _LeakageReportPageState extends State<LeakageReportPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  String? selectedProblem;
  File? _imageFile;

  final List<String> problemTypes = [
    "Waste Leakage",
    "Waste Overflow",
    "Gas Leakage",
    "Others"
  ];

  final ImagePicker _picker = ImagePicker();

  // 📍 Get current location and convert to address
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Location service check
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location services are disabled.")),
      );
      return;
    }

    // Permission check
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Location permission denied.")),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Location permission permanently denied.")),
      );
      return;
    }

    // Get location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Convert coordinates to address
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks.first;
      String address =
          "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}";
      setState(() {
        addressController.text = address;
      });
    }
  }

  // 📷 Pick image from camera
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Leakage Report"),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Name",
                  prefixIcon: Icon(Icons.person, color: Colors.green),
                ),
              ),
              SizedBox(height: 15),

              // 📍 Address + location button
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: "Address",
                  prefixIcon: Icon(Icons.location_on, color: Colors.green),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.my_location, color: Colors.blue),
                    onPressed: _getCurrentLocation,
                  ),
                ),
              ),
              SizedBox(height: 15),

              // 🔽 Problem type dropdown + camera button
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedProblem,
                      items: problemTypes
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => selectedProblem = val),
                      decoration: InputDecoration(
                        labelText: "Type of Problem",
                        prefixIcon:
                            Icon(Icons.warning, color: Colors.green),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  IconButton(
                    icon: Icon(Icons.camera_alt, color: Colors.green, size: 32),
                    onPressed: _pickImage,
                  ),
                ],
              ),
              if (_imageFile != null) ...[
                SizedBox(height: 10),
                Image.file(_imageFile!, height: 150),
              ],

              SizedBox(height: 15),
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Describe the Problem",
                  prefixIcon: Icon(Icons.description, color: Colors.green),
                ),
              ),
              SizedBox(height: 25),

              // Submit button
              ElevatedButton.icon(
                icon: Icon(Icons.send, color: Colors.white),
                label: Text("Submit Report"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  textStyle:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (selectedProblem == null ||
                      nameController.text.isEmpty ||
                      addressController.text.isEmpty ||
                      descriptionController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text("Please fill all fields!"),
                      backgroundColor: Colors.red,
                    ));
                    return;
                  }

                  await FirebaseFirestore.instance
                      .collection("leakage_reports")
                      .add({
                    "name": nameController.text,
                    "address": addressController.text,
                    "problemType": selectedProblem,
                    "description": descriptionController.text,
                    "userId": FirebaseAuth.instance.currentUser?.uid,
                    "timestamp": FieldValue.serverTimestamp(),
                  });

                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text("✅ Submitted"),
                      content: Text("Report submitted successfully!"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text("OK"),
                        )
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

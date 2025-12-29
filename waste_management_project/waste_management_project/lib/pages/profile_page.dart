// profile_page.dart
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? user;
  bool _uploading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
  }

  String getUserName() {
    if (user == null) return "User";
    if (user!.displayName != null && user!.displayName!.isNotEmpty) {
      return user!.displayName!;
    } else if (user!.email != null && user!.email!.isNotEmpty) {
      return user!.email!.split('@')[0];
    } else {
      return "User";
    }
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 80, maxWidth: 800);
      if (picked == null) return; // user cancelled

      setState(() => _uploading = true);

      final file = File(picked.path);
      final uid = user?.uid;
      if (uid == null) throw Exception("User not logged in.");

      final storageRef = FirebaseStorage.instance.ref().child('profile_pictures/$uid.jpg');

      // upload
      final uploadTask = storageRef.putFile(file);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // update Firebase Auth photoURL
      await user!.updatePhotoURL(downloadUrl);
      // refresh local user object
      await user!.reload();
      user = FirebaseAuth.instance.currentUser;

      setState(() => _uploading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Profile photo updated."), backgroundColor: Colors.green),
      );
    } catch (e) {
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error uploading image: $e"), backgroundColor: Colors.red),
      );
    }
  }

  // show options to pick camera or gallery
  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text('Take Photo (Camera)'),
              onTap: () {
                Navigator.of(context).pop();
                _pickAndUploadImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickAndUploadImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.close),
              title: Text('Cancel'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final photoUrl = user?.photoURL;
    if (_uploading) {
      return CircleAvatar(
        radius: 50,
        backgroundColor: Colors.green.shade400,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    } else if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        radius: 50,
        backgroundColor: Colors.green.shade400,
        backgroundImage: NetworkImage(photoUrl),
      );
    } else {
      return CircleAvatar(
        radius: 50,
        backgroundColor: Colors.green.shade400,
        child: Icon(Icons.person, size: 50, color: Colors.white),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // refresh user in case it changed
    user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("User Profile"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  _buildAvatar(),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: InkWell(
                      onTap: _showImageSourceActionSheet,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.camera_alt, color: Colors.green),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Text("Name: ${getUserName()}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("Email: ${user?.email ?? 'No Email'}", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("User ID: ${user?.uid ?? 'N/A'}", style: TextStyle(fontSize: 16)),
            SizedBox(height: 24),

            // optional: let user edit displayName
            ElevatedButton.icon(
              onPressed: () async {
                final controller = TextEditingController(text: user?.displayName ?? '');
                final res = await showDialog<String?>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text("Edit Name"),
                    content: TextField(
                      controller: controller,
                      decoration: InputDecoration(labelText: "Name"),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text("Cancel")),
                      TextButton(onPressed: () => Navigator.of(ctx).pop(controller.text.trim()), child: Text("Save")),
                    ],
                  ),
                );
                if (res != null && res.isNotEmpty) {
                  try {
                    await user!.updateDisplayName(res);
                    await user!.reload();
                    setState(() {
                      user = FirebaseAuth.instance.currentUser;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Name updated"), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error updating name: $e"), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              icon: Icon(Icons.edit),
              label: Text("Edit Display Name"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class EcoHubPage extends StatefulWidget {
  @override
  _EcoHubPageState createState() => _EcoHubPageState();
}

class _EcoHubPageState extends State<EcoHubPage> {
  // Community Tips
  final TextEditingController _tipController = TextEditingController();

  // Educational Video Upload
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  File? _videoFile;

  // Pick Video from Gallery
  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _videoFile = File(pickedFile.path));
    }
  }

  // Upload Video to Firebase Storage + Firestore
  Future<void> _uploadVideo() async {
    if (_videoFile == null || _titleController.text.isEmpty) return;
    try {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = FirebaseStorage.instance.ref().child('videos/$fileName.mp4');
      await ref.putFile(_videoFile!);
      String videoURL = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('educational_content').add({
        'title': _titleController.text,
        'description': _descriptionController.text,
        'type': 'video',
        'url': videoURL,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _titleController.clear();
      _descriptionController.clear();
      setState(() => _videoFile = null);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Video uploaded successfully!"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  // Launch URL for video
  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Eco Hub"), backgroundColor: Colors.green),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              // 1️⃣ Community Tip Section
              Card(
                elevation: 3,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Share an Eco-Friendly Tip", style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      TextField(
                        controller: _tipController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: "Write your tip here...",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () async {
                          if (_tipController.text.isNotEmpty) {
                            await FirebaseFirestore.instance.collection('community_tips').add({
                              'tip': _tipController.text,
                              'timestamp': FieldValue.serverTimestamp(),
                            });
                            _tipController.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Tip shared successfully!"), backgroundColor: Colors.green),
                            );
                          }
                        },
                        child: Text("Share Tip"),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // 2️⃣ Community Tips List
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('community_tips')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                  final tips = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: tips.length,
                    itemBuilder: (context, index) {
                      final tip = tips[index]['tip'];
                      return Card(
                        child: ListTile(
                          leading: Icon(Icons.eco, color: Colors.green),
                          title: Text(tip),
                        ),
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 20),

              // 3️⃣ Upload Educational Video
              Card(
                elevation: 3,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Upload Educational Video", style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(labelText: "Video Title"),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        decoration: InputDecoration(labelText: "Description"),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _pickVideo,
                            icon: Icon(Icons.video_library),
                            label: Text("Pick Video"),
                          ),
                          SizedBox(width: 10),
                          _videoFile != null ? Text("Video selected") : Text("No video selected"),
                        ],
                      ),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _uploadVideo,
                        child: Text("Upload Video"),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // 4️⃣ Display Existing Educational Videos
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('educational_content')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                  final contents = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: contents.length,
                    itemBuilder: (context, index) {
                      final content = contents[index];
                      if (content['type'] != 'video') return SizedBox.shrink();

                      return Card(
                        child: ListTile(
                          title: Text(content['title']),
                          subtitle: Text(content['description']),
                          trailing: IconButton(
                            icon: Icon(Icons.play_circle_fill),
                            onPressed: () => _launchURL(content['url']),
                          ),
                        ),
                      );
                    },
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

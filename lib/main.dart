import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: UpdateVideoScreen(), // Renamed
  ));
}

// Renamed from UpdateProductScreen
class UpdateVideoScreen extends StatefulWidget {
  const UpdateVideoScreen({super.key});
  @override
  State<UpdateVideoScreen> createState() => _UpdateVideoScreenState();
}

// Renamed from _UpdateProductScreenState
class _UpdateVideoScreenState extends State<UpdateVideoScreen> {
  // Renamed controllers for clarity
  final TextEditingController _titleSearchController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();

  String _statusMessage = "";
  String? _docId; // This will store the ID of the video we found

  // This function finds the video and populates the fields
  Future<void> _searchVideo() async {
    final title = _titleSearchController.text.trim();
    if (title.isEmpty) {
      setState(() {
        _statusMessage = "Please enter a video title.";
        _docId = null;
      });
      return;
    }

    // Search the 'videos' collection
    final querySnapshot = await FirebaseFirestore.instance
        .collection('videos')
        .where('title', isEqualTo: title) // Search by title
        .get();

    if (querySnapshot.docs.isEmpty) {
      setState(() {
        _statusMessage = "Video not found.";
        _docId = null;
        _urlController.clear();
        _subjectController.clear();
      });
    } else {
      // A video was found!
      final video = querySnapshot.docs.first;
      setState(() {
        _docId = video.id; // <-- CRITICAL: Save the document's ID
        // Fill the text fields with the data from Firestore
        _urlController.text = video['url'].toString();
        _subjectController.text = video['subject'].toString();
        _statusMessage = "Video loaded successfully. You can update it now.";
      });
    }
  }

  // This function updates the video in Firestore
  Future<void> _updateVideo() async {
    if (_docId == null) {
      setState(() {
        _statusMessage = "Please search for a video first.";
      });
      return;
    }

    // Get the new values from the text fields
    final newUrl = _urlController.text.trim();
    final newSubject = _subjectController.text.trim();

    // Basic validation
    if (newUrl.isEmpty || newSubject.isEmpty) {
      setState(() {
        _statusMessage = "Please enter a valid URL and Subject.";
      });
      return;
    }

    // Use the saved _docId to update the specific document
    await FirebaseFirestore.instance
        .collection('videos') // Go to the 'videos' collection
        .doc(_docId) // Find the exact document by its ID
        .update({
      'url': newUrl, // Update the 'url' field
      'subject': newSubject, // Update the 'subject' field
    });

    setState(() {
      _statusMessage = "Video updated successfully!";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Update Video Details"), // Changed title
        backgroundColor: Colors.blue, // Changed color
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          // Kept SingleChildScrollView for scrolling
          child: Column(
            children: [
              // --- Search Section ---
              TextField(
                controller: _titleSearchController, // Search controller
                decoration: const InputDecoration(
                  labelText: "Enter video title to search",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _searchVideo, // Call search function
                child: const Text("Search"),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 20),

              // --- Update Section ---
              TextField(
                controller: _urlController, // URL controller
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: "Video URL", // Updated label
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subjectController, // Subject controller
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: "Subject", // Updated label
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _updateVideo, // Call update function
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("Update"),
              ),
              const SizedBox(height: 20),

              // --- Status Message ---
              Text(
                _statusMessage,
                style: TextStyle(
                    color: _statusMessage.contains("not") ||
                            _statusMessage.contains("Please")
                        ? Colors.red
                        : Colors.green,
                    fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // Import to check for web platform
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'comparison_details_screen.dart';

class ProgressTrackingScreen extends StatefulWidget {
  const ProgressTrackingScreen({super.key});

  @override
  _ProgressTrackingScreenState createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen> {
  XFile? _imageFile;
  bool _isAnalyzing = false;
  bool _showResults = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: source);

      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
          _isAnalyzing = true;
          _showResults = false;
        });

        await Future.delayed(const Duration(seconds: 3));

        setState(() {
          _isAnalyzing = false;
          _showResults = true;
        });
      }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // --- NEW WIDGET TO HANDLE WEB vs MOBILE IMAGE DISPLAY ---
  Widget _platformAwareImage(XFile file) {
    if (kIsWeb) {
      // On web, the path is a URL, so we use Image.network
      return Image.network(file.path, fit: BoxFit.cover);
    } else {
      // On mobile, the path is a local file path
      return Image.file(File(file.path), fit: BoxFit.cover);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Tracking"),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildImagePicker(),
            const SizedBox(height: 24),
            if (_isAnalyzing)
              _buildAnalyzingIndicator(),
            if (_showResults)
              _buildProgressPhotos(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickImage(ImageSource.camera),
          child: Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(20),
            ),
            child: _imageFile == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 60, color: Colors.grey[600]),
                      const SizedBox(height: 8),
                      Text("Tap to capture a photo", style: TextStyle(color: Colors.grey[600])),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    // --- UPDATED to use the platform-aware widget ---
                    child: _platformAwareImage(_imageFile!),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_enhance),
            label: const Text("Take New Photo"),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.gallery),
            icon: const Icon(Icons.upload_file),
            label: const Text("Upload From Gallery"),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzingIndicator() {
     return const Card(
      color: Color(0xFF1F1F1F),
      child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.orange),
            SizedBox(width: 20),
            Text("Analyzing your progress...", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressPhotos() {
    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your Progress Photos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildPhotoCard("Current Photo (Today)", _imageFile),
            const SizedBox(height: 16),
            _buildPhotoCard("Future Prediction (1 Year)", null, isFuture: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ComparisonDetailsScreen()));
                },
                icon: const Icon(Icons.compare_arrows),
                label: const Text("View Comparison Details"),
                 style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(String title, XFile? file, {bool isFuture = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: Colors.grey[400])),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: isFuture
              ? Image.network(
                  'https://images.unsplash.com/photo-1581009137042-c552e485697a?q=80&w=2070&auto=format&fit=crop', // Static future image
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              // --- UPDATED to use the platform-aware widget ---
              : _platformAwareImage(file!),
        ),
      ],
    );
  }
}


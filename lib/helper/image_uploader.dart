import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ImageUploader {
  /// Picks an image from gallery and uploads it to Supabase Storage
  static Future<String?> pickAndUploadImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return null;

    try {
      final file = File(pickedFile.path);
      final uid = FirebaseAuth.instance.currentUser!.uid;

      // Unique filename to prevent overwrites
      final fileName =
          'profiles/${DateTime.now().millisecondsSinceEpoch}_$uid.jpg';

      // Upload to Supabase
      await Supabase.instance.client.storage
          .from('customer-profiles')
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      // Get public URL from Supabase
      final imageUrl = Supabase.instance.client.storage
          .from('customer-profiles')
          .getPublicUrl(fileName);

      return imageUrl; // Return public URL (frontend will save it to backend)
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error uploading image: $e')));
      return null;
    }
  }

  /// Sends the image URL to backend to store against the user's profile
  static Future<void> saveProfileImage(String imageUrl) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final response = await http.post(
      Uri.parse(
        'https://driver-reg-backend-working.onrender.com/customer-profile',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'uid': uid, 'profileImageUrl': imageUrl}),
    );

    if (response.statusCode == 200) {
      debugPrint("✅ Profile image saved successfully");
    } else {
      debugPrint("❌ Failed to save profile image: ${response.body}");
    }
  }

  /// Fetches the profile image URL from backend
  static Future<String?> fetchProfileImage() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    try {
      final response = await http.get(
        Uri.parse(
          'https://driver-reg-backend-working.onrender.com/customer-profile/$uid',
        ),
      );

      debugPrint("📡 Backend response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true &&
            data['profile'] != null &&
            data['profile']['profile_image_url'] != null) {
          return data['profile']['profile_image_url'];
        }
        return null;
      } else {
        debugPrint("❌ Failed to fetch profile image: ${response.body}");
        return null;
      }
    } catch (e) {
      debugPrint("Error fetching profile image: $e");
      return null;
    }
  }
}

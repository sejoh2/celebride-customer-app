// lib/services/notification_service.dart

import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  final String baseUrl =
      'https://driver-reg-backend-working.onrender.com'; // Or production URL

  Future<void> notifyDriver({
    required int driverId,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    try {
      final payload = {
        "driverId": driverId,
        "title": title,
        "priority": "high",
        "body": body,
        "data": data,
      };

      // ✅ Print full payload for debugging
      print("📤 Sending notification payload: ${jsonEncode(payload)}");

      final response = await http.post(
        Uri.parse('$baseUrl/notify-driver'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        print("✅ Notification sent: ${response.body}");
      } else {
        print("❌ Failed to send notification: ${response.body}");
      }
    } catch (e) {
      print("❌ Exception in notifyDriver: $e");
    }
  }

  Future<String?> fetchDriverUid(int driverId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/drivers/$driverId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['driver'] != null) {
          return data['driver']['uid'];
        }
      }
      return null;
    } catch (e) {
      print("❌ Exception fetching driver UID: $e");
      return null;
    }
  }

  // Future<void> saveNotificationToDB({
  //   required String driverUid,
  //   required String title,
  //   required String pickupLocation,
  //   required String destination,
  //   required String imageUrl,
  //   required String customerName,
  // }) async {
  //   try {
  //     final payload = {
  //       "driverUid": driverUid,
  //       "title": title,
  //       "pickupLocation": pickupLocation,
  //       "destination": destination,
  //       "imageUrl": imageUrl,
  //       "customerName": customerName,
  //     };

  //     print("📤 Saving notification to DB: ${jsonEncode(payload)}");

  //     final response = await http.post(
  //       Uri.parse('$baseUrl/driver-notifications'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(payload),
  //     );

  //     if (response.statusCode == 201) {
  //       print("✅ Notification saved in DB: ${response.body}");
  //     } else {
  //       print("❌ Failed to save notification: ${response.body}");
  //     }
  //   } catch (e) {
  //     print("❌ Exception saving notification to DB: $e");
  //   }
  // }

  Future<String?> fetchCustomerImageUrl(String customerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/customer-profile/$customerId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true &&
            data['profile'] != null &&
            data['profile']['profile_image_url'] != null) {
          return data['profile']['profile_image_url'];
        }
        return null;
      } else {
        print("❌ Failed to fetch imageUrl: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Exception fetching imageUrl: $e");
      return null;
    }
  }

  Future<void> notifyDriverWithRideRequest({
    required int driverId,
    required String pickup,
    required String destination,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final customerId = user?.uid; // ✅ use UID from Firebase as DB key
    final customerName = user?.displayName ?? "No name set";

    // ✅ fetch imageUrl from DB
    final customerImageUrl =
        await fetchCustomerImageUrl(customerId ?? '') ?? '';
    // ✅ fetch driver UID
    final driverUid = await fetchDriverUid(driverId);

    print("📸 Using customer image URL: $customerImageUrl");

    await notifyDriver(
      driverId: driverId,
      title: "New Ride Request",
      body: "You have a new ride request from $customerName",
      data: {
        "rideId": "123", // replace with real ride ID if available
        "customerName": customerName,
        "pickup": pickup,
        "destination": destination,
        "imageUrl": customerImageUrl,
        if (driverUid != null) "driverUid": driverUid,
      },
    );

    // // ✅ Save notification in DB for driver’s notification page
    // final driverUid = await fetchDriverUid(driverId);

    // if (driverUid != null) {
    //   await saveNotificationToDB(
    //     driverUid: driverUid,
    //     title: "New Ride Request",
    //     pickupLocation: pickup,
    //     destination: destination,
    //     imageUrl: customerImageUrl,
    //     customerName: customerName,
    //   );
    // } else {
    //   print("❌ Could not fetch driver UID for driverId: $driverId");
    // }
  }
}

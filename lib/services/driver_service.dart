import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Driver/driver_model.dart';

class DriverService {
  static List<Driver>? _cachedDrivers;

  static Future<List<Driver>> fetchDrivers({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedDrivers != null) {
      // ✅ Return cached list if available and no refresh requested
      return _cachedDrivers!;
    }

    final url = Uri.parse(
      'https://driver-reg-backend-working.onrender.com/drivers',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final drivers = data.map((json) => Driver.fromJson(json)).toList();

      // ✅ Cache the result
      _cachedDrivers = drivers;
      return drivers;
    } else {
      throw Exception('Failed to load drivers');
    }
  }

  static void clearCache() {
    _cachedDrivers = null;
  }
}

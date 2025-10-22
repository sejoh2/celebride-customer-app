// ride_estimator.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

const String googleApiKey =
    'AIzaSyBXTQtLFE-La11FNsc8aen-EFWd99zqezM'; // Replace with real one

class RideEstimateWidget extends StatefulWidget {
  final String pickup;
  final String destination;
  final Function(String distance, String duration, String price)?
  onEstimateComplete;

  const RideEstimateWidget({
    Key? key,
    required this.pickup,
    required this.destination,
    this.onEstimateComplete,
  }) : super(key: key);

  @override
  State<RideEstimateWidget> createState() => _RideEstimateWidgetState();
}

class _RideEstimateWidgetState extends State<RideEstimateWidget> {
  String _distance = '...';
  String _duration = '...';
  String _price = '...';

  @override
  void initState() {
    super.initState();
    _getEstimate();
  }

  Future<void> _getEstimate() async {
    LatLng? start = await _getLatLng(widget.pickup);
    LatLng? end = await _getLatLng(widget.destination);

    if (start == null || end == null) return;

    final url =
        'https://maps.googleapis.com/maps/api/distancematrix/json?origins=${start.latitude},${start.longitude}&destinations=${end.latitude},${end.longitude}&key=$googleApiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['rows'] != null &&
          data['rows'].isNotEmpty &&
          data['rows'][0]['elements'] != null &&
          data['rows'][0]['elements'].isNotEmpty &&
          data['rows'][0]['elements'][0]['status'] == 'OK') {
        final elements = data['rows'][0]['elements'][0];
        final distance = elements['distance']['text'];
        final duration = elements['duration']['text'];
        final distanceValue = elements['distance']['value']; // meters
        final price = _calculatePrice(distanceValue);

        setState(() {
          _distance = distance;
          _duration = duration;
          _price = price;
        });

        // Send back the values
        if (widget.onEstimateComplete != null) {
          widget.onEstimateComplete!(_distance, _duration, _price);
        }
      } else {
        print('⚠️ Distance Matrix returned no valid data: ${data.toString()}');
      }
    } else {
      print('❌ HTTP request failed with status: ${response.statusCode}');
    }
  }

  Future<LatLng?> _getLatLng(String address) async {
    try {
      List<Location> locations = await locationFromAddress('$address, Kenya');
      if (locations.isNotEmpty) {
        return LatLng(locations[0].latitude, locations[0].longitude);
      }
    } catch (e) {
      print('Geocoding failed for $address: $e');
    }
    return null;
  }

  String _calculatePrice(int distanceInMeters) {
    double km = distanceInMeters / 1000.0;
    double perKmRate = 100.0;
    return 'Ksh ${km * perKmRate ~/ 1}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const Text(
                  'Distance',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(_distance, style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            Column(
              children: [
                const Text(
                  'EST Time',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(_duration, style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            Column(
              children: [
                const Text(
                  'EST Price',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(_price, style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SchedulehistoryPage extends StatefulWidget {
  final String? userId;
  const SchedulehistoryPage({super.key, this.userId});

  @override
  State<SchedulehistoryPage> createState() => _SchedulehistoryPageState();
}

class _SchedulehistoryPageState extends State<SchedulehistoryPage> {
  List<Map<String, dynamic>> _rides = [];
  bool _isLoading = true;
  late final String _userId;

  @override
  void initState() {
    super.initState();

    final userId = widget.userId ?? FirebaseAuth.instance.currentUser?.uid;

    if (userId == null || userId.isEmpty) {
      print('❌ No user ID available. Skipping fetch.');
      _isLoading = false;
      return;
    }

    _userId = userId;
    _fetchScheduledRides();
  }

  Future<void> _fetchScheduledRides() async {
    final url = Uri.parse(
      'https://driver-reg-backend-working.onrender.com/scheduled-rides?userId=$_userId',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        if (!mounted) return; // 👈 prevent setState after dispose

        setState(() {
          _rides = data
              .map<Map<String, dynamic>>((e) => e as Map<String, dynamic>)
              .toList();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load rides');
      }
    } catch (e) {
      print('Error: $e');

      if (!mounted) return; // 👈 prevent setState after dispose

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Schedule History'), centerTitle: true),
      backgroundColor: Colors.grey.shade300,
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _rides.isEmpty
          ? Center(child: Text('No scheduled rides yet'))
          : ListView.builder(
              itemCount: _rides.length,
              itemBuilder: (context, index) {
                final ride = _rides[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      border: Border.all(
                        color: Colors.grey.shade400,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_month),
                            const SizedBox(width: 8),
                            Text('Date and Time: ${ride['datetime']}'),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.person),
                            const SizedBox(width: 8),
                            Text('Driver Name: ${ride['driver_name'] ?? ''}'),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.directions_car_filled),
                            const SizedBox(width: 8),
                            Text(
                              'Vehicle Name and Model: ${ride['car'] ?? ''}',
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.numbers),
                            const SizedBox(width: 8),
                            Text('Vehicle Plate: ${ride['plate'] ?? ''}'),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.pin_drop),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'PickUp Location: ${ride['pickup'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.pin_drop),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Destination: ${ride['destination'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.route),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'EST Distance: ${ride['distance'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.access_time),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'EST_Time: ${ride['est_time'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.attach_money),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'EST_Price: ${ride['price'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Icon(Icons.payment),
                            const SizedBox(width: 8),
                            Text('Payment Method: ${ride['payment'] ?? ''}'),

                            Spacer(),

                            Text('Ride Status: ${ride['status'] ?? ''}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

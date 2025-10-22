import 'package:celeb_ride/pages/schedulehistory_page.dart';
import 'package:celeb_ride/services/driver_service.dart';
import 'package:celeb_ride/Driver/driver_tile.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:celeb_ride/Driver/driver_model.dart'; // ✅ Make sure to import the model

class ReservePage extends StatefulWidget {
  final TextEditingController reservesearchController;
  const ReservePage({super.key, required this.reservesearchController});

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  TextEditingController get reservesearchController =>
      widget.reservesearchController;

  late Future<List<Driver>> futureDrivers;

  @override
  void initState() {
    super.initState();
    futureDrivers = DriverService.fetchDrivers(); // This uses the cache
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;

    if (isCurrent) {
      setState(() {
        futureDrivers = DriverService.fetchDrivers(); // Cached or fresh
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reserve your Ride'),
        centerTitle: true,
        backgroundColor: Colors.grey.shade300,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SchedulehistoryPage(
                      userId: FirebaseAuth.instance.currentUser!.uid,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.history),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade300,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefreshIndicator(
            onRefresh: () async {
              DriverService.clearCache();
              setState(() {
                futureDrivers = DriverService.fetchDrivers(forceRefresh: true);
              });
            },
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ✅ Info Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'These drivers accept scheduled reservations. Book in advance!',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ✅ Search Bar
                  MyTextField(
                    hintText: 'search',
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                    obscureText: false,
                    controller: reservesearchController,
                  ),

                  const SizedBox(height: 20),

                  // ✅ FutureBuilder for Reservation Drivers
                  FutureBuilder<List<Driver>>(
                    future: futureDrivers,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        // ✅ Show shimmer loading tiles
                        return Column(
                          children: List.generate(
                            4,
                            (index) => const Padding(
                              padding: EdgeInsets.only(bottom: 20),
                              child: DriverTile(
                                imagepath: '',
                                name: '',
                                subname: '',
                                isOnline: false,
                                carimage: '',
                                carname: '',
                                estimatetime: '',
                                text: '',
                                icon: Icons.calendar_today,
                                isLoading: true,
                                onTap: null,
                              ),
                            ),
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      // ✅ Filter reservation drivers
                      final filteredDrivers = snapshot.data!
                          .where(
                            (driver) => driver.tasks.contains('Reservation'),
                          )
                          .toList();

                      return Column(
                        children: filteredDrivers.map((driver) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: DriverTile(
                              imagepath: driver.imagepath,
                              name: driver.name,
                              subname: driver.subname,
                              isOnline: driver.isOnline,
                              carimage: driver.carimage,
                              carname: driver.carname,
                              icon: Icons.calendar_today,
                              estimatetime:
                                  'open', // since it's for reservation
                              text: 'Schedule Ride',
                              isLoading: false,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/ConfirmScheduleRidePage',
                                  arguments: {
                                    'carimage': driver.carimage,
                                    'imagepath': driver.imagepath,
                                    'name': driver.name,
                                    'carname': driver.carname,
                                    'plate': driver.plate,
                                  },
                                );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

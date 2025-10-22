import 'package:celeb_ride/services/driver_service.dart';
import 'package:celeb_ride/Driver/driver_tile.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:celeb_ride/Driver/driver_model.dart';

class TaxiPage extends StatefulWidget {
  final TextEditingController searchController;
  final Function(int)? onTabChange; // optional
  final ValueNotifier<String?>? profilePicNotifier;
  const TaxiPage({
    super.key,
    required this.searchController,
    this.onTabChange,
    this.profilePicNotifier,
  });

  @override
  State<TaxiPage> createState() => _TaxiPageState();
}

class _TaxiPageState extends State<TaxiPage> {
  TextEditingController get searchController => widget.searchController;

  late Future<List<Driver>> futureDrivers;

  String? profileImageUrl;
  bool isLoadingProfile = true;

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
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "No name set";
    final nameParts = displayName.trim().split(' ');
    final lastName = nameParts.isNotEmpty ? nameParts.last : '';

    return Scaffold(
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
                  // === GREETING HEADER ===
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          widget.onTabChange?.call(
                            3,
                          ); // 3 = ProfilePage tab index in MainLayout
                          ;
                        },
                        child: Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: widget.profilePicNotifier != null
                              ? ValueListenableBuilder<String?>(
                                  valueListenable: widget.profilePicNotifier!,
                                  builder: (context, value, _) {
                                    if (value == null || value.isEmpty) {
                                      return Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.grey[700],
                                      );
                                    }
                                    return Image.network(
                                      value,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              : Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey[700],
                                ),
                        ),
                      ),

                      const SizedBox(width: 10),
                      Column(
                        children: [
                          Text(
                            'Welcome $lastName',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Select your Ride',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // === SEARCH FIELD ===
                  MyTextField(
                    hintText: 'search',
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                    obscureText: false,
                    controller: searchController,
                  ),

                  const SizedBox(height: 20),

                  // ✅ FUTUREBUILDER TO LOAD DRIVERS
                  RefreshIndicator(
                    onRefresh: () async {
                      DriverService.clearCache();
                      setState(() {
                        futureDrivers = DriverService.fetchDrivers(
                          forceRefresh: true,
                        );
                      });
                    },
                    child: FutureBuilder<List<Driver>>(
                      future: futureDrivers,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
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
                                  icon: Icons.access_time,
                                  isLoading:
                                      true, // ✅ This triggers shimmer inside DriverTile
                                  onTap: null,
                                ),
                              ),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text('Error: ${snapshot.error}'),
                          );
                        }

                        // ✅ FILTER FOR 'Taxi' TASKS ONLY
                        final filteredDrivers = snapshot.data!
                            .where((driver) => driver.tasks.contains('Taxi'))
                            .toList();

                        // ✅ RETURN COLUMN OF DRIVER TILES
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
                                icon: Icons.access_time,
                                estimatetime: driver.estimatetime,
                                text: 'Request Now',
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/ConfirmRequestRidePage',
                                    arguments: {
                                      'carimage': driver.carimage,
                                      'imagepath': driver.imagepath,
                                      'name': driver.name,
                                      'carname': driver.carname,
                                      'plate': driver.plate,
                                      'id': driver.id,
                                      'profilePicNotifier':
                                          widget.profilePicNotifier,
                                    },
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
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

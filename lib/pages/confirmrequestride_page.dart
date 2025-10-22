import 'package:app_settings/app_settings.dart';
import 'package:celeb_ride/components/my_button.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:google_place/google_place.dart';
import 'package:http/http.dart' as http;
import 'package:celeb_ride/services/notification_service.dart';
import 'dart:convert';

class ConfirmRequestRidePage extends StatefulWidget {
  final ValueNotifier<String?>? profilePicNotifier;
  final String? customerImageUrl;
  const ConfirmRequestRidePage({
    super.key,
    this.profilePicNotifier,
    this.customerImageUrl,
  });

  @override
  State<ConfirmRequestRidePage> createState() => _ConfirmRequestRidePageState();
}

class _ConfirmRequestRidePageState extends State<ConfirmRequestRidePage> {
  final pickController = TextEditingController();
  final dropController = TextEditingController();
  bool _isLoadingLocation = true;
  String get customerImageUrl =>
      widget.profilePicNotifier?.value ?? "fallback-url-or-empty-string";

  GoogleMapController? _mapController;
  loc.LocationData? _currentLocation;
  loc.Location location = loc.Location();
  late GooglePlace googlePlace;

  List<LatLng> polylineCoordinates = [];
  Set<Polyline> _polylines = {};
  String _distance = '...';
  String _duration = '...';
  String _price = '...';
  static const String googleApiKey = 'AIzaSyCat53qj5g80eKzssnaSjl_t-uSKf5LUZc';

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    googlePlace = GooglePlace(googleApiKey);
  }

  void _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    final hasPermission = await _checkLocationPermission();

    if (!hasPermission) {
      setState(() => _isLoadingLocation = false);

      return;
    }

    try {
      final locData = await location.getLocation();
      setState(() {
        _currentLocation = locData;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to get location: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return false;
    }

    var permissionGranted = await location.hasPermission();

    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
    }

    if (permissionGranted == loc.PermissionStatus.deniedForever) {
      return false; // User selected "Don't ask again"
    }

    return permissionGranted == loc.PermissionStatus.granted;
  }

  LatLngBounds _getBounds(LatLng p1, LatLng p2) {
    return LatLngBounds(
      southwest: LatLng(
        p1.latitude < p2.latitude ? p1.latitude : p2.latitude,
        p1.longitude < p2.longitude ? p1.longitude : p2.longitude,
      ),
      northeast: LatLng(
        p1.latitude > p2.latitude ? p1.latitude : p2.latitude,
        p1.longitude > p2.longitude ? p1.longitude : p2.longitude,
      ),
    );
  }

  Future<void> _handleLocationSelection(
    TextEditingController controller,
  ) async {
    final result = await showSearch(
      context: context,
      delegate: PlaceAutocompleteDelegate(googlePlace),
    );
    if (result != null) controller.text = result;
  }

  Future<void> _drawRoute() async {
    try {
      final pickupAddress = '${pickController.text.trim()}, Kenya';
      final dropoffAddress = '${dropController.text.trim()}, Kenya';

      List<geo.Location> startLocations = await geo.locationFromAddress(
        pickupAddress,
      );
      List<geo.Location> endLocations = await geo.locationFromAddress(
        dropoffAddress,
      );

      if (startLocations.isEmpty || endLocations.isEmpty) {
        final missing = [
          if (startLocations.isEmpty) pickController.text,
          if (endLocations.isEmpty) dropController.text,
        ].join(' or ');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Could not locate: $missing. Try being more specific.",
            ),
          ),
        );
        return;
      }

      LatLng start = LatLng(
        startLocations[0].latitude,
        startLocations[0].longitude,
      );
      LatLng end = LatLng(endLocations[0].latitude, endLocations[0].longitude);

      PolylinePoints polylinePoints = PolylinePoints();
      PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey,
        PointLatLng(start.latitude, start.longitude),
        PointLatLng(end.latitude, end.longitude),
      );

      if (result.points.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No route found between these locations."),
          ),
        );
        return;
      }

      polylineCoordinates.clear();
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }

      setState(() {
        _polylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.blue,
            width: 5,
            points: polylineCoordinates,
          ),
        };
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(_getBounds(start, end), 100),
      );
      await _getDistanceAndDuration(start, end);

      final args = ModalRoute.of(context)!.settings.arguments as Map;
      final driverId = args['id']; // 👈 must be passed via Navigator
      await NotificationService().notifyDriverWithRideRequest(
        driverId: driverId,
        pickup: pickController.text,
        destination: dropController.text,
      );
      print(customerImageUrl);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to draw route. Please check the locations."),
        ),
      );
    }
  }

  Future<void> _getDistanceAndDuration(LatLng start, LatLng end) async {
    final url =
        'https://maps.googleapis.com/maps/api/distancematrix/json?origins=${start.latitude},${start.longitude}&destinations=${end.latitude},${end.longitude}&key=$googleApiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['rows'][0]['elements'][0]['status'] == 'OK') {
        final distanceText = data['rows'][0]['elements'][0]['distance']['text'];
        final durationText = data['rows'][0]['elements'][0]['duration']['text'];
        final distanceValue =
            data['rows'][0]['elements'][0]['distance']['value']; // in meters

        setState(() {
          _distance = distanceText;
          _duration = durationText;
          _price = _calculatePrice(distanceValue); // price based on distance
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Distance Matrix API failed: ${response.body}")),
      );
    }
  }

  String _calculatePrice(int distanceInMeters) {
    double km = distanceInMeters / 1000.0;

    double perKmRate = 100.0;
    double total = (km * perKmRate);
    return 'Ksh ${total.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final carimage = args['carimage'] as String;
    final imagepath = args['imagepath'] as String;
    final name = args['name'] as String;
    final carname = args['carname'] as String;
    final plate = args['plate'] as String;

    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(title: const Text('Confirm Ride Request')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 200,
              width: double.infinity,
              child: _isLoadingLocation
                  ? const Center(child: CircularProgressIndicator())
                  : _currentLocation == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Failed to get location."),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () async {
                            bool hasPermission =
                                await _checkLocationPermission();

                            if (hasPermission) {
                              _getCurrentLocation();
                            } else {
                              // Guide user to settings if permanently denied
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Location permission is permanently denied. Enable it from app settings.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Settings',
                                    onPressed: () {
                                      AppSettings.openAppSettings(); // ✅ opens app settings
                                      // opens settings
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text("Retry"),
                        ),
                      ],
                    )
                  : GoogleMap(
                      onMapCreated: (controller) => _mapController = controller,
                      initialCameraPosition: CameraPosition(
                        target: LatLng(
                          _currentLocation!.latitude!,
                          _currentLocation!.longitude!,
                        ),
                        zoom: 15,
                      ),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      polylines: _polylines,
                    ),
            ),

            const SizedBox(height: 20),

            Image.network(
              carimage,
              width: double.infinity,
              height: 150,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.car_crash, size: 100),
            ),

            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),

              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 70,
                        width: 70,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          image: DecorationImage(
                            image: NetworkImage(imagepath),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                carname,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '|',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(width: 5),

                              Text(
                                plate,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () => _handleLocationSelection(pickController),
                    child: AbsorbPointer(
                      child: MyTextField(
                        hintText: 'Pick Up Location',
                        prefixIcon: Icon(Icons.pin_drop),
                        obscureText: false,
                        controller: pickController,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: () => _handleLocationSelection(dropController),
                    child: AbsorbPointer(
                      child: MyTextField(
                        hintText: 'Destination',
                        prefixIcon: Icon(Icons.pin_drop),
                        obscureText: false,
                        controller: dropController,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text(
                            'Distance',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _distance,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            'EST Time',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _duration,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            'EST Price',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _price,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  MyButton(
                    text: 'Confirm Request',
                    onTap: () {
                      if (pickController.text.isNotEmpty &&
                          dropController.text.isNotEmpty) {
                        _drawRoute();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter both pickup and destination locations',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceAutocompleteDelegate extends SearchDelegate<String> {
  final GooglePlace googlePlace;

  PlaceAutocompleteDelegate(this.googlePlace);

  Future<List<AutocompletePrediction>> fetchPredictions(String query) async {
    final result = await googlePlace.autocomplete.get(
      query,
      components: [Component("country", "ke")],
    );
    return result?.predictions ?? [];
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) return Container();

    return FutureBuilder<List<AutocompletePrediction>>(
      future: fetchPredictions(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No suggestions found."));
        }

        final predictions = snapshot.data!;
        return ListView.builder(
          itemCount: predictions.length,
          itemBuilder: (context, index) {
            final suggestion = predictions[index];
            return ListTile(
              title: Text(suggestion.description ?? ''),
              onTap: () => close(context, suggestion.description ?? ''),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) => Container();

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () {
        query = '';
        showSuggestions(context);
      },
    ),
  ];

  @override
  Widget buildLeading(BuildContext context) => const BackButton();
}

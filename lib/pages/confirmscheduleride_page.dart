import 'package:celeb_ride/components/my_button.dart';
import 'package:celeb_ride/components/my_text_field.dart';
import 'package:celeb_ride/utils/ride_estimator.dart';
import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:google_place/google_place.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';

class ConfirmscheduleridePage extends StatefulWidget {
  const ConfirmscheduleridePage({super.key});

  @override
  State<ConfirmscheduleridePage> createState() =>
      _ConfirmscheduleridePageState();
}

List<Map<String, dynamic>> scheduledRides = [];

class _ConfirmscheduleridePageState extends State<ConfirmscheduleridePage> {
  final pasnameController = TextEditingController();
  final pasnoController = TextEditingController();
  final pickController = TextEditingController();
  final destinationController = TextEditingController();
  final datetimepickerController = TextEditingController();
  final FocusNode disabledFocusNode = FocusNode();

  String? selectedPayment;

  DateTime? _scheduledDateTime;
  bool _isCountdownStarted = false;
  Duration _timeLeft = Duration.zero;
  Timer? _countdownTimer;

  bool showEstimate = false;
  String? lastPickup;
  String? lastDestination;

  String? _finalDistance;
  String? _finalDuration;
  String? _finalPrice;

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (duration.inHours >= 24) {
      return '$days day${days > 1 ? 's' : ''} '
          '${hours.toString().padLeft(2, '0')}h '
          '${minutes.toString().padLeft(2, '0')}m '
          '${seconds.toString().padLeft(2, '0')}s';
    } else {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
  }

  late GooglePlace googlePlace;

  @override
  void initState() {
    super.initState();
    googlePlace = GooglePlace(
      "AIzaSyCat53qj5g80eKzssnaSjl_t-uSKf5LUZc",
    ); // Replace with real key
  }

  Future<void> _handleLocationSelection(
    TextEditingController controller,
  ) async {
    final result = await showSearch(
      context: context,
      delegate: PlaceAutocompleteDelegate(googlePlace),
    );
    if (result != null) controller.text = result;
    FocusScope.of(context).unfocus();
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
      appBar: AppBar(title: Text('Confirm Ride Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                carimage,
                width: double.infinity,
                height: 170,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.car_crash, size: 100),
              ),

              Row(
                children: [
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: NetworkImage(imagepath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(width: 5),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        carname,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      Text(
                        plate,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),

                  Spacer(),

                  Text(
                    '🟢 driver is online',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  Text(
                    '🔴 driver is offline',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                'Persender details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: MyTextField(
                      hintText: 'Enter name',
                      prefixIcon: Icon(Icons.person),
                      obscureText: false,
                      controller: pasnameController,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: MyTextField(
                      hintText: 'Phone number',
                      prefixIcon: Icon(Icons.call),
                      obscureText: false,
                      controller: pasnoController,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: () => _handleLocationSelection(pickController),
                child: AbsorbPointer(
                  child: MyTextField(
                    hintText: 'Pickup Location',
                    prefixIcon: Icon(Icons.pin_drop),
                    obscureText: false,
                    controller: pickController,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: () => _handleLocationSelection(destinationController),
                child: AbsorbPointer(
                  child: MyTextField(
                    hintText: 'Destination',
                    prefixIcon: Icon(Icons.pin_drop),
                    obscureText: false,
                    controller: destinationController,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: () async {
                  FocusScope.of(context).requestFocus(FocusNode());

                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (pickedDate != null) {
                    final TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );

                    if (pickedTime != null) {
                      final DateTime fullDateTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );

                      _scheduledDateTime = fullDateTime;

                      final formattedDate =
                          "${pickedDate.month}/${pickedDate.day}/${pickedDate.year}";
                      final formattedTime = pickedTime.format(context);

                      datetimepickerController.text =
                          "$formattedDate\n$formattedTime";

                      FocusScope.of(context).requestFocus(FocusNode());
                    }
                  }
                },
                child: AbsorbPointer(
                  child: MyTextField(
                    hintText: 'Pick Date and Time',
                    prefixIcon: Icon(Icons.calendar_month),
                    obscureText: false,
                    controller: datetimepickerController,
                    maxLines: 2,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField2<String>(
                value: selectedPayment,
                hint: Text(
                  'Select Payment Method',
                  style: TextStyle(color: Colors.grey[500]),
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.payment),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.grey.shade600),
                  ),
                ),

                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                items: ['M pesa', 'Airtel Money'].map((method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(method),
                  );
                }).toList(),

                onChanged: (value) {
                  setState(() {
                    selectedPayment = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              if (showEstimate &&
                  lastPickup != null &&
                  lastDestination != null &&
                  lastPickup!.isNotEmpty &&
                  lastDestination!.isNotEmpty)
                RideEstimateWidget(
                  pickup: lastPickup!,
                  destination: lastDestination!,
                  onEstimateComplete: (distance, duration, price) {
                    setState(() {
                      _finalDistance = distance;
                      _finalDuration = duration;
                      _finalPrice = price;
                    });
                  },
                ),

              const SizedBox(height: 10),

              MyButton(
                text: _isCountdownStarted
                    ? _formatDuration(_timeLeft)
                    : 'Confirm Reservation',
                onTap: () async {
                  if (pasnameController.text.trim().isEmpty ||
                      pasnoController.text.trim().isEmpty ||
                      pickController.text.trim().isEmpty ||
                      destinationController.text.trim().isEmpty ||
                      selectedPayment == null ||
                      _scheduledDateTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "All fields are required",
                          style: TextStyle(color: Colors.red),
                        ),
                        backgroundColor: Colors.black,
                      ),
                    );
                    return;
                  }

                  final now = DateTime.now();
                  final difference = _scheduledDateTime!.difference(now);

                  if (difference.isNegative) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Selected time is already in the past"),
                      ),
                    );
                    return;
                  }

                  // ✅ Show estimate and wait for values to load
                  setState(() {
                    lastPickup = pickController.text;
                    lastDestination = destinationController.text;
                    showEstimate = true;
                  });

                  // Wait briefly for RideEstimateWidget to update estimates
                  await Future.delayed(Duration(seconds: 2));

                  if (_finalDistance == null ||
                      _finalDuration == null ||
                      _finalPrice == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Please wait for ride estimate to load."),
                        backgroundColor: Colors.black,
                      ),
                    );
                    return;
                  }

                  final formattedDateTime =
                      "${_scheduledDateTime!.day}/${_scheduledDateTime!.month}/${_scheduledDateTime!.year} "
                      "${_scheduledDateTime!.hour.toString().padLeft(2, '0')}:${_scheduledDateTime!.minute.toString().padLeft(2, '0')}";

                  final currentUser = FirebaseAuth.instance.currentUser;
                  final userId = currentUser?.uid;

                  final response = await http.post(
                    Uri.parse(
                      'https://driver-reg-backend-working.onrender.com/scheduled-rides',
                    ),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'user_id': userId, // or actual user ID if available
                      'driver_name': name,
                      'car': carname,
                      'plate': plate,
                      'pickup': pickController.text,
                      'destination': destinationController.text,
                      'datetime': formattedDateTime,
                      'payment': selectedPayment,
                      'distance': _finalDistance,
                      'est_time': _finalDuration,
                      'price': _finalPrice,
                      'status': 'Pending',
                    }),
                  );

                  if (response.statusCode == 201) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Ride scheduled successfully"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Failed to schedule ride"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }

                  setState(() {
                    _isCountdownStarted = true;
                    _timeLeft = difference;
                  });

                  _countdownTimer?.cancel();
                  _countdownTimer = Timer.periodic(Duration(seconds: 1), (
                    timer,
                  ) {
                    final now = DateTime.now();
                    final diff = _scheduledDateTime!.difference(now);

                    if (diff.isNegative || diff == Duration.zero) {
                      timer.cancel();
                      setState(() {
                        _isCountdownStarted = false;
                      });
                    } else {
                      setState(() {
                        _timeLeft = diff;
                      });
                    }
                  });
                },
              ),

              const SizedBox(height: 5),

              Center(
                child: Text(
                  'You can cancel for free within 10 minutes of booking',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel(); // ⛔ Stop the timer to avoid memory leaks
    super.dispose(); // ✅ Always call super.dispose()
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

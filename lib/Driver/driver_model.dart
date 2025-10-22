class Driver {
  final int id;
  final String imagepath; // Will be driver_image_url from backend
  final String name;
  final String subname;
  final bool isOnline;
  final String carimage; // Will be car_image_url from backend
  final String carname;
  final String estimatetime;
  final String plate;
  final List<String> tasks;
  final String uid;

  Driver({
    required this.id,
    required this.imagepath,
    required this.name,
    required this.subname,
    required this.isOnline,
    required this.carimage,
    required this.carname,
    required this.estimatetime,
    required this.tasks,
    required this.plate,
    required this.uid,
  });

  // ✅ Add this factory constructor for backend parsing
  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'],
      imagepath: json['driver_image_url'] ?? '',
      name: json['name'] ?? '',
      subname: json['subname'] ?? '',
      isOnline: json['is_online'] ?? false,
      carimage: json['car_image_url'] ?? '',
      carname: json['car_name'] ?? '',
      plate: json['plate'] ?? '',
      tasks: List<String>.from(json['tasks'] ?? []),
      estimatetime: '25 min', // or any default/dynamic estimate logic
      uid: json['uid'] ?? '',
    );
  }
}

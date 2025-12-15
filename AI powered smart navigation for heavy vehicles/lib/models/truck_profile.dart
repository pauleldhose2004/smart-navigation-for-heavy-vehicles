class TruckProfile {
  final double height; // meters
  final double width; // meters
  final double length; // meters
  final double weight; // kg
  final String licensePlate;
  final String truckType;

  TruckProfile({
    required this.height,
    required this.width,
    required this.length,
    required this.weight,
    required this.licensePlate,
    required this.truckType,
  });

  Map<String, dynamic> toJson() {
    return {
      'height': height,
      'width': width,
      'length': length,
      'weight': weight,
      'licensePlate': licensePlate,
      'truckType': truckType,
    };
  }

  factory TruckProfile.fromJson(Map<String, dynamic> json) {
    return TruckProfile(
      height: json['height']?.toDouble() ?? 0.0,
      width: json['width']?.toDouble() ?? 0.0,
      length: json['length']?.toDouble() ?? 0.0,
      weight: json['weight']?.toDouble() ?? 0.0,
      licensePlate: json['licensePlate'] ?? '',
      truckType: json['truckType'] ?? '',
    );
  }
}

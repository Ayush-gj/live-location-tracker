class TransportModel {
  final String specialId;
  final String type;
  final String vehicleNumber;
  final String locationString;
  final double lat;
  final double lng;

  TransportModel({
    required this.specialId,
    required this.type,
    required this.vehicleNumber,
    required this.locationString,
    required this.lat,
    required this.lng,
  });

  factory TransportModel.fromJson(Map<String, dynamic> json) {
    return TransportModel(
      specialId: json['special_id'],
      type: json['type'],
      vehicleNumber: json['vehicle_number'],
      locationString: json['location_string'],
      lat: json['lat'].toDouble(),
      lng: json['lng'].toDouble(),
    );
  }
}
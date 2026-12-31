class Station {
  final String id;
  final String name;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final List<String> connectorTypes;
  final String chargingType;
  final num powerKw;
  final num pricePerKwh;
  final String availableTimings;
  final String userNotes;
  final int totalSlots;
  final int availableSlots;
  final String status;
  final double? distanceKm;

  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.connectorTypes,
    required this.chargingType,
    required this.powerKw,
    required this.pricePerKwh,
    required this.availableTimings,
    this.userNotes = '',
    required this.totalSlots,
    required this.availableSlots,
    required this.status,
    this.distanceKm,
  });

  factory Station.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>? ?? {};
    final connectors = json['connectorTypes'] as List<dynamic>? ?? [];
    final power = (json['powerKw'] as num?) ?? 0;
    final rawType = (json['chargingType'] ?? '').toString().trim();
    final inferredType = rawType.isNotEmpty
        ? rawType
        : power >= 100
            ? 'Ultra Fast'
            : power >= 50
                ? 'DC Fast'
                : 'AC Standard';

    return Station(
      id: (json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      latitude: (location['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (location['longitude'] as num?)?.toDouble() ?? 0.0,
      connectorTypes: connectors.map((c) => c.toString()).toList(),
      chargingType: inferredType,
      powerKw: power,
      pricePerKwh: (json['pricePerKwh'] as num?) ?? 0,
      availableTimings: (json['availableTimings'] ?? '24/7').toString(),
      userNotes: (json['userNotes'] ?? '').toString(),
      totalSlots: (json['totalSlots'] as num?)?.toInt() ?? 0,
      availableSlots: (json['availableSlots'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'Offline').toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:electrictrack_mobile/models/station.dart';

void main() {
  test('Station.fromJson parses API response correctly', () {
    final json = {
      '_id': 'abc123',
      'name': 'Electrictrack Hub',
      'address': '42 Race Course Road',
      'city': 'Coimbatore',
      'location': {'latitude': 11.0018, 'longitude': 76.9629},
      'connectorTypes': ['CCS2', 'Type 2'],
      'powerKw': 60,
      'pricePerKwh': 16,
      'totalSlots': 6,
      'availableSlots': 4,
      'status': 'Available',
      'distanceKm': 2.5,
    };

    final station = Station.fromJson(json);

    expect(station.id, 'abc123');
    expect(station.name, 'Electrictrack Hub');
    expect(station.city, 'Coimbatore');
    expect(station.connectorTypes, ['CCS2', 'Type 2']);
    expect(station.availableSlots, 4);
    expect(station.distanceKm, 2.5);
  });
}

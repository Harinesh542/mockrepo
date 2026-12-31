import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review.dart';
import '../models/station.dart';

class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _stationsKey = 'electrictrack_stations_v1';
  static const String _favoritesKey = 'electrictrack_favorites_v1';
  static const String _reviewsKey = 'electrictrack_reviews_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static final List<Map<String, dynamic>> _defaultStations = [
    {
      '_id': 'st-cbe-1',
      'name': 'Electrictrack Hub - Race Course',
      'address': '42 Race Course Road',
      'city': 'Coimbatore',
      'location': {'latitude': 11.0018, 'longitude': 76.9629},
      'connectorTypes': ['CCS2', 'Type 2'],
      'chargingType': 'DC Fast',
      'powerKw': 60,
      'pricePerKwh': 16,
      'availableTimings': '24/7',
      'userNotes': 'Covered parking with waiting lounge and restroom access.',
      'totalSlots': 6,
      'availableSlots': 4,
      'status': 'Available',
    },
    {
      '_id': 'st-cbe-2',
      'name': 'GreenVolt Plaza - RS Puram',
      'address': '18 DB Road, RS Puram',
      'city': 'Coimbatore',
      'location': {'latitude': 11.0079, 'longitude': 76.9498},
      'connectorTypes': ['Type 2', 'CHAdeMO'],
      'chargingType': 'AC Standard',
      'powerKw': 30,
      'pricePerKwh': 14,
      'availableTimings': '6:00 AM - 11:00 PM',
      'userNotes': 'Located behind the main plaza entrance. Peak hours 6–9 PM.',
      'totalSlots': 4,
      'availableSlots': 1,
      'status': 'Busy',
    },
    {
      '_id': 'st-cbe-3',
      'name': 'Highway ChargePoint - Avinashi',
      'address': 'NH 544 Bypass, Peelamedu',
      'city': 'Coimbatore',
      'location': {'latitude': 11.0283, 'longitude': 77.0247},
      'connectorTypes': ['CCS2'],
      'chargingType': 'Ultra Fast',
      'powerKw': 120,
      'pricePerKwh': 18,
      'availableTimings': '24/7',
      'userNotes': 'Ideal for highway trips. Coffee shop available next door.',
      'totalSlots': 8,
      'availableSlots': 6,
      'status': 'Available',
    },
    {
      '_id': 'st-cbe-4',
      'name': 'CityCharge Station - Gandhipuram',
      'address': '100 Feet Road, Gandhipuram',
      'city': 'Coimbatore',
      'location': {'latitude': 11.0168, 'longitude': 76.9558},
      'connectorTypes': ['Type 2'],
      'chargingType': 'AC Standard',
      'powerKw': 22,
      'pricePerKwh': 12,
      'availableTimings': '7:00 AM - 10:00 PM',
      'userNotes': 'Currently undergoing scheduled maintenance.',
      'totalSlots': 4,
      'availableSlots': 0,
      'status': 'Offline',
    },
    {
      '_id': 'st-chn-1',
      'name': 'Marina EV Hub - Mylapore',
      'address': '12 Kamarajar Salai, Mylapore',
      'city': 'Chennai',
      'location': {'latitude': 13.0339, 'longitude': 80.2619},
      'connectorTypes': ['CCS2', 'Type 2'],
      'chargingType': 'DC Fast',
      'powerKw': 60,
      'pricePerKwh': 17,
      'availableTimings': '24/7',
      'userNotes': 'Near Marina Beach parking bay with shaded canopy.',
      'totalSlots': 6,
      'availableSlots': 5,
      'status': 'Available',
    },
    {
      '_id': 'st-chn-2',
      'name': 'TechPark FastCharge - Guindy',
      'address': 'Olympia Tech Park, Guindy',
      'city': 'Chennai',
      'location': {'latitude': 13.0102, 'longitude': 80.2157},
      'connectorTypes': ['CCS2'],
      'chargingType': 'Ultra Fast',
      'powerKw': 120,
      'pricePerKwh': 19,
      'availableTimings': '6:00 AM - 11:30 PM',
      'userNotes': 'Basement level B1, entry via Gate 2.',
      'totalSlots': 8,
      'availableSlots': 3,
      'status': 'Busy',
    },
    {
      '_id': 'st-blr-1',
      'name': 'GardenCity Charge - Indiranagar',
      'address': '100 Feet Road, Indiranagar',
      'city': 'Bengaluru',
      'location': {'latitude': 12.9784, 'longitude': 77.6408},
      'connectorTypes': ['CCS2', 'Type 2'],
      'chargingType': 'DC Fast',
      'powerKw': 60,
      'pricePerKwh': 16,
      'availableTimings': '24/7',
      'userNotes': 'Cafes and shopping within 2 minutes walk.',
      'totalSlots': 6,
      'availableSlots': 4,
      'status': 'Available',
    },
    {
      '_id': 'st-blr-2',
      'name': 'SilkBoard EV Plaza - Koramangala',
      'address': '80 Feet Road, Koramangala',
      'city': 'Bengaluru',
      'location': {'latitude': 12.9352, 'longitude': 77.6245},
      'connectorTypes': ['Type 2', 'CHAdeMO'],
      'chargingType': 'AC Standard',
      'powerKw': 22,
      'pricePerKwh': 13,
      'availableTimings': '7:00 AM - 11:00 PM',
      'userNotes': 'Best for overnight and shopping-time AC charging.',
      'totalSlots': 4,
      'availableSlots': 2,
      'status': 'Available',
    },
  ];

  Future<List<Map<String, dynamic>>> _loadRawStations() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_stationsKey);
    if (raw == null || raw.isEmpty) {
      await prefs.setString(_stationsKey, jsonEncode(_defaultStations));
      return List<Map<String, dynamic>>.from(_defaultStations);
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) *
            cos(_toRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return double.parse((earthRadiusKm * c).toStringAsFixed(2));
  }

  double _toRad(double deg) => deg * pi / 180.0;

  Future<List<Station>> fetchStations({
    String search = '',
    String city = '',
    String status = '',
    String connector = '',
    String speed = '',
    double? lat,
    double? lng,
  }) async {
    final rawList = await _loadRawStations();
    final normalizedSearch = search.trim().toLowerCase();
    final normalizedCity = city.trim().toLowerCase();
    final normalizedConnector = connector.trim().toLowerCase();
    final normalizedSpeed = speed.trim().toLowerCase();

    final filtered = rawList.where((item) {
      final name = (item['name'] ?? '').toString().toLowerCase();
      final address = (item['address'] ?? '').toString().toLowerCase();
      final itemCity = (item['city'] ?? '').toString().toLowerCase();
      final itemStatus = (item['status'] ?? '').toString();
      final connectors = (item['connectorTypes'] as List<dynamic>? ?? [])
          .map((c) => c.toString().toLowerCase())
          .toList();
      final power = (item['powerKw'] as num?)?.toDouble() ?? 0.0;

      if (normalizedCity.isNotEmpty && !itemCity.contains(normalizedCity)) {
        return false;
      }
      if (status.isNotEmpty && itemStatus != status) {
        return false;
      }
      if (normalizedConnector.isNotEmpty &&
          !connectors.any((c) => c.contains(normalizedConnector))) {
        return false;
      }
      if (normalizedSpeed == 'slow' && power > 22) return false;
      if (normalizedSpeed == 'fast' && (power <= 22 || power > 60)) {
        return false;
      }
      if (normalizedSpeed == 'rapid' && power <= 60) return false;
      if (normalizedSearch.isNotEmpty &&
          !name.contains(normalizedSearch) &&
          !address.contains(normalizedSearch) &&
          !itemCity.contains(normalizedSearch)) {
        return false;
      }
      return true;
    }).map((item) {
      if (lat != null && lng != null) {
        final loc = item['location'] as Map<String, dynamic>? ?? {};
        final sLat = (loc['latitude'] as num?)?.toDouble() ?? 0.0;
        final sLng = (loc['longitude'] as num?)?.toDouble() ?? 0.0;
        return Station.fromJson({
          ...item,
          'distanceKm': _distanceKm(lat, lng, sLat, sLng),
        });
      }
      return Station.fromJson(item);
    }).toList();

    if (lat != null && lng != null) {
      filtered.sort(
        (a, b) => (a.distanceKm ?? double.infinity)
            .compareTo(b.distanceKm ?? double.infinity),
      );
    }

    return filtered;
  }

  Future<List<String>> loadFavoriteIds() async {
    final prefs = await _getPrefs();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> saveFavoriteIds(List<String> ids) async {
    final prefs = await _getPrefs();
    await prefs.setStringList(_favoritesKey, ids);
  }

  Future<Map<String, List<Map<String, dynamic>>>> _loadAllReviews() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_reviewsKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        (value as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      ),
    );
  }

  Future<List<StationReview>> fetchReviews(String stationId) async {
    final all = await _loadAllReviews();
    final list = all[stationId] ?? [];
    return list.map(StationReview.fromJson).toList();
  }

  Future<StationReview> addReview({
    required String stationId,
    required String userName,
    required int rating,
    required String comment,
    String note = '',
  }) async {
    final prefs = await _getPrefs();
    final all = await _loadAllReviews();
    final entry = <String, dynamic>{
      '_id': 'rev-${DateTime.now().millisecondsSinceEpoch}',
      'stationId': stationId,
      'userName': userName.trim().isEmpty ? 'EV Driver' : userName.trim(),
      'rating': rating.clamp(1, 5),
      'comment': comment.trim(),
      'note': note.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    final list = all[stationId] ?? [];
    list.insert(0, entry);
    all[stationId] = list;
    await prefs.setString(_reviewsKey, jsonEncode(all));
    return StationReview.fromJson(entry);
  }

  Future<Station> toggleSlotReservation(
    String stationId, {
    required bool reserve,
  }) async {
    final prefs = await _getPrefs();
    final rawList = await _loadRawStations();
    final idx = rawList.indexWhere((s) => s['_id'] == stationId);
    if (idx == -1) {
      throw Exception('Station not found');
    }

    final item = Map<String, dynamic>.from(rawList[idx]);
    final total = (item['totalSlots'] as num?)?.toInt() ?? 0;
    final current = (item['availableSlots'] as num?)?.toInt() ?? 0;

    if (reserve) {
      if (current <= 0) {
        throw Exception('No slots available to reserve.');
      }
      item['availableSlots'] = current - 1;
    } else {
      if (current < total) {
        item['availableSlots'] = current + 1;
      }
    }

    if (item['status'] != 'Offline') {
      final updatedSlots = (item['availableSlots'] as num).toInt();
      item['status'] = updatedSlots > 1 ? 'Available' : 'Busy';
    }

    rawList[idx] = item;
    await prefs.setString(_stationsKey, jsonEncode(rawList));
    return Station.fromJson(item);
  }
}

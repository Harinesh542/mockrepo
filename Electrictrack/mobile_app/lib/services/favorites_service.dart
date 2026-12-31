import 'package:flutter/foundation.dart';
import '../models/station.dart';
import 'local_storage_service.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  final Map<String, Station> _favorites = {};
  bool _initialized = false;

  List<Station> get favorites => _favorites.values.toList();

  bool isFavorite(String stationId) => _favorites.containsKey(stationId);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final ids = await LocalStorageService.instance.loadFavoriteIds();
    if (ids.isEmpty) return;
    final stations = await LocalStorageService.instance.fetchStations();
    for (final station in stations) {
      if (ids.contains(station.id)) {
        _favorites[station.id] = station;
      }
    }
    notifyListeners();
  }

  void toggleFavorite(Station station) {
    if (_favorites.containsKey(station.id)) {
      _favorites.remove(station.id);
    } else {
      _favorites[station.id] = station;
    }
    LocalStorageService.instance.saveFavoriteIds(_favorites.keys.toList());
    notifyListeners();
  }

  void clear() {
    _favorites.clear();
    LocalStorageService.instance.saveFavoriteIds(const []);
    notifyListeners();
  }
}

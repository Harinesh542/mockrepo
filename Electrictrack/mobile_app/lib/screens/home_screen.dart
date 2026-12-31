import 'package:flutter/material.dart';
import '../models/station.dart';
import '../services/favorites_service.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/station_card.dart';
import 'favorites_screen.dart';
import 'map_screen.dart';
import 'search_screen.dart';
import 'station_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String? userName;

  const HomeScreen({super.key, this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalStorageService _storageService = LocalStorageService.instance;
  final TextEditingController _searchController = TextEditingController();

  // Default sample coordinates (Coimbatore city center) for nearby sorting.
  static const double _defaultLat = 11.0168;
  static const double _defaultLng = 76.9558;

  static const List<String> _connectorTypes = [
    '',
    'Type 2',
    'CCS',
    'CHAdeMO',
  ];

  static const List<String> _speedFilters = [
    '',
    'Slow',
    'Fast',
    'Rapid',
  ];

  static const List<String> _cities = [
    '',
    'Coimbatore',
    'Chennai',
    'Bengaluru',
  ];

  static const Map<String, List<double>> _cityCoordinates = {
    'Coimbatore': [11.0168, 76.9558],
    'Chennai': [13.0827, 80.2707],
    'Bengaluru': [12.9716, 77.5946],
  };

  List<Station> _nearbyStations = [];
  List<Station> _popularStations = [];
  String _selectedCity = '';
  String _selectedStatus = '';
  String _selectedConnector = '';
  String _selectedSpeed = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    FavoritesService.instance.init();
    _loadStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStations() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final coords = _cityCoordinates[_selectedCity];
      final results = await _storageService.fetchStations(
        search: _searchController.text,
        city: _selectedCity,
        status: _selectedStatus,
        connector: _selectedConnector,
        speed: _selectedSpeed,
        lat: coords != null ? coords[0] : _defaultLat,
        lng: coords != null ? coords[1] : _defaultLng,
      );

      final nearby = List<Station>.from(results);
      final popular = List<Station>.from(results)
        ..sort((a, b) {
          final slotCompare = b.availableSlots.compareTo(a.availableSlots);
          if (slotCompare != 0) return slotCompare;
          return b.powerKw.compareTo(a.powerKw);
        });

      if (!mounted) return;
      setState(() {
        _nearbyStations = nearby;
        _popularStations = popular;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load stations. Check your connection.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _openDetails(Station station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StationDetailScreen(station: station),
      ),
    );
  }

  Future<void> _showCityPicker() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Your City',
                  style: TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ..._cities.map((city) {
                  final label = city.isEmpty ? 'All Cities' : city;
                  final isSelected = _selectedCity == city;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      city.isEmpty
                          ? Icons.public_rounded
                          : Icons.location_on_rounded,
                      color: isSelected
                          ? AppColors.green
                          : AppColors.darkBlueSoft,
                    ),
                    title: Text(
                      label,
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.green,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, city),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && chosen != _selectedCity) {
      setState(() => _selectedCity = chosen);
      _loadStations();
    }
  }

  @override
  Widget build(BuildContext context) {
    final greetingName =
        (widget.userName != null && widget.userName!.trim().isNotEmpty)
            ? widget.userName!.trim()
            : 'Driver';
    final availableCount =
        _nearbyStations.where((station) => station.status == 'Available').length;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bolt, color: Color(0xFF4ADE80), size: 24),
            SizedBox(width: 6),
            Text(
              'ElectricTrack',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.favorite_outline_rounded),
            tooltip: 'Favourite stations',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MapScreen(initialCity: _selectedCity),
                ),
              );
            },
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Open map view',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchScreen(
                    initialQuery: _searchController.text.trim(),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.search),
            tooltip: 'Search stations',
          ),
          IconButton(
            onPressed: _loadStations,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh stations',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            decoration: const BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, $greetingName!',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _showCityPicker,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlueSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFF4ADE80),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _selectedCity.isEmpty
                              ? 'All Cities'
                              : _selectedCity,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedCity.isEmpty
                      ? '$availableCount stations available right now'
                      : '$availableCount available in $_selectedCity',
                  style: const TextStyle(
                    color: Color(0xFFBBF7D0),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadStations(),
                  decoration: InputDecoration(
                    hintText: 'Search by station name or city...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.darkBlueSoft,
                    ),
                    suffixIcon: IconButton(
                      onPressed: _loadStations,
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.green),
                  )
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_rounded,
                                size: 42,
                                color: AppColors.darkBlueSoft,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.darkBlue,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: _loadStations,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Try Again'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.green,
                        onRefresh: _loadStations,
                        child: ListView(
                          padding: const EdgeInsets.only(top: 14, bottom: 24),
                          children: [
                            // Status filter chips
                            SizedBox(
                              height: 40,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                children: [
                                  '',
                                  'Available',
                                  'Busy',
                                  'Offline',
                                ].map((status) {
                                  final label = status.isEmpty ? 'All' : status;
                                  final isSelected = _selectedStatus == status;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(label),
                                      selected: isSelected,
                                      selectedColor: AppColors.green,
                                      backgroundColor: AppColors.white,
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.green
                                            : AppColors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.darkBlue,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      showCheckmark: false,
                                      onSelected: (_) {
                                        setState(
                                          () => _selectedStatus = status,
                                        );
                                        _loadStations();
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Connector type filter chips
                            SizedBox(
                              height: 36,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                children: _connectorTypes.map((type) {
                                  final label =
                                      type.isEmpty ? 'All Connectors' : type;
                                  final isSelected =
                                      _selectedConnector == type;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      avatar: type.isEmpty
                                          ? null
                                          : Icon(
                                              Icons.cable_rounded,
                                              size: 15,
                                              color: isSelected
                                                  ? AppColors.white
                                                  : AppColors.darkBlueSoft,
                                            ),
                                      label: Text(label),
                                      selected: isSelected,
                                      selectedColor: AppColors.darkBlue,
                                      backgroundColor: AppColors.white,
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.darkBlue
                                            : AppColors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.darkBlue,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      showCheckmark: false,
                                      onSelected: (_) {
                                        setState(
                                          () => _selectedConnector = type,
                                        );
                                        _loadStations();
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Charging speed filter chips
                            SizedBox(
                              height: 36,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                children: _speedFilters.map((speed) {
                                  final label =
                                      speed.isEmpty ? 'All Speeds' : speed;
                                  final isSelected = _selectedSpeed == speed;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      avatar: speed.isEmpty
                                          ? null
                                          : Icon(
                                              Icons.speed_rounded,
                                              size: 15,
                                              color: isSelected
                                                  ? AppColors.white
                                                  : AppColors.green,
                                            ),
                                      label: Text(label),
                                      selected: isSelected,
                                      selectedColor: AppColors.green,
                                      backgroundColor: AppColors.white,
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.green
                                            : AppColors.border,
                                      ),
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.darkBlue,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      showCheckmark: false,
                                      onSelected: (_) {
                                        setState(() => _selectedSpeed = speed);
                                        _loadStations();
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Nearby charging stations section
                            const _SectionHeader(
                              title: 'Nearby Charging Stations',
                              subtitle: 'Sorted by distance from you',
                            ),
                            const SizedBox(height: 10),
                            if (_nearbyStations.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'No nearby charging stations found.',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              )
                            else
                              SizedBox(
                                height: 152,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: _nearbyStations.length,
                                  itemBuilder: (context, index) {
                                    final station = _nearbyStations[index];
                                    return _NearbyStationCard(
                                      station: station,
                                      onTap: () => _openDetails(station),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 22),

                            // Popular stations section
                            const _SectionHeader(
                              title: 'Popular Stations',
                              subtitle: 'Highest availability & fast charging',
                            ),
                            const SizedBox(height: 8),
                            if (_popularStations.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Text(
                                  'No charging stations match your search.',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              )
                            else
                              ..._popularStations.map(
                                (station) => StationCard(
                                  station: station,
                                  onTap: () => _openDetails(station),
                                ),
                              ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyStationCard extends StatelessWidget {
  final Station station;
  final VoidCallback onTap;

  const _NearbyStationCard({
    required this.station,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = station.status == 'Available';
    final badgeBg = isAvailable
        ? AppColors.greenLight
        : station.status == 'Busy'
            ? AppColors.warningLight
            : AppColors.dangerLight;
    final badgeText = isAvailable
        ? AppColors.green
        : station.status == 'Busy'
            ? AppColors.warning
            : AppColors.danger;

    return Container(
      width: 230,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.ev_station_rounded,
                      color: AppColors.green,
                      size: 20,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        station.status,
                        style: TextStyle(
                          color: badgeText,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      station.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        station.distanceKm != null
                            ? '${station.distanceKm!.toStringAsFixed(1)} km away'
                            : '${station.powerKw} kW',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkBlueSoft,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${station.availableSlots}/${station.totalSlots} slots',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

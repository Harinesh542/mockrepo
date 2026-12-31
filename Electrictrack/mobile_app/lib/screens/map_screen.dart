import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/station.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import 'station_detail_screen.dart';

class MapScreen extends StatefulWidget {
  final String initialCity;

  const MapScreen({super.key, this.initialCity = ''});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocalStorageService _storageService = LocalStorageService.instance;
  final MapController _mapController = MapController();

  // Default map center (Coimbatore)
  static const LatLng _defaultCenter = LatLng(11.0168, 76.9558);

  List<Station> _stations = [];
  Station? _selectedStation;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await _storageService.fetchStations(
        city: widget.initialCity,
      );
      if (!mounted) return;
      setState(() {
        _stations = results;
        _selectedStation = results.isNotEmpty ? results.first : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load station locations.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  LatLng _initialCenter() {
    if (_stations.isNotEmpty) {
      return LatLng(_stations.first.latitude, _stations.first.longitude);
    }
    return _defaultCenter;
  }

  Color _markerColor(String status) {
    switch (status) {
      case 'Available':
        return AppColors.green;
      case 'Busy':
        return AppColors.warning;
      default:
        return AppColors.danger;
    }
  }

  void _selectStation(Station station) {
    setState(() => _selectedStation = station);
    _mapController.move(
      LatLng(station.latitude, station.longitude),
      13.5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.initialCity.isEmpty
        ? 'Stations Map'
        : '${widget.initialCity} Map';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: _loadStations,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh map',
          ),
        ],
      ),
      body: _loading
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
                          Icons.location_off_rounded,
                          size: 42,
                          color: AppColors.darkBlueSoft,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.darkBlue),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _loadStations,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _initialCenter(),
                        initialZoom: widget.initialCity.isEmpty ? 6.5 : 12.5,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.electrictrack.app',
                        ),
                        MarkerLayer(
                          markers: _stations.map((station) {
                            final isSelected =
                                _selectedStation?.id == station.id;
                            final color = _markerColor(station.status);

                            return Marker(
                              point: LatLng(
                                station.latitude,
                                station.longitude,
                              ),
                              width: 150,
                              height: 70,
                              alignment: Alignment.topCenter,
                              child: GestureDetector(
                                onTap: () => _selectStation(station),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.darkBlue
                                            : AppColors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.green
                                              : AppColors.border,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.12),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        station.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isSelected
                                              ? AppColors.white
                                              : AppColors.darkBlue,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      width: isSelected ? 34 : 28,
                                      height: isSelected ? 34 : 28,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.ev_station_rounded,
                                        color: AppColors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),

                    // Bottom preview card for selected station
                    if (_selectedStation != null)
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 16,
                        child: Card(
                          margin: EdgeInsets.zero,
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _selectedStation!.name,
                                        style: const TextStyle(
                                          color: AppColors.darkBlue,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _selectedStation!.status,
                                      style: TextStyle(
                                        color: _markerColor(
                                          _selectedStation!.status,
                                        ),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_selectedStation!.address}, ${_selectedStation!.city}',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      '${_selectedStation!.chargingType} · ${_selectedStation!.powerKw} kW · ₹${_selectedStation!.pricePerKwh}/kWh',
                                      style: const TextStyle(
                                        color: AppColors.darkBlueSoft,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => StationDetailScreen(
                                              station: _selectedStation!,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Details'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/station.dart';
import '../services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/station_card.dart';
import 'station_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final LocalStorageService _storageService = LocalStorageService.instance;
  late final TextEditingController _queryController;

  static const List<String> _quickLocations = [
    'Coimbatore',
    'Race Course',
    'RS Puram',
    'Peelamedu',
    'Gandhipuram',
  ];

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

  List<Station> _results = [];
  String _selectedStatus = '';
  String _selectedConnector = '';
  String _selectedSpeed = '';
  bool _loading = false;
  bool _hasSearched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
    _performSearch();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _performSearch([String? overrideQuery]) async {
    if (overrideQuery != null) {
      _queryController.text = overrideQuery;
      _queryController.selection = TextSelection.fromPosition(
        TextPosition(offset: overrideQuery.length),
      );
    }

    setState(() {
      _loading = true;
      _error = null;
      _hasSearched = true;
    });

    try {
      final stations = await _storageService.fetchStations(
        search: _queryController.text.trim(),
        status: _selectedStatus,
        connector: _selectedConnector,
        speed: _selectedSpeed,
      );
      if (!mounted) return;
      setState(() => _results = stations);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Search failed. Check your backend connection.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _clearSearch() {
    _queryController.clear();
    setState(() {
      _selectedStatus = '';
      _selectedConnector = '';
      _selectedSpeed = '';
    });
    _performSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Stations'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            decoration: const BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _queryController,
                  textInputAction: TextInputAction.search,
                  autofocus: widget.initialQuery.isEmpty,
                  onSubmitted: (_) => _performSearch(),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Station name, city, or location...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.darkBlueSoft,
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_queryController.text.isNotEmpty)
                          IconButton(
                            onPressed: _clearSearch,
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                            ),
                            tooltip: 'Clear search',
                          ),
                        IconButton(
                          onPressed: _performSearch,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.green,
                          ),
                          tooltip: 'Search',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _quickLocations.map((place) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(place),
                          backgroundColor: AppColors.darkBlueSoft,
                          side: BorderSide.none,
                          labelStyle: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                          onPressed: () => _performSearch(place),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['', 'Available', 'Busy', 'Offline'].map((s) {
                        final label = s.isEmpty ? 'All' : s;
                        final selected = _selectedStatus == s;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            selectedColor: AppColors.green,
                            backgroundColor: AppColors.white,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.green
                                  : AppColors.border,
                            ),
                            labelStyle: TextStyle(
                              color: selected
                                  ? AppColors.white
                                  : AppColors.darkBlue,
                              fontWeight: FontWeight.w600,
                            ),
                            showCheckmark: false,
                            onSelected: (_) {
                              setState(() => _selectedStatus = s);
                              _performSearch();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _connectorTypes.map((type) {
                  final label = type.isEmpty ? 'All Connectors' : type;
                  final selected = _selectedConnector == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: type.isEmpty
                          ? null
                          : Icon(
                              Icons.cable_rounded,
                              size: 15,
                              color: selected
                                  ? AppColors.white
                                  : AppColors.darkBlueSoft,
                            ),
                      label: Text(label),
                      selected: selected,
                      selectedColor: AppColors.darkBlue,
                      backgroundColor: AppColors.white,
                      side: BorderSide(
                        color:
                            selected ? AppColors.darkBlue : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? AppColors.white : AppColors.darkBlue,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _selectedConnector = type);
                        _performSearch();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _speedFilters.map((speed) {
                  final label = speed.isEmpty ? 'All Speeds' : speed;
                  final selected = _selectedSpeed == speed;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: speed.isEmpty
                          ? null
                          : Icon(
                              Icons.speed_rounded,
                              size: 15,
                              color: selected
                                  ? AppColors.white
                                  : AppColors.green,
                            ),
                      label: Text(label),
                      selected: selected,
                      selectedColor: AppColors.green,
                      backgroundColor: AppColors.white,
                      side: BorderSide(
                        color: selected ? AppColors.green : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? AppColors.white : AppColors.darkBlue,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _selectedSpeed = speed);
                        _performSearch();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (_hasSearched && !_loading && _error == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_results.length} station${_results.length == 1 ? '' : 's'} found',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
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
                                onPressed: _performSearch,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.search_off_rounded,
                                    size: 46,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No matching EV charging stations.',
                                    style: TextStyle(
                                      color: AppColors.darkBlue,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Try searching a different station name, city, or area.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: _clearSearch,
                                    child: const Text(
                                      'Clear Filters',
                                      style: TextStyle(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: _results.length,
                            itemBuilder: (context, index) {
                              final station = _results[index];
                              return StationCard(
                                station: station,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => StationDetailScreen(
                                        station: station,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

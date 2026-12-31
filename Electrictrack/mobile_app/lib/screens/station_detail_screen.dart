import 'package:flutter/material.dart';
import '../models/review.dart';
import '../models/station.dart';
import '../services/local_storage_service.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';

class StationDetailScreen extends StatefulWidget {
  final Station station;

  const StationDetailScreen({super.key, required this.station});

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  final LocalStorageService _storageService = LocalStorageService.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late Station _station;
  List<StationReview> _reviews = [];
  int _rating = 5;
  bool _loadingReviews = true;
  bool _submitting = false;
  bool _reserving = false;
  bool _hasReserved = false;
  String? _reviewError;

  Station get station => _station;

  @override
  void initState() {
    super.initState();
    _station = widget.station;
    _loadReviews();
  }

  Future<void> _toggleReservation() async {
    setState(() => _reserving = true);
    try {
      final updated = await _storageService.toggleSlotReservation(
        _station.id,
        reserve: !_hasReserved,
      );
      if (!mounted) return;
      setState(() {
        _station = Station(
          id: updated.id,
          name: updated.name,
          address: updated.address,
          city: updated.city,
          latitude: updated.latitude,
          longitude: updated.longitude,
          connectorTypes: updated.connectorTypes,
          chargingType: updated.chargingType,
          powerKw: updated.powerKw,
          pricePerKwh: updated.pricePerKwh,
          availableTimings: updated.availableTimings,
          userNotes: updated.userNotes,
          totalSlots: updated.totalSlots,
          availableSlots: updated.availableSlots,
          status: updated.status,
          distanceKm: _station.distanceKm,
        );
        _hasReserved = !_hasReserved;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _hasReserved
                ? 'Charging slot reserved at ${_station.name}!'
                : 'Slot reservation released.',
          ),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _reserving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _loadingReviews = true;
      _reviewError = null;
    });

    try {
      final list = await _storageService.fetchReviews(station.id);
      if (!mounted) return;
      setState(() => _reviews = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _reviewError = 'Could not load reviews.');
    } finally {
      if (mounted) {
        setState(() => _loadingReviews = false);
      }
    }
  }

  Future<void> _submitReview() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a review comment.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      await _storageService.addReview(
        stationId: station.id,
        userName: _nameController.text,
        rating: _rating,
        comment: comment,
        note: _noteController.text,
      );
      if (!mounted) return;
      _commentController.clear();
      _noteController.clear();
      setState(() => _rating = 5);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you! Your review has been added.'),
          backgroundColor: AppColors.green,
        ),
      );
      await _loadReviews();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'Available':
        return AppColors.green;
      case 'Busy':
        return AppColors.warning;
      default:
        return AppColors.danger;
    }
  }

  Color _statusBgColor(String status) {
    switch (status) {
      case 'Available':
        return AppColors.greenLight;
      case 'Busy':
        return AppColors.warningLight;
      default:
        return AppColors.dangerLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesText = station.userNotes.trim().isNotEmpty
        ? station.userNotes.trim()
        : 'No station notes available yet.';
    final favoritesService = FavoritesService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Station Details'),
        actions: [
          ListenableBuilder(
            listenable: favoritesService,
            builder: (context, _) {
              final isFav = favoritesService.isFavorite(station.id);
              return IconButton(
                onPressed: () => favoritesService.toggleFavorite(station),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFFF8A8A) : AppColors.white,
                ),
                tooltip: isFav
                    ? 'Remove from favourites'
                    : 'Save to favourites',
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header banner with status, station name & full address
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBgColor(station.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    station.status,
                    style: TextStyle(
                      color: _statusTextColor(station.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  station.name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: Color(0xFFBBF7D0),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${station.address}, ${station.city}',
                        style: const TextStyle(
                          color: Color(0xFFDCE6F2),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (station.status != 'Offline') ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_reserving ||
                        (!_hasReserved && station.availableSlots <= 0))
                    ? null
                    : _toggleReservation,
                icon: Icon(
                  _hasReserved
                      ? Icons.event_available_rounded
                      : Icons.bolt_rounded,
                ),
                label: Text(
                  _hasReserved
                      ? 'Release Reserved Slot (${station.availableSlots}/${station.totalSlots} free)'
                      : station.availableSlots > 0
                          ? 'Reserve Charging Slot (${station.availableSlots}/${station.totalSlots} free)'
                          : 'No Slots Available',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _hasReserved ? AppColors.darkBlueSoft : AppColors.green,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Charging details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Charging Information',
                    style: TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.cable_rounded,
                    label: 'Connector Type',
                    value: station.connectorTypes.isEmpty
                        ? 'N/A'
                        : station.connectorTypes.join(', '),
                  ),
                  _InfoRow(
                    icon: Icons.speed_rounded,
                    label: 'Charging Speed',
                    value: '${station.powerKw} kW (${station.chargingType})',
                  ),
                  _InfoRow(
                    icon: Icons.currency_rupee_rounded,
                    label: 'Price',
                    value: '₹${station.pricePerKwh} per kWh',
                  ),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Opening Hours',
                    value: station.availableTimings,
                  ),
                  _InfoRow(
                    icon: Icons.local_parking_rounded,
                    label: 'Available Slots',
                    value: '${station.availableSlots} / ${station.totalSlots}',
                  ),
                  _InfoRow(
                    icon: Icons.location_city_rounded,
                    label: 'Full Address',
                    value: '${station.address}, ${station.city}',
                  ),
                  if (station.distanceKm != null)
                    _InfoRow(
                      icon: Icons.near_me_rounded,
                      label: 'Distance',
                      value: '${station.distanceKm!.toStringAsFixed(1)} km away',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Default station notes card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.notes_rounded,
                        color: AppColors.green,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Station Notes',
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      notesText,
                      style: TextStyle(
                        color: station.userNotes.trim().isNotEmpty
                            ? AppColors.darkBlue
                            : AppColors.textMuted,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Add Note & Review form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.rate_review_rounded,
                        color: AppColors.green,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Add Note & Review',
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text(
                        'Rating: ',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ...List.generate(5, (index) {
                        final starValue = index + 1;
                        return IconButton(
                          onPressed: () => setState(() => _rating = starValue),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            starValue <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: starValue <= _rating
                                ? AppColors.warning
                                : AppColors.textMuted,
                            size: 28,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Your Name (optional)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Write your review...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Quick Note (parking, landmark, tips)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submitReview,
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            )
                          : const Text(
                              'Submit Feedback',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // User Reviews & Notes list
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Reviews & Notes (${_reviews.length})',
                    style: const TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_loadingReviews)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          color: AppColors.green,
                        ),
                      ),
                    )
                  else if (_reviewError != null)
                    Text(
                      _reviewError!,
                      style: const TextStyle(color: AppColors.danger),
                    )
                  else if (_reviews.isEmpty)
                    const Text(
                      'No user reviews yet. Be the first to share your experience!',
                      style: TextStyle(color: AppColors.textMuted),
                    )
                  else
                    ..._reviews.map((review) => _ReviewItem(review: review)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.green),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.darkBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final StationReview review;

  const _ReviewItem({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.userName,
                  style: const TextStyle(
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            review.comment,
            style: const TextStyle(
              color: AppColors.darkBlue,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          if (review.note.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Note: ${review.note}',
                style: const TextStyle(
                  color: AppColors.darkBlue,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

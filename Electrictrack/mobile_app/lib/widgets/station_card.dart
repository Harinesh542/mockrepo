import 'package:flutter/material.dart';
import '../models/station.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';

class StationCard extends StatelessWidget {
  final Station station;
  final VoidCallback onTap;

  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
  });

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
    final textColor = _statusTextColor(station.status);
    final bgColor = _statusBgColor(station.status);
    final connectors = station.connectorTypes.isEmpty
        ? 'N/A'
        : station.connectorTypes.join(', ');
    final favoritesService = FavoritesService.instance;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Station name, address & status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.ev_station_rounded,
                      color: AppColors.green,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          station.name,
                          style: const TextStyle(
                            color: AppColors.darkBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${station.address}, ${station.city}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ListenableBuilder(
                        listenable: favoritesService,
                        builder: (context, _) {
                          final isFav =
                              favoritesService.isFavorite(station.id);
                          return IconButton(
                            onPressed: () =>
                                favoritesService.toggleFavorite(station),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFav
                                  ? AppColors.danger
                                  : AppColors.textMuted,
                              size: 22,
                            ),
                            tooltip: isFav
                                ? 'Remove from favourites'
                                : 'Save to favourites',
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          station.status,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 12),

              // Connector type, charging type, charging rate & timings
              _DetailLine(
                icon: Icons.cable_rounded,
                label: 'Connector',
                value: connectors,
              ),
              const SizedBox(height: 6),
              _DetailLine(
                icon: Icons.bolt_rounded,
                label: 'Charging Type',
                value: '${station.chargingType} (${station.powerKw} kW)',
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _DetailLine(
                      icon: Icons.currency_rupee_rounded,
                      label: 'Rate',
                      value: '₹${station.pricePerKwh}/kWh',
                    ),
                  ),
                  Expanded(
                    child: _DetailLine(
                      icon: Icons.schedule_rounded,
                      label: 'Timings',
                      value: station.availableTimings,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.green),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: AppColors.darkBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

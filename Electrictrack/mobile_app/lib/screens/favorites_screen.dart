import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';
import '../widgets/station_card.dart';
import 'station_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesService = FavoritesService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourite Stations'),
      ),
      body: ListenableBuilder(
        listenable: favoritesService,
        builder: (context, _) {
          final favorites = favoritesService.favorites;

          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 52,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No favourite stations yet',
                      style: TextStyle(
                        color: AppColors.darkBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap the heart icon on any charging station to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 10, bottom: 24),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final station = favorites[index];
              return StationCard(
                station: station,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StationDetailScreen(station: station),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

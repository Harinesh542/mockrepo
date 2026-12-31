import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:electrictrack_mobile/main.dart';
import 'package:electrictrack_mobile/screens/home_screen.dart';
import 'package:electrictrack_mobile/services/favorites_service.dart';
import 'package:electrictrack_mobile/services/local_storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FavoritesService.instance.clear();
  });

  test('LocalStorageService loads, filters, and reserves slots without MongoDB',
      () async {
    final storage = LocalStorageService.instance;

    final all = await storage.fetchStations();
    expect(all.length, 8);

    final coimbatore = await storage.fetchStations(city: 'Coimbatore');
    expect(coimbatore.length, 4);

    final rapid = await storage.fetchStations(speed: 'rapid');
    expect(rapid.every((s) => s.powerKw > 60), isTrue);

    final nearby = await storage.fetchStations(lat: 11.0168, lng: 76.9558);
    expect(nearby.first.distanceKm, isNotNull);
    expect(nearby.first.distanceKm! <= nearby.last.distanceKm!, isTrue);

    final initialSlots = all.first.availableSlots;
    final reserved =
        await storage.toggleSlotReservation(all.first.id, reserve: true);
    expect(reserved.availableSlots, initialSlots - 1);

    final released =
        await storage.toggleSlotReservation(all.first.id, reserve: false);
    expect(released.availableSlots, initialSlots);

    final review = await storage.addReview(
      stationId: all.first.id,
      userName: 'Tester',
      rating: 5,
      comment: 'Fast and reliable!',
    );
    expect(review.rating, 5);

    final reviews = await storage.fetchReviews(all.first.id);
    expect(reviews.length, 1);
    expect(reviews.first.comment, 'Fast and reliable!');

    FavoritesService.instance.toggleFavorite(all.first);
    expect(FavoritesService.instance.isFavorite(all.first.id), isTrue);
    final savedFavs = await storage.loadFavoriteIds();
    expect(savedFavs, contains(all.first.id));
  });

  testWidgets('App skips login and navigates from SplashScreen to HomeScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ElectrictrackApp());
    expect(find.text('ElectricTrack'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Login'), findsNothing);
    expect(find.text('Register'), findsNothing);
  });
}

# ElectricTrack Android App (Flutter)

## Screens & Navigation Flow

1. **Splash Screen** (`lib/screens/splash_screen.dart`) → auto-navigates to **Login Screen**
2. **Login Screen** (`lib/screens/login_screen.dart`) → `POST /api/auth/login` or `POST /api/auth/register` → **Home Screen** (also links to **Registration Screen**)
3. **Registration Screen** (`lib/screens/registration_screen.dart`) → `POST /api/auth/register` → **Home Screen**
4. **Home Screen** (`lib/screens/home_screen.dart`)
   - Welcome message, city picker (`All Cities`, `Coimbatore`, `Chennai`, `Bengaluru`), search bar
   - Status, connector (`Type 2`, `CCS`, `CHAdeMO`), and charging speed (`Slow`, `Fast`, `Rapid`) filters
   - Nearby Charging Stations (horizontal) & Popular Stations (vertical)
   - AppBar actions: **Favourites**, **Map**, **Search**, **Refresh**
5. **Search Screen** (`lib/screens/search_screen.dart`) → search by name, city, or location with quick location chips and all filters
6. **Map Screen** (`lib/screens/map_screen.dart`) → OpenStreetMap view with color-coded station markers, station name labels, and bottom preview card
7. **Favourite Stations Screen** (`lib/screens/favorites_screen.dart`) → saved stations managed by `FavoritesService`
8. **Station Details Screen** (`lib/screens/station_detail_screen.dart`) → full address, connector type, charging speed, price, opening hours, slots, notes, favourite toggle, and live reviews (`GET`/`POST /api/stations/:id/reviews`)

## Run in VS Code

1. Open `Electrictrack/mobile_app/` in VS Code.
2. Install the recommended **Flutter** and **Dart** extensions (`.vscode/extensions.json`).
3. Start MongoDB and the Node.js backend:
   ```powershell
   cd ..\backend
   npm.cmd run seed
   npm.cmd run dev
   ```
4. In a terminal inside `Electrictrack/mobile_app/`:
   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   ```
5. Select an Android emulator or connected USB phone in the VS Code status bar and press **F5** (choose **Electrictrack (Android Emulator)** or **Electrictrack (Physical Device)** from `.vscode/launch.json`).
   - For a physical phone, replace `192.168.1.100` in `.vscode/launch.json` with your PC's Wi-Fi IP address.

## Generate an Android APK

If you have not generated the full Android Gradle wrapper files yet:
```powershell
cd Electrictrack\mobile_app
flutter create . --platforms=android
```

Build a **Release APK**:
```powershell
flutter build apk --release --dart-define=API_URL=http://<YOUR_SERVER_IP>:5000/api
```

Output location:
```text
Electrictrack/mobile_app/build/app/outputs/flutter-apk/app-release.apk
```

For quick local testing (smaller debug APK):
```powershell
flutter build apk --debug --dart-define=API_URL=http://<YOUR_PC_IP>:5000/api
```

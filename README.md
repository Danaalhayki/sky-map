# Sky Map

Sky Map is a Flutter mobile app that displays celestial objects on a black
canvas and updates in real time using device sensors and GPS.

## Features

- Provider pattern for state management (`SkyMapProvider`).
- Uses GPS via `geolocator` for latitude and longitude.
- Uses accelerometer and magnetometer via `sensors_plus` for device orientation.
- Re-renders the sky 10 times per second (`100 ms` frame interval).
- Displays:
  - Sun
  - Moon
  - All 8 planets (Mercury to Neptune, plus Earth in data)
  - 3 constellations (`Orion`, `Ursa Major`, `Scorpius`)
- Tap any displayed object to open a description bottom sheet.
- Data source is a local valid JSON file: `assets/data/celestial_objects.json`.

## Project Structure

- `lib/main.dart`: complete app, provider logic, position math, rendering.
- `assets/data/celestial_objects.json`: celestial objects dataset and descriptions.

## Run

```bash
flutter pub get
flutter run
```

## Notes

- Android location permissions are configured in
  `android/app/src/main/AndroidManifest.xml`.
- iOS location usage description is configured in `ios/Runner/Info.plist`.

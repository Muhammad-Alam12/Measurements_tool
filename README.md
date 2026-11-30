# MeasureKit

All-in-one measurement toolkit for **Android**, built with Flutter + GetX.

> **Android only.** This project ships no iOS, web or desktop targets. Several
> tools depend on Android-only hardware APIs (ambient light sensor via
> `Sensor.TYPE_LIGHT`, real panel DPI via `DisplayMetrics`), so the `ios/`,
> `web/` and desktop folders were intentionally removed.

## Tools (16)

| # | Tool | How it measures |
|---|------|-----------------|
| 1 | **Smart Ruler** | On-screen cm/mm (left) + inch (right, 1/16") scale drawn from the panel's real `ydpi` (platform channel in `MainActivity.kt`). Two draggable markers, length shown in cm / mm / in. Credit-card calibration (ISO ID-1, 85.60 × 53.98 mm) with slider + fine ± buttons, saved locally. |
| 2 | **Camera Angle** | Live rear-camera preview, draggable vertex + two arms, inner and reflex angle; freeze/capture a frame for fine adjustment. |
| 3 | **Protractor** | 180° (with inner reverse scale) or 360° mode, two draggable arms, 1° snap, lock. |
| 4 | **Inclinometer** | Accelerometer X (roll) / Y (pitch), total tilt, edge rotation; adjustable low-pass smoothing, Hold, Zero-calibration (persisted). |
| 5 | **Slope Angle** | Phone flat on a surface → slope in degrees, % grade and ratio 1:x, along-length / along-width components, downhill arrow, hold + zero. |
| 6 | **Bubble Level** | Surface mode (2D circular bubble + X/Y bar vials) and Edge mode (1D). Beep + heavy haptic when within ±0.5°, calibrate-here, alert toggle. |
| 7 | **Compass** | `flutter_compass` magnetic heading, rotating card with cardinal labels, tick sound every 5/10/15/30° and a distinct chime when crossing N/E/S/W, sound toggle, accuracy + figure-8 calibration hint, magnetic vs true north (declination slider), heading lock. |
| 8 | **Lux Meter** | Android ambient light sensor (`light` package), smoothed, min/avg/max, live chart, recommended-lux reference table with the current band highlighted, graceful "no sensor" screen. |
| 9 | **Sound Meter** | `noise_meter` dB, semicircular gauge, min/avg/max/peak, live chart with 85 dB line, calibration offset, reference table. |
| 10 | **Metal Detector** | Magnetometer magnitude in µT + X/Y/Z, baseline delta, threshold alarm that beeps faster as the field rises, live chart. |
| 11 | **Vibration Meter** | Linear acceleration (gravity removed) seismograph at ~50 Hz, total/X/Y/Z, peak, RMS, approximate Mercalli intensity. |
| 12 | **Plumb Bob** | Gravity-true plumb line; graphic mode or camera overlay mode, ±0.5° plumb detection with haptic. |
| 13 | **Arc Measure** | Solve any circular arc from two known values: radius + angle, chord + height (rise), radius + arc length, or chord + radius. Gives arc length, radius, diameter, central angle, chord, height, sector and segment area, with a live diagram. `r = (c²/4 + h²)/2h`, `L = rθ`. Units mm/cm/m/in/ft. |
| 14 | **Height & Distance** | Camera crosshair + tilt. Known eye height: `d = h / tan(base)`, `H = d·(tan(top) − tan(base))`. Or known-distance mode. Metric/imperial. |
| 15 | **Speed & Altitude** | `geolocator` GPS speed (km/h, mph, m/s, knots), gauge, max/avg, trip distance, elapsed time, heading, altitude, accuracy indicators. |
| 16 | **Unit Converter** | Length, area (incl. marla/kanal), volume, weight (incl. tola), temperature, speed, angle; swap, copy, all-units table. |

**App-wide:** Material 3 light/dark/system themes · dashboard grid grouped by category · search · favorites (star or long-press) · History (save from any tool, filter by tool, copy, share, share-all, swipe-to-delete, clear) · Settings (metric/imperial, sounds, haptics, keep-screen-on, ruler calibration + reset, reset all calibrations, clear history) · onboarding with permission page · per-tool permission screens with "Open settings" for permanent denial · sensor-unavailable fallbacks with retry · screen kept awake while measuring.

## Architecture (GetX)

```
lib/
  main.dart                       # portrait lock, service init, GetMaterialApp
  app/
    routes/   app_routes.dart, app_pages.dart
    theme/    app_theme.dart      # Material 3, seed colour, light + dark
    bindings/ initial_binding.dart (permanent services), feature_bindings.dart
  core/
    services/  storage, settings, feedback (sound + haptics), history, favorites,
               permission, display (DPI channel), tilt_sensor, sensor_watchdog, camera_helper
    utils/     math_utils, low_pass_filter, running_stats, formatters
    widgets/   tool_scaffold, readout (BigReadout/StatTile/MinAvgMax/SectionCard),
               live_line_chart (fl_chart), state_views (permission/unavailable), camera_preview_box
    models/    tool_item, history_entry
    constants/ tools.dart          # dashboard registry
    mixins/    keep_awake_mixin.dart
  features/<tool>/{controller,view,widgets}
```

Each tool is a `GetView<XController>` with its own `Bindings`; controllers own sensor
subscriptions and cancel them in `onClose`. Camera controllers are released on app pause.

## Packages

| Package | Use |
|---|---|
| get | state, routing, DI, snackbars/dialogs |
| get_storage | settings, calibrations, favorites, history |
| sensors_plus | accelerometer, user accelerometer, magnetometer |
| flutter_compass | heading + accuracy |
| light | Android ambient light sensor (lux) |
| camera | angle tool, plumb bob, height finder |
| noise_meter | microphone dB |
| geolocator | GPS speed / altitude |
| permission_handler | runtime permissions |
| share_plus | share measurements |
| audioplayers | low-latency tick / chime / beep / alert (AudioPool) |
| fl_chart | live charts |
| wakelock_plus | keep screen on while measuring |
| intl | date formatting in History |

Sound assets (`assets/sounds/*.wav`) were generated with Python: `tick.wav` (2.4 kHz, 18 ms),
`cardinal.wav` (two-tone chime), `beep.wav` (1 kHz, 120 ms), `alert.wav` (2.6 kHz, 80 ms).

## Run

Requirements: Flutter stable with Dart ≥ 3.8, Android SDK, a **physical Android device**
(emulators have no real light, magnetic or GPS-speed data).

```bash
flutter pub get
flutter analyze
flutter run            # debug on a connected Android device
flutter build apk --release
```

minSdk follows `flutter.minSdkVersion` (24). Permissions declared in
`android/app/src/main/AndroidManifest.xml`: CAMERA, RECORD_AUDIO, ACCESS_FINE/COARSE_LOCATION,
VIBRATE, WAKE_LOCK, HIGH_SAMPLING_RATE_SENSORS; all hardware features are `required="false"`
so the app installs on devices lacking a sensor.

Release signing still uses the debug key (Flutter default). Add your keystore in
`android/app/build.gradle.kts` before publishing.

## Known limitations

- Readings come from consumer phone sensors and are estimates, not certified measurements.
- Lux: phone light sensors are uncalibrated (±10–20%) and sit near the front camera; devices without a light sensor get a "not available" screen.
- Sound meter is an unweighted dB estimate; mic gain differs per device, so use the offset to match a reference meter.
- Ruler accuracy depends on the reported `ydpi`; some OEMs report a rounded value, so calibrate once with a card.
- Compass shows magnetic north; true north needs the declination you enter. Metal, magnets and magnetic cases disturb it.
- Metal detector only senses ferrous metals and magnets.
- GPS altitude is ellipsoidal (WGS-84), not mean sea level; speed needs an outdoor fix.
- Camera-angle measurements suffer perspective error unless the phone is parallel to the measured surface.

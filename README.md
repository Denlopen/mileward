# Mileward

The private, open-source logbook for your car, motorcycle, van or pickup.

Mileward keeps your vehicle's service history, fuel fill-ups, tyres, battery,
warranties, insurance and road tax in one place, **entirely on your phone**.
No account, no cloud, no tracking.

<p>
  <img src="docs/screenshots/home.png" width="24%" alt="Home: fuel cost per km, next service, insurance and road tax">
  <img src="docs/screenshots/fuel.png" width="24%" alt="Fuel: cost per km, efficiency and recent fill-ups">
  <img src="docs/screenshots/health.png" width="24%" alt="Health: tyres, battery, insurance, road tax and warranty">
  <img src="docs/screenshots/home-dark.png" width="24%" alt="Home in dark mode">
</p>

<sub>The vehicle and records shown are made up.</sub>

## Features

- **Vehicles:** cars, motorcycles, vans and pickups, each with its own colour theme
- **Fuel:** fill-ups, cost per km or mile, and efficiency
- **Service history:** visits, costs, discounts and when each service is next due, as you set it
- **Health:** tyres by wheel position, battery, warranties, insurance and road tax
- **Reminders:** notifications before a service or renewal is due,
  or a warranty ends
- **Renew together:** log insurance and road tax in one form when they end on
  the same day
- **Insights:** spending by category, cost of ownership and a care score
- **Receipt and pump scanning:** fills in a fuel fill-up from a photo of the
  receipt or the pump's screen
- **Odometer scanning:** reads the mileage from a photo of the dashboard, for
  you to check
- **Warning-light guide:** what the lights on your dashboard mean
- **Backup and restore:** one file that you keep wherever you like, or share to
  Nextcloud or another app
- **Currencies:** pick your own from a full list
- **Units:** kilometres or miles, litres or US gallons
- Light and dark mode

The app is in English only for now.

## Privacy

- The Android app doesn't ask for internet permission, so it can't send your
  records anywhere.
- Android's automatic backup to your Google account is turned off, and on an
  iPhone the logbook is marked to stay out of iCloud and computer backups. The
  only backups are the files you export or share yourself, so make one before you
  change phones or uninstall the app. When you share one, the app you pick does
  the uploading.
- Receipt, pump and dashboard photos are read on the phone and work offline: on
  Android by [PaddleOCR](https://github.com/PaddlePaddle/PaddleOCR)'s open source
  models, and on an iPhone by Apple's Vision, which is built into iOS.

## Status

Works on Android and iPhone.

- **Android:** download the APK from the
  [latest release](https://github.com/Denlopen/mileward/releases/latest). It is
  for 64-bit ARM phones, which covers most Android phones in use.
- **iPhone:** there is no ready-made download, so you need to build it yourself.
  That needs a Mac, or the "iOS build" workflow in `.github/workflows/ios.yml`,
  which makes an unsigned app for you to sign and install.

## Building

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(stable) and the Android SDK.

```bash
flutter pub get
flutter run                 # on a connected phone or emulator
flutter test
flutter build apk --release
```

To try it with made-up records on a fresh install:

```bash
flutter run --dart-define=MILEWARD_DEMO=true
```

## License

Mileward is free software: you can redistribute it and/or modify it under the
terms of the GNU Affero General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version (AGPL-3.0-or-later). See [LICENSE](LICENSE).

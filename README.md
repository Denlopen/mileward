# Mileward

The private, open-source logbook for your car, motorcycle, van or pickup.

Mileward keeps your vehicle's service history, fuel fill-ups, tyres, battery,
warranties and insurance renewals in one place — **fully on your device**.
No account, no cloud, no tracking.

> Status: early development. Android first; iOS later.

## Planned features

- Vehicles: profile, plate, mileage, cover photo
- Service log: visits, quick presets, discounts, receipts
- Fuel log: fill-ups, cost and fuel efficiency
- Health: tyres per wheel, battery, warranties
- Reminders: insurance, road tax and next service (local notifications)
- Insights: spend by category, cost of ownership, care score
- Dashboard warning-light guide
- Backup and restore to a file you control
- On-device receipt scanning (OCR)

## Building

Requires the Flutter SDK (stable) and the Android SDK.

```bash
flutter pub get
flutter run            # on a connected device or emulator
flutter build apk      # release APK
```

## License

Mileward is free software: you can redistribute it and/or modify it under the
terms of the GNU Affero General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version (AGPL-3.0-or-later). See [LICENSE](LICENSE).

# Person 1 – Device Features Handoff

## Implemented features

1. **Camera and gallery**
   - Integrated `image_picker`.
   - Added a photo-picker domain abstraction.
   - Implemented a real device photo-picker service.
   - Added a fake service for testing.
   - Selected images are copied into the application's documents directory under `listing_photos`.

2. **GPS and location**
   - Added a location service abstraction.
   - Implemented the real service using Geolocator.
   - Added a fake location service and platform adapter for tests.
   - Handles permission denial, permanent denial, disabled location services, timeout, and errors.

3. **OpenStreetMap**
   - Integrated `flutter_map` and `latlong2`.
   - Added listing markers and current-location functionality.
   - Added a Near Me interaction.
   - Retained manual coordinate entry as an alternative to GPS.

## Important files created

- `lib/features/listings/domain/photo_picker_service.dart`
- `lib/features/listings/domain/picked_photo.dart`
- `lib/features/listings/data/fake_photo_picker_service.dart`
- `lib/features/listings/data/image_picker_photo_picker_service.dart`
- `lib/features/listings/domain/location_coordinates.dart`
- `lib/features/listings/domain/location_result.dart`
- `lib/features/listings/domain/location_service.dart`
- `lib/features/listings/data/fake_location_service.dart`
- `lib/features/listings/data/location_platform_adapter.dart`
- `lib/features/listings/data/geolocator_location_service.dart`
- `lib/features/listings/presentation/providers/location_providers.dart`
- `test/features/listings/data/fake_photo_picker_service_test.dart`
- `test/features/listings/data/image_picker_photo_picker_service_test.dart`
- `test/features/listings/data/fake_location_service_test.dart`
- `test/features/listings/data/geolocator_location_service_test.dart`
- `test/features/listings/data/fake_location_platform_adapter.dart`

## Important files modified

- `lib/features/listings/presentation/screens/listing_form_screen.dart`
- `lib/features/listings/presentation/screens/listing_map_screen.dart`
- `test/features/listings/listing_form_screen_test.dart`
- `test/features/listings/listing_map_screen_test.dart`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`
- `pubspec.yaml`
- `pubspec.lock`
- `PRIVACY.md`
- Generated Flutter plugin registrant files for supported platforms.

**Coordination note:** `ListingDescriptionField.builder` must remain untouched so Person 3 can integrate Person 2's AI feature.

## Privacy and data-handling notes

- Photos are copied into the app's private documents directory in `listing_photos`.
- GPS coordinates are obtained only when the user requests the location feature.
- Location permissions are requested at runtime.
- No background location permission or background tracking was added.
- Manual coordinate entry remains available.
- OpenStreetMap tiles require an internet connection.
- Review OpenStreetMap tile usage policy before production deployment.
- No separate off-device photo upload or transfer mechanism was implemented as part of this device feature.

## AI implementation errors

No AI-related errors were encountered during Person 1's Device Features implementation. The AI integration point was intentionally left for the other team members.

## Verification

- Listings tests: 176 passed.
- `flutter analyze`: no issues found.
- Git working tree was clean after the latest commits.

## Remaining handoff action

Person 3 should verify the AI integration point, incorporate these privacy notes into the final documentation, and review the feature before merging the pull request.
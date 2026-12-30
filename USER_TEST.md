# Kiray Bet — User Test

## Participants

All five team members tried the app in informal exploratory testing:

- Lelisa Tesfaye
- Miruts Gebremeskel
- Natnael Girmay
- Molalign Michael
- Lammi Abraham

## Tasks tried

1. Opened the map and tapped a listing marker.
2. Opened Filter and Sort and chose a sub-city.
3. Opened a listing's details page and checked its area-average information.
4. Compared listings side by side.
5. Generated a listing description with the AI feature and applied it.

## Problems found and changes made

| Problem | Change made | Evidence |
|---|---|---|
| Tapping a map marker could open a details page that did not show the matching listing. | The marker now opens the page using that listing's repository ID. A router widget test checks it. | `listing_map_screen.dart`, `test/core/router/bottom_nav_test.dart` |
| The selected sub-city label was not visible in Filter and Sort. | The field label now stays above its value. A widget test covers it. | `listing_filter_screen.dart`, `test/features/listings/listing_filter_screen_test.dart` |
| The Compare screen overflowed and needed horizontal scrolling. | The layout was corrected to fix the overflow and horizontal scrolling. | `lib/features/compare/` |

## Limitations

The testers were the development team, not outside users. Timing, completion
rates and satisfaction scores were not recorded.
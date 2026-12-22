# Kiray Bet — Accessibility Checklist (Milestone 2)

Status key: **Pass** | **In progress** | **Not verified**

Automated widget checks cover semantic labels, 48 dp tap targets, light/dark
contrast tokens and large-text scaling on core screens. Manual TalkBack and
VoiceOver results are recorded separately from widget-test results.

## Semantics & Screen Reader Support

- [x] **Pass** — `ListingPhoto` exposes an image semantic label (listing title when shown in cards/details, fallback label otherwise).
- [x] **Pass** — Schematic map area in `ListingMapScreen` has a descriptive semantic label and hint instead of an unlabeled `CustomPaint`.
- [x] **Pass** — `FavoriteButton` has add/remove tooltips synchronized with favourite state.
- [x] **Pass** — App bar actions in `ListingsScreen` and `ProfileDetailsScreen` expose tooltips.
- [x] **Pass** — Decorative icons in `OnboardingScreen` and the avatar initial in `ProfileDetailsScreen` are excluded from redundant screen-reader announcements; onboarding page indicator announces page position (`Page X of Y`).
- [ ] **Not verified** — Manual TalkBack (Android) and VoiceOver (iOS) walkthrough across all 15 screens.

## Touch Targets (48 × 48 dp Minimum)

- [x] **Pass** — `AppTheme` enforces `minimumSize: Size(48, 48)` for `IconButton`, `TextButton`, `OutlinedButton`, and `FilledButton` in both light and dark themes.
- [x] **Pass** — `FavoriteButton` enforces `BoxConstraints(minWidth: 48, minHeight: 48)`.
- [x] **Pass** — Tap target size tests pass on `LoginScreen`, `ListingsScreen`, `AccountSettingsScreen`, and `ViewingRequestsScreen`.
- [ ] **Not verified** — Interactive map pin hit radius is at least 24 dp and has been audited on a physical device.

## Text Scaling & Layout Flexibility

- [x] **Pass** — `LoginScreen`, `ListingsScreen`, `ProfileDetailsScreen`, and `AccountSettingsScreen` render without overflow at `1.8×` text scale (verified by widget tests).
- [x] **Pass** — Viewing request action buttons sit below the subtitle inside a `Wrap` instead of crowding `ListTile.trailing`, preventing overflow at larger text scales.
- [ ] **Not verified** — Remaining forms (`ListingFormScreen`, `ListingFilterScreen`, `ReportScamScreen`, `ModerationScreen`) at `2.0×` text scale in English and Amharic.

## Color & Contrast

- [x] **Pass** — `AppTheme` builds light and dark `ColorScheme`s from `ColorScheme.fromSeed`, pairing foreground and background tokens consistently.
- [x] **Pass** — `ListingPhoto` fallback uses theme tokens (`surfaceContainerHighest` / `onSurfaceVariant`) instead of a hardcoded light grey box that lost contrast in dark mode.
- [x] **Pass** — `FavoriteButton` active icon uses `colorScheme.error` instead of raw `Colors.red` for consistent light/dark contrast.
- [x] **Pass** — Schematic map canvas uses theme tokens (`surfaceContainerHighest` / `primary`) rather than hardcoded light-only colors.
- [x] **Pass** — `OfflineBanner` uses `secondaryContainer` / `onSecondaryContainer`.
- [ ] **Not verified** — Formal WCAG 4.5:1 / 3:1 contrast audit across custom colors in both themes.

## Localization & Errors

- [x] **Pass** — New accessibility strings (`photoLabel`, `mapPreviewLabel`, `mapPreviewHint`, `pageIndicator`) are provided in both English and Amharic.
- [x] **Pass** — Form errors and authentication failures render with `colorScheme.error` and clear, actionable text (not color alone).

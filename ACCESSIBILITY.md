# Kiray Bet — Accessibility Checklist (Milestone 2 First Pass)

Status key: **Pass** | **In progress** | **Not yet**

Note: This is a first-pass audit and quick-wins PR (PR-07). Automated widget checks cover semantics labels, 48 dp tap targets, light/dark contrast tokens, and large text scaling on the core screens. Manual TalkBack/VoiceOver testing and status refresh happen in PR-17.

## Semantics & Screen Reader Support

- [ ] **Pass** — `ListingPhoto` exposes an image semantic label (listing title when shown in cards/details, fallback label otherwise).
- [ ] **Pass** — Schematic map area in `ListingMapScreen` has a descriptive semantic label and hint instead of an unlabeled `CustomPaint`.
- [ ] **Pass** — `FavoriteButton` has add/remove tooltips synchronized with favourite state.
- [ ] **Pass** — App bar actions in `ListingsScreen` and `ProfileDetailsScreen` expose tooltips.
- [ ] **Pass** — Decorative icons in `OnboardingScreen` and the avatar initial in `ProfileDetailsScreen` are excluded from redundant screen-reader announcements; onboarding page indicator announces page position (`Page X of Y`).
- [ ] **Not yet** — Manual TalkBack (Android) and VoiceOver (iOS) walkthrough completed across all 15 screens (PR-17).

## Touch Targets (48 × 48 dp Minimum)

- [ ] **Pass** — `AppTheme` enforces `minimumSize: Size(48, 48)` for `IconButton`, `TextButton`, `OutlinedButton`, and `FilledButton` in both light and dark themes.
- [ ] **Pass** — `FavoriteButton` enforces `BoxConstraints(minWidth: 48, minHeight: 48)`.
- [ ] **Pass** — Tap target size tests pass on `LoginScreen`, `ListingsScreen`, `AccountSettingsScreen`, and `ViewingRequestsScreen`.
- [ ] **Not yet** — Interactive map pin hit radius enlarged from 20 dp to 24+ dp (48 dp diameter) and audited on a physical device (PR-17 / final submission).

## Text Scaling & Layout Flexibility

- [ ] **Pass** — `LoginScreen`, `ListingsScreen`, `ProfileDetailsScreen`, and `AccountSettingsScreen` render without overflow at `1.8×` text scale (verified by widget tests).
- [ ] **Pass** — Viewing request action buttons sit below the subtitle inside a `Wrap` instead of crowding `ListTile.trailing`, preventing overflow at larger text scales.
- [ ] **Not yet** — Remaining forms (`ListingFormScreen`, `ListingFilterScreen`, `ReportScamScreen`, `ModerationScreen`) audited at `2.0×` text scale in both English and Amharic (PR-17).

## Color & Contrast

- [ ] **Pass** — `AppTheme` builds light and dark `ColorScheme`s from `ColorScheme.fromSeed`, pairing foreground and background tokens consistently.
- [ ] **Pass** — `ListingPhoto` fallback uses theme tokens (`surfaceContainerHighest` / `onSurfaceVariant`) instead of a hardcoded light grey box that lost contrast in dark mode.
- [ ] **Pass** — `FavoriteButton` active icon uses `colorScheme.error` instead of raw `Colors.red` for consistent light/dark contrast.
- [ ] **Pass** — Schematic map canvas uses theme tokens (`surfaceContainerHighest` / `primary`) rather than hardcoded light-only colors.
- [ ] **Pass** — `OfflineBanner` uses `secondaryContainer` / `onSecondaryContainer`.
- [ ] **Not yet** — Formal WCAG 4.5:1 / 3:1 contrast check run across every custom color in both themes (PR-17).

## Localization & Errors

- [ ] **Pass** — New accessibility strings (`photoLabel`, `mapPreviewLabel`, `mapPreviewHint`, `pageIndicator`) are provided in both English and Amharic.
- [ ] **Pass** — Form errors and authentication failures render with `colorScheme.error` and clear, actionable text (not color alone).

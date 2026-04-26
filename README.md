# Habit & Task Tracker (Timetable-First)

Offline-first Flutter app that combines:

- Timetable slots with a full-viewport active-session hero
- Habit tracking with streak logic and incremental logging
- Task management with search, filters, and drag-to-reorder
- Analytics charts and local gamification (XP + badges)

## Tech Stack

- Flutter (Material 3)
- Riverpod with code generation (`riverpod_annotation`, `riverpod_generator`)
- Hive for local persistence
- `fl_chart` for analytics visuals
- `flutter_local_notifications` + `timezone` for reminders
- `go_router` for onboarding/app routing
- `csv` + `share_plus` for local CSV export

## Setup

1. Install Flutter stable and verify with:
   - `flutter doctor`
2. Install dependencies:
   - `flutter pub get`
3. Run code generation:
   - `dart run build_runner build --delete-conflicting-outputs`
4. Launch app:
   - `flutter run`

## Folder Structure

```text
lib/
	core/
		models/
		navigation/
		providers/
		services/
		storage/
		theme/
		utils/
		widgets/
	features/
		timetable/
			data/
			domain/
			presentation/
		habits/
			data/
			domain/
			presentation/
		tasks/
			data/
			domain/
			presentation/
		analytics/
			presentation/
		onboarding/
			presentation/
		gamification/
			data/
			domain/
			presentation/
	app.dart
	main.dart
```

## Key Architecture Decisions

- Offline-first persistence: all feature repositories read/write directly to Hive boxes.
- Manual Hive `TypeAdapter` classes are used for model serialization to keep full control over binary format.
- Riverpod providers expose feature repositories and reactive UI state (active slot ticker, filters, analytics summary).
- The Home hero uses `CustomScrollView` + `SliverAppBar` + `AnimatedSwitcher` to smoothly transition between active slots and fallback summary.
- Notification scheduling is isolated in `NotificationService` and called at slot creation time when reminder minutes are set.

## Package Justification

- `flutter_riverpod` + `riverpod_annotation`: composable state management with minimal boilerplate.
- `hive` + `hive_flutter`: fast local storage suitable for offline mobile use cases.
- `fl_chart`: one package supports bar, pie, and radar charts required by analytics.
- `flutter_local_notifications` + `timezone`: deterministic local reminders in user local time.
- `go_router`: simple declarative navigation and onboarding redirection.
- `csv` + `share_plus`: local data export and native share-sheet integration.
- `lottie` + `shimmer`: richer empty/loading states.

## Implemented Highlights

- Full-screen timetable hero with:
  - deterministic slot gradient generation from slot ID
  - live per-second countdown and session progress bar
  - fallback motivational summary when no active slot
  - tap-to-expand slot detail sheet
- Habit module:
  - create/archive/delete
  - tap and long-press incremental logging
  - streak and longest streak updates with optional grace-day tolerance
- Task module:
  - create/delete/complete
  - search and multi-filter
  - drag-and-drop reorder
- Analytics screen:
  - range toggle
  - completion/adherence metrics
  - bar, pie, and radar charts
- Onboarding flow:
  - 3-page intro carousel
  - get-started CTA with persisted first-launch state
- Gamification:
  - XP summary and achievements screen scaffold

## Screenshots

Place screenshots in `docs/screenshots/` and reference them below.

Suggested captures:

- `home_active_slot.png`
- `home_no_active_slot.png`
- `habits_list.png`
- `tasks_filters.png`
- `analytics_dashboard.png`
- `onboarding_1.png`

## Notes

- The app seeds demo data on first run for quick validation.
- CSV export is available from the Home app bar.
- Generated files (`*.g.dart`) are required for Riverpod providers.

## Verification

Commands used during validation:

- `flutter analyze`
- `flutter test`

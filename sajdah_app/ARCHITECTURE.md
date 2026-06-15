# Sajdah — Architecture & Implementation Guide

## Project Structure (Clean Architecture)

```
lib/
├── core/                          # Cross-cutting concerns
│   ├── constants/                 # App-wide constants, enums
│   ├── errors/                    # Exception & Failure classes
│   ├── network/                   # Connectivity abstraction
│   ├── theme/                     # Light & Dark themes (Material 3)
│   └── utils/                     # Location helper, DI container, date utils
├── data/                          # Implementation layer
│   ├── datasources/
│   │   ├── local/                 # Hive local storage (offline-first)
│   │   └── remote/                # Firebase Firestore (cloud sync)
│   ├── models/                    # JSON-serializable models (extends entities)
│   └── repositories/              # Repository implementations
├── domain/                        # Business logic (pure Dart, no Flutter)
│   ├── entities/                  # Core domain objects
│   ├── repositories/              # Abstract repository contracts
│   └── usecases/                  # Single-responsibility use cases
├── presentation/                  # UI layer
│   ├── blocs/                     # BLoC state management
│   │   ├── prayer_times/          # Prayer times + countdown
│   │   ├── silent_mode/           # Smart silent mode
│   │   └── navigation/            # Bottom nav state
│   ├── pages/                     # Screen-level widgets
│   ├── widgets/                   # Reusable UI components
│   └── routes/                    # Named routes
├── l10n/                          # Localization (AR/EN)
├── main.dart                      # Entry point
└── app.dart                       # MaterialApp configuration
```

## Data Flow

```
UI (Page)
  │ BLoC emits state
  ▼
BLoC (Presentation)
  │ calls UseCase
  ▼
UseCase (Domain)
  │ calls Repository (abstract)
  ▼
Repository Impl (Data)
  │ decides: local vs remote
  ├─► Local DataSource (Hive) — always available offline
  └─► Remote DataSource (Firebase) — sync when online
```

## Prayer Times Calculation — Offline Architecture

The prayer times engine uses `adhan_dart` which calculates times **entirely offline** using astronomical formulas. No network required.

```
LocationHelper.getCurrentLocation()
  └─► GPS coordinates (lat, lng)
       └─► PrayerTimesRepositoryImpl.calculatePrayerTimes()
            └─► adhan_dart PrayerTimesCalculator
                 ├─ Coordinates
                 ├─ DateComponents (today)
                 └─ CalculationParameters (method-specific)
                      └─► Returns PrayerTimes entity (Fajr..Isha)
```

### Supported Calculation Methods

| ID | Method | Source |
|----|--------|--------|
| 1 | University of Islamic Sciences, Karachi | Karachi |
| 2 | Islamic Society of North America | ISNA |
| 3 | **Muslim World League** (default) | MWL |
| 4 | Umm Al-Qura, Makka | UmmQura |
| 5 | Egyptian General Authority of Survey | Egyptian |
| 9 | Gulf Region | Gulf |
| 10 | Dubai | Dubai |

## Offline-First Strategy

1. **Hive** stores: calculation method, last known location, Quran pages, bookmarks, user preferences
2. **Prayer Times**: calculated locally via `adhan_dart` — zero network dependency
3. **Quran**: Uthmani text stored as assets (JSON/DB), Surah audio can be downloaded on-demand
4. **Qibla**: calculated locally using Haversine formula from GPS + magnetometer
5. **Cloud sync** (Firebase) is optional — enables cross-device preferences and backup

---

## Background Task Optimization Guide

### 1. WorkManager — Periodic Tasks

**Goal**: Refresh prayer times, trigger adhan notifications, manage silent mode.

```dart
// Initialize in main.dart
await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);

// Register periodic refresh (every 1 hour — iOS minimum)
await Workmanager().registerPeriodicTask(
  'prayerTimesRefresh',
  'refreshPrayerTimes',
  frequency: Duration(hours: 1),
  constraints: Constraints(networkType: NetworkType.not_required),
);

// Register exact adhan alarm near each prayer
await Workmanager().registerOneOffTask(
  'adhan_${prayer.name}',
  'prayerNotification',
  initialDelay: timeUntilPrayer - Duration(minutes: 1),
);
```

**Optimization Tips:**
- Keep the `callbackDispatcher` lean — do heavy work in the BLoC, not the isolate
- Use `initialDelay` for precise one-off tasks (prayer alarms)
- For **Android**: use `Workmanager` with `existingWorkPolicy: ExistingWorkPolicy.REPLACE` to update scheduled alarms when location changes
- For **iOS**: `Workmanager` is backed by `BGTaskScheduler`; minimum interval is ~15 min, so schedule exact notifications via `flutter_local_notifications` instead

### 2. Smart Silent Mode — Architecture

```
GPS Proximity Stream ──► SilentModeBloc
                                 │
                    ┌────────────┴────────────┐
                    ▼                         ▼
          _activateSilentMode()        _restoreRinger()
                    │                         │
                    ▼                         ▼
          SystemChannels.platform      SystemChannels.platform
          .invoke('silent')            .invoke('normal')
                    │
            Timer(20 min)
                    │
                    ▼
          auto-restore
```

**Implementation details:**
- Uses `Geolocator.getPositionStream()` with `distanceFilter: 50` for power-efficient monitoring
- When user enters mosque proximity (300m), mutes device for 20 minutes
- When prayer time starts, mutes device for 20 minutes (even without mosque detection)
- Auto-restores after 20 minutes OR when user leaves mosque zone
- **Android**: uses `SystemChannels.platform` to change ringer mode (requires `<uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />`)
- **iOS**: silent mode is limited; implement as DND mode via `intents` or local notification scheduling

### 3. Push Notification Adhan Alerts

**Strategy:**
1. **Local notifications** (primary): Schedule via `flutter_local_notifications` at each calculated prayer time
2. **Firebase Cloud Messaging** (secondary): For custom adhan sounds and when app is killed

```dart
// Schedule local prayer notifications
for (final prayer in prayerTimes) {
  await flutterLocalNotificationsPlugin.zonedSchedule(
    prayer.hashCode,
    '${prayer.name} Prayer',
    'Time for ${prayer.name} prayer',
    nextPrayerTime,
    notificationDetails,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}
```

**Optimization Tips:**
- Use `AndroidScheduleMode.inexactAllowWhileIdle` — battery-friendly while still mostly accurate
- Re-schedule notifications whenever location changes (coordinates affect time by seconds)
- For **iOS**: request `UNAuthorizationOptionCriticalAlert` for adhan to sound even in silent mode
- Preload the adhan audio asset into the notification channel's `sound` attribute

### 4. Home Screen Widgets

Use the `home_widget` package for both platforms:

```dart
// Update widget data from BLoC
HomeWidget.saveWidgetData('nextPrayer', nextPrayerName);
HomeWidget.saveWidgetData('timeRemaining', countdownString);
HomeWidget.updateWidget(
  name: 'PrayerTimesWidget',
  iOSName: 'PrayerTimesWidget',
);
```

**iOS**: WidgetKit via Swift code generation
**Android**: `HomeWidgetProvider` with Glance/AppWidget

### 5. Performance & Battery Optimization

| Feature | Technique | Impact |
|---------|-----------|--------|
| Countdown timer | `Timer.periodic(1s)` — only when app is foregrounded | Minimal |
| Location updates | `distanceFilter: 50` + `LocationAccuracy.balanced` | Medium |
| Quran audio | `just_audio` with `AudioService` for background playback | Medium |
| Adhan notifications | `zonedSchedule` with `inexactAllowWhileIdle` | Low |
| Cloud sync | Only when on WiFi + charging (Firestore offline persistence) | Low |
| Qibla compass | Throttle sensor updates to 100ms via `samplePeriod` | Low |

### 6. Error Handling Strategy

```
Repository ──► Either<Failure, T>
                    │
                    ▼
BLoC ──► emits error state
         │
         ▼
UI ──► shows error screen with retry button
```

All failures are typed (`LocationFailure`, `DatabaseFailure`, `PrayerTimesFailure`, etc.) using `dartz`'s `Either` type. This guarantees exhaustive error handling at every layer.

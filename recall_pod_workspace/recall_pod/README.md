# RecallPod

RecallPod is a zero-external-API Spaced-Repetition Flashcard Engine (Anki clone) built with **Flutter Web**, **Serverpod 4.2**, and **PostgreSQL**.

## Tech Stack

- **Frontend:** Flutter Web (Material 3 dark-mode design system, `fl_chart`, `file_picker`, `package:web`)
- **Backend:** Serverpod 4.2 (RPC endpoints, ORM, database migrations, `FutureCall` scheduler)
- **Database:** PostgreSQL 16 (via Docker Compose for dev; embedded PostgreSQL for `dart test`)
- **Scheduling Engine:** Deterministic SuperMemo-2 (SM-2) spaced-repetition algorithm

## SM-2 Spaced-Repetition Summary

Every flashcard tracks `easeFactor` (default `2.5`, minimum `1.3`), `intervalDays` (default `0`), `repetitions` (default `0`), and `nextReviewAt` (UTC):

1. **Failed recall (`quality < 3`):** Resets `repetitions` to `0` and `intervalDays` to `1`.
2. **Successful recall (`quality >= 3`):**
   - 1st success (`repetitions == 0`): `intervalDays = 1`
   - 2nd success (`repetitions == 1`): `intervalDays = 6`
   - Subsequent successes: `intervalDays = round(intervalDays * easeFactor)`
3. **Easiness update:**
   `EF' = max(1.3, EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)))`

The Study UI maps ratings to **Again (`1`)**, **Hard (`2`)**, **Good (`4`)**, and **Easy (`5`)**, with keyboard shortcuts (`Space` to flip, `1`–`4` to rate). A daily `FutureCall` (`DailyStreakCheckCall`) checks every 24 hours and resets `currentStreak` to `0` if `lastStudyDate` is older than 1 UTC calendar day.

## Local Setup

### 1. Start PostgreSQL

```bash
cd recall_pod_server
docker compose up -d
```

### 2. Apply Database Migrations & Start Serverpod

```bash
cd recall_pod_server
dart bin/main.dart --apply-migrations
dart bin/main.dart
```

On startup, `DbSeeder.seedIfEmpty` seeds the sample `"Computer Science Fundamentals"` deck with 5 flashcards if the `decks` table is empty.

### 3. Run the Flutter Web App

```bash
cd recall_pod_flutter
flutter pub get
flutter run -d chrome
```

### 4. Run Tests & Static Analysis

```bash
# Backend unit & integration tests (uses Serverpod embedded test PostgreSQL)
cd recall_pod_server
dart test

# Static analysis
dart analyze
cd ../recall_pod_flutter
flutter analyze
```

## JSON Import / Export Schema

Decks export to and import from a structured UTF-8 JSON document (`importDeckFromJson` validates the schema and inserts the deck and all cards atomically inside a transaction):

```json
{
  "version": 1,
  "exportedAt": "2026-12-13T10:00:00.000Z",
  "deck": {
    "title": "Computer Science Fundamentals",
    "description": "Core algorithms, data structures, and systems concepts."
  },
  "cards": [
    {
      "front": "What is the worst-case time complexity of Quicksort?",
      "back": "O(n^2) when pivot selection produces maximally unbalanced partitions.",
      "easeFactor": 2.5,
      "intervalDays": 0,
      "repetitions": 0,
      "nextReviewAt": "2026-12-13T10:00:00.000Z"
    }
  ]
}
```

- **Required fields on import:** `deck.title` (non-empty string) and `cards` (array of objects with non-empty `front` and `back` strings).
- **Optional card fields:** `easeFactor` (`>= 1.3`, defaults to `2.5`), `intervalDays` (`>= 0`, defaults to `0`), `repetitions` (`>= 0`, defaults to `0`), `nextReviewAt` (ISO-8601 string, defaults to current UTC time).

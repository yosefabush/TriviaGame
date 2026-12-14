# Trivia Game

A trivia quiz game written in Flutter. It runs on Android, iOS, web, Windows,
macOS and Linux. It started as a Java Swing desktop app (NetBeans + MySQL) and
was rewritten in Flutter.

## Features

- **Accounts**: sign up, log in, edit your profile. Passwords are stored as
  salted SHA-256 hashes.
- **Single player**: choose a level (1, 2, 3 or Random) and how many
  questions to answer. The game has multiple-choice, true/false and
  open-answer questions, and harder levels give more points.
- **1 vs 1**: two players take turns on one device and answer the same
  questions. A hand-off screen between turns hides the first player's answers.
- **High scores**: your best score is saved, and a Top 5 table compares all
  players. A knight, dragon or crown badge appears once your best score is
  over 20, 30 or 40.
- **English and Hebrew**: switch from the globe icon. Hebrew lays out the
  whole app right-to-left.
- **Sound**: background music (toggle in the main menu) and a sound when you
  answer correctly.

## Running

```bash
flutter pub get
flutter run            # pick a device, or: flutter run -d chrome
flutter test
flutter analyze
```

Requires Flutter 3.50+ (Dart 3.14). The app imports Material from the
`material_ui` package, which replaces `package:flutter/material.dart`.

## Project layout

```
lib/
  main.dart                  entry point: opens storage, builds AppState
  app.dart                   MaterialApp, theme, locale
  app_state.dart             signed-in player, language, services (AppScope)
  models/                    Question (sealed: multiple / true-false / open), Player, Rank
  game/game_session.dart     picks questions, checks answers, keeps score
  data/question_repository   loads assets/data/questions.json
  data/player_repository     accounts and best scores (shared_preferences)
  services/audio_service     music and sound effects (audioplayers)
  l10n/strings.dart          English and Hebrew text
  screens/                   login, sign up / edit profile, home, setup,
                             quiz, summary, high scores, 1 vs 1
assets/
  data/questions.json        the question bank
  images/, sounds/
test/                        unit tests and full-flow widget tests
```

### Adding questions

Edit `assets/data/questions.json`. Every entry has `id`, `type`, `level`
(1 to 3), `points` and `question`, plus fields that depend on the type:

| type        | extra fields                                          |
|-------------|-------------------------------------------------------|
| `multiple`  | `options` (list of strings), `correct` (0-based index) |
| `truefalse` | `answer` (bool)                                        |
| `open`      | `answer` (string, compared case-insensitively)         |

## What changed from the Java version

- **No central MySQL server.** The old client connected straight to a MySQL
  server with credentials hard-coded in the code, and it built its SQL
  queries by string concatenation (open to SQL injection). Questions now ship
  with the app, and accounts and scores are stored on the device. The
  consequence is that accounts and high scores are **per device**. A shared
  leaderboard would need a real backend; replace `PlayerRepository` with an
  API client to add one.
- **1 vs 1 is now pass-and-play.** The old socket server connected to
  `localhost`, so both players had to be on the same machine anyway. Its
  server also busy-waited, and its static state meant it could only run one
  match.
- **The "already logged in" lock was removed.** It only made sense with the
  shared database, and a crash left the account locked.
- **Bugs fixed:**
  - Asking for more questions than a level had made the game loop forever.
  - The question bank said bin Laden died in 2008; the correct answer, 2011,
    is now marked.
  - Typos in the questions, and the Hebrew title (it read "טרויה", Troy), are
    fixed.
- Passwords no longer have to be numbers (that was a side effect of the
  database column type). They must be at least 4 characters.
- After you answer, the game now shows which answer was correct.
- Some features of the old version were dropped: the in-game MP3 file picker,
  loop and pause controls (music is now a simple on/off), the draggable
  undecorated windows, and decorative images that came from the web.

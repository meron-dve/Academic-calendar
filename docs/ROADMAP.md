# Academic Calendar — Project Roadmap

## 1. What are we building?

An app where students see important school dates (exams, holidays, registration deadlines), and an admin adds or removes those dates.

```
 ┌──────────────┐   HTTP + JSON    ┌──────────────┐   SQL    ┌──────────────┐
 │ Flutter app  │ ───────────────► │  PHP (REST   │ ───────► │  MySQL       │
 │ (students)   │ ◄─────────────── │   API)       │ ◄─────── │  database    │
 └──────────────┘                  └──────────────┘          └──────────────┘
 ┌──────────────┐   fetch (AJAX)          ▲
 │ admin.html   │ ────────────────────────┘
 │ (admin page) │
 └──────────────┘
```

| Piece | Job | Real example |
|---|---|---|
| **Database (MySQL)** | Stores data permanently | The row "Final Exams, 2026-12-10" |
| **PHP API** | The only door to the database. Receives requests, returns JSON | `GET /api/events.php` returns all events |
| **Flutter app** | What students see on their phones | A list of event cards |
| **admin.html + JS (AJAX)** | Lets an admin add/delete events without reloading the page | A form with an "Add event" button |

**Why this split?** The app must never talk to the database directly (anyone could steal the password from the app). The PHP API sits in the middle, checks every request, and keeps the database safe.

## 2. Where the project is today

Folder: `/home/meron/flu` (Flutter).

| File | State |
|---|---|
| `lib/main.dart` | Skeleton: app bar + bottom bar. **Does not compile yet** (see below) |
| `lib/model/event.dart` | Empty |
| `lib/data/dummy.dart` | Empty |
| `lib/widgets/event_card.dart` | Empty |
| `lib/Screens/home_screen.dart` | Empty |
| PHP / MySQL / admin page | Not started |
| `pubspec.yaml` | Has `intl` (date formatting). Needs `http` later |

Known problems in `main.dart` to fix in Phase 1:
1. `Icon(Icon.home)` should be `Icon(Icons.home)` (and `Icons.calendar_month`, `Icons.message`). `Icon` is the widget that draws; `Icons` is the list of pictures.
2. Text says "Calender" — should be "Calendar".
3. `currentIndex: 2` is hard-coded, so tapping tabs does nothing. Needs a `StatefulWidget` (Lesson 3).

## 3. Roadmap

Each phase ends with something you can *see working*. Do them in order.

### Phase 1 — Flutter with fake data (no server yet)
**Goal:** a working app that shows a list of events from a Dart list.
- [ ] Fix the 3 problems in `main.dart`
- [ ] Write `Event` class in `model/event.dart`
- [ ] Write 5 fake events in `data/dummy.dart`
- [ ] Write `EventCard` widget in `widgets/event_card.dart`
- [ ] Write `HomeScreen` with a `ListView` of cards
- [ ] Make the bottom tabs switch screens

*Why first?* Flutter is the part you can see. Getting the screen right with fake data means later you only swap *where the data comes from*.

### Phase 2 — Database
**Goal:** an `events` table with sample rows.
- [ ] Install XAMPP (Apache + PHP + MySQL) or `sudo apt install apache2 php php-mysql mariadb-server`
- [ ] Create database `academic_calendar` and table `events`
- [ ] Insert the same 5 events as your dummy data
- [ ] Look at them with phpMyAdmin or `SELECT * FROM events;`

### Phase 3 — PHP REST API
**Goal:** open `http://localhost/academic_api/events.php` in a browser and see JSON.
- [ ] `config.php`: connect to MySQL with PDO
- [ ] `events.php`: `GET` (list), `POST` (create), `DELETE` (remove)
- [ ] Test with the browser, then with `curl`

### Phase 4 — Connect Flutter to the API
**Goal:** the app shows rows from MySQL instead of dummy data.
- [ ] Add `http` package
- [ ] `Event.fromJson`
- [ ] `ApiService.fetchEvents()`
- [ ] `FutureBuilder` with loading / error / data states
- [ ] Android emulator uses `http://10.0.2.2/...` (not `localhost`)

### Phase 5 — Admin page with AJAX
**Goal:** a web page where you add/delete events and the list updates without reloading.
- [ ] `admin.html` with a form + table
- [ ] `admin.js` using `fetch()` to call the same API
- [ ] Show success / error messages

### Phase 6 — Polish (optional, only after 1–5 work)
- Group events by month, filter by category (exam / holiday / registration)
- Simple admin password (PHP sessions or a secret key)
- Validation and nicer error messages
- Notifications / the "Messages" tab

## 4. Final folder layout

```
flu/                         ← Flutter app (already exists)
  lib/
    main.dart
    model/event.dart
    data/dummy.dart          ← used in Phase 1, retired in Phase 4
    services/api_service.dart← new in Phase 4
    widgets/event_card.dart
    Screens/home_screen.dart
  docs/                      ← these documents

htdocs/academic_api/         ← PHP (inside XAMPP's htdocs, or /var/www/html)
  config.php
  events.php
  admin.html
  admin.js
```

## 5. How to use the lessons

Read `DOCUMENTATION.md` alongside the phases:

| Phase | Lessons |
|---|---|
| 1 | 1, 2, 3 |
| 2 | 4, 5 |
| 3 | 6, 7 |
| 4 | 8 |
| 5 | 9 |
| Any time | 10 (debugging), 11 (cheat sheet) |

Rule of thumb: **finish one phase, test it, then move on.** If something breaks, it is almost always in the newest piece.

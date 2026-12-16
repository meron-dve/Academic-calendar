# Academic Calendar — Beginner's Guide (Lessons)

How to read this: each lesson has **Why**, **Concept**, **Example**, **Differences**, and **Summary**. Examples come from this project. Follow `ROADMAP.md` for the order.

Contents
1. How the whole system fits together
2. Dart & Flutter basics (widgets, the Event model)
3. Stateless vs Stateful, lists and navigation
4. Databases and SQL
5. Setting up MySQL for the project
6. PHP basics
7. REST APIs with PHP
8. Connecting Flutter to the API
9. AJAX with JavaScript (the admin page)
10. Debugging checklist
11. Cheat sheet

---

## Lesson 1 — How the whole system fits together

### Why
If you only learn each tool alone, it feels like magic when they meet. Knowing the *journey of one request* makes every later lesson easier.

### The journey: "student opens the app"
1. Flutter app starts and asks: *"Give me all events."*
2. The request travels over **HTTP** to PHP: `GET http://server/academic_api/events.php`
3. PHP asks MySQL: `SELECT * FROM events`
4. MySQL returns rows. PHP converts them to **JSON** text.
5. Flutter reads the JSON, turns it into `Event` objects, and draws cards.

```json
[
  {"id": 1, "title": "Final Exams", "event_date": "2026-12-10", "category": "exam"},
  {"id": 2, "title": "Winter Break", "event_date": "2026-12-20", "category": "holiday"}
]
```

### Key words
| Word | Simple meaning |
|---|---|
| **Client** | The one who asks (Flutter app, admin page) |
| **Server** | The one who answers (PHP + MySQL) |
| **HTTP** | The "language" of asking and answering on the web |
| **JSON** | Text format for data: `{"name": "value"}` |
| **API** | A menu of things the server lets you ask for |

### Summary
Flutter ⇄ PHP ⇄ MySQL. Flutter never touches the database; PHP guards it. JSON is the shared language.

---

## Lesson 2 — Dart & Flutter basics

### Why
Flutter apps are built by nesting small pieces called **widgets**. Once you can read the nesting, you can read any screen.

### Concept: everything is a widget
Look at your current `main.dart`:

```dart
void main() {
  runApp(const MyApp());   // start the app with MyApp at the top
}
```
`main()` is where Dart starts. `runApp` puts your first widget on screen.

```dart
Scaffold(
  appBar: AppBar(title: const Text("Academic Calendar")),
  body: const Center(child: Text("Calendar content goes here")),
)
```
- `Scaffold` = the page frame (top bar, body, bottom bar).
- `AppBar` = top bar. `Center` = centers its child. `Text` = words.
- Widgets sit inside widgets like boxes inside boxes.

### Fix your current errors
```dart
// WRONG                          // RIGHT
icon: Icon(Icon.home)             icon: Icon(Icons.home)
```
**Difference:** `Icon` is a widget that *draws* an icon. `Icons` is the *catalog* of available pictures (`Icons.home`, `Icons.calendar_month`, `Icons.message`).

### The Event model — `lib/model/event.dart`
**Why a model?** JSON is just text/maps. If you use `event["titel"]` (typo) you find out only when the app crashes. A class gives you `event.title` and the editor catches typos.

```dart
class Event {
  final int id;
  final String title;
  final String description;
  final DateTime date;
  final String category; // exam, holiday, registration

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.category,
  });
}
```
- `final` = set once, never changed.
- `required` = you must provide it when creating an `Event`.

### Dummy data — `lib/data/dummy.dart`
**Why dummy data?** You can build the screen *before* the server exists.

```dart
import '../model/event.dart';

final List<Event> dummyEvents = [
  Event(
    id: 1,
    title: "Final Exams",
    description: "All departments, main campus",
    date: DateTime(2026, 12, 10),
    category: "exam",
  ),
  Event(
    id: 2,
    title: "Winter Break",
    description: "No classes",
    date: DateTime(2026, 12, 20),
    category: "holiday",
  ),
];
```

### The card — `lib/widgets/event_card.dart`
```dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/event.dart';

class EventCard extends StatelessWidget {
  final Event event;
  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(event.title),
        subtitle: Text(event.description),
        trailing: Text(DateFormat('MMM d').format(event.date)), // "Dec 10"
      ),
    );
  }
}
```
- `EventCard` takes one `Event` and draws it. **Why a separate widget?** Reuse: one card design, used for every event.
- `DateFormat` comes from `intl` (already in your `pubspec.yaml`).

### Summary
Widgets nest. A **model** class describes your data. **Dummy data** lets you build the UI first. A small widget (`EventCard`) draws one item.

---

## Lesson 3 — Stateless vs Stateful, lists, navigation

### Why
Your bottom bar has 3 tabs, but tapping does nothing because the selected tab (`currentIndex: 2`) is typed in permanently. Something that *changes* needs **state**.

### Differences

| | `StatelessWidget` | `StatefulWidget` |
|---|---|---|
| Changes after it appears? | No | Yes |
| Example here | `EventCard` (shows one event, never changes itself) | The page with tabs (selected tab changes) |
| How to update | Can't | Call `setState(() {...})` |

### Example: working tabs
```dart
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  int _selected = 0;   // 0 = Home, 1 = Calendar, 2 = Messages

  final _screens = const [
    HomeScreen(),
    Center(child: Text("Calendar")),
    Center(child: Text("Messages")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Academic Calendar")),
      body: _screens[_selected],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selected,
        onTap: (i) => setState(() => _selected = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Calendar"),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: "Messages"),
        ],
      ),
    );
  }
}
```
Explained:
- `_selected` is the state. The `_` means "private to this file".
- `onTap` runs when a tab is tapped, giving its number `i`.
- `setState` says *"this value changed, redraw me"*. Without it the variable changes but the screen doesn't.

### The list — `lib/Screens/home_screen.dart`
```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: dummyEvents.length,
      itemBuilder: (context, index) => EventCard(event: dummyEvents[index]),
    );
  }
}
```
`ListView.builder` builds cards only as they scroll into view — good for long lists.

(Add the imports for `dummy.dart` and `event_card.dart` at the top; the editor offers them automatically.)

### Summary
Stateless = fixed. Stateful = changes, use `setState`. `ListView.builder` + a small card widget = a scrolling list.

---

## Lesson 4 — Databases and SQL

### Why
Variables disappear when the app closes. A database keeps data permanently and lets many users share it. The admin adds an exam date once and every student sees it.

### Concept
A **database** holds **tables**. A table is like a spreadsheet: **columns** (fields) and **rows** (records).

`events` table:

| id | title | event_date | category |
|---|---|---|---|
| 1 | Final Exams | 2026-12-10 | exam |
| 2 | Winter Break | 2026-12-20 | holiday |

- **Primary key (`id`)**: a unique number per row so you can say "delete event 2".

### The four basic SQL commands (CRUD)
| Letter | Meaning | SQL | Project example |
|---|---|---|---|
| **C**reate | add | `INSERT` | Admin adds an event |
| **R**ead | get | `SELECT` | Student opens the app |
| **U**pdate | change | `UPDATE` | Admin fixes a date |
| **D**elete | remove | `DELETE` | Admin cancels an event |

```sql
SELECT * FROM events;                          -- everything
SELECT * FROM events WHERE category = 'exam';  -- only exams
SELECT * FROM events ORDER BY event_date;      -- soonest first
DELETE FROM events WHERE id = 2;               -- ALWAYS use WHERE with DELETE!
```
⚠ `DELETE FROM events;` without `WHERE` deletes **every** row.

### Differences: MySQL vs SQLite
| | MySQL | SQLite |
|---|---|---|
| Where it lives | On a server, shared by many users | A single file inside one app |
| Use for this project | ✅ Yes — all students share one calendar | ❌ Would give each phone its own private calendar |

### Summary
Database → tables → rows/columns. Learn CRUD = INSERT, SELECT, UPDATE, DELETE. Always `WHERE` on delete/update.

---

## Lesson 5 — Setting up MySQL for the project

### Why
You need a place to run PHP and MySQL on your computer. XAMPP bundles Apache (web server), PHP, and MySQL (MariaDB).

### Steps
1. Install XAMPP (or `sudo apt install apache2 php php-mysql mariadb-server`).
2. Start **Apache** and **MySQL**.
3. Open phpMyAdmin (`http://localhost/phpmyadmin`) → SQL tab → run:

```sql
CREATE DATABASE academic_calendar CHARACTER SET utf8mb4;
USE academic_calendar;

CREATE TABLE events (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(100) NOT NULL,
  description TEXT,
  event_date  DATE NOT NULL,
  category    VARCHAR(30) NOT NULL DEFAULT 'general',
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO events (title, description, event_date, category) VALUES
 ('Final Exams', 'All departments, main campus', '2026-12-10', 'exam'),
 ('Winter Break', 'No classes', '2026-12-20', 'holiday'),
 ('Spring Registration', 'Online registration opens', '2027-01-05', 'registration');
```
Explained:
- `AUTO_INCREMENT`: MySQL numbers rows for you (1, 2, 3…).
- `NOT NULL`: this column can't be empty.
- `DATE` stores `YYYY-MM-DD`; this format matters, because Dart's `DateTime.parse` reads it directly.
- `VARCHAR(100)`: short text up to 100 chars. `TEXT`: long text.

### Summary
`CREATE DATABASE`, `CREATE TABLE`, `INSERT` — three statements and you have data to test with.

---

## Lesson 6 — PHP basics

### Why
PHP runs on the server. It is the "middle person" that reads from MySQL and answers Flutter. PHP code is in `.php` files and runs **before** anything reaches the user.

### Concept
```php
<?php
$name = "Meron";                 // variables start with $
echo "Hello " . $name;           // echo prints; . joins text
$events = ["Exam", "Holiday"];   // array (a list)
foreach ($events as $e) {
    echo $e . "\n";
}
```

An **associative array** is PHP's version of a JSON object:
```php
$event = ["title" => "Final Exams", "category" => "exam"];
echo json_encode($event);   // {"title":"Final Exams","category":"exam"}
```
`json_encode` turns PHP data into JSON text; `json_decode` does the reverse.

### Connecting to MySQL with PDO — `config.php`
```php
<?php
$pdo = new PDO(
    "mysql:host=localhost;dbname=academic_calendar;charset=utf8mb4",
    "root",      // XAMPP default user
    "",          // XAMPP default password is empty
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]
);
```
- `PDO` is PHP's tool for talking to a database.
- `ERRMODE_EXCEPTION`: show real errors instead of silently failing.
- `FETCH_ASSOC`: rows come back as `["title" => ...]` arrays.

### Differences: PDO vs mysqli
Both connect PHP to MySQL. **We use PDO** because its prepared-statement syntax is simpler and it works with other databases too. Pick one and stay with it.

### ⚠ Security rule #1: prepared statements
```php
// DANGEROUS — a user can type SQL into $id (SQL injection)
$pdo->query("DELETE FROM events WHERE id = $id");

// SAFE — the value is sent separately from the command
$stmt = $pdo->prepare("DELETE FROM events WHERE id = ?");
$stmt->execute([$id]);
```
**Why:** if someone sends `id = 1 OR 1=1`, the dangerous version deletes everything. The safe version treats it as a plain value. Always use `?` placeholders.

### Summary
PHP runs on the server, `json_encode` makes JSON, PDO talks to MySQL, and **always** use prepared statements.

---

## Lesson 7 — REST APIs with PHP

### Why
Flutter and the admin page both need the same operations. One API serves both, so you write the logic once.

### Concept
A REST API uses the HTTP **method** to say *what to do* and the **URL** to say *to what*.

| Method | Meaning | CRUD | Our URL |
|---|---|---|---|
| `GET` | read | Read | `events.php` |
| `POST` | create | Create | `events.php` (with data) |
| `PUT` | update | Update | `events.php?id=3` |
| `DELETE` | remove | Delete | `events.php?id=3` |

### Differences: GET vs POST
| | GET | POST |
|---|---|---|
| Purpose | Ask for data | Send new data |
| Data goes in | URL (`?id=3`) | Request **body** (JSON) |
| Changes the database? | Never | Yes |
| Testable in browser address bar? | Yes | No (use `curl` or a form) |

### Status codes (the server's reply "mood")
| Code | Meaning |
|---|---|
| 200 | OK |
| 201 | Created (after POST) |
| 400 | Your request was bad (e.g. missing title) |
| 404 | Not found |
| 500 | Server crashed |

### The API — `events.php`
```php
<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");   // lets browsers on other addresses call us
header("Access-Control-Allow-Methods: GET, POST, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
require "config.php";

$method = $_SERVER["REQUEST_METHOD"];

if ($method === "OPTIONS") {          // browser "permission check" before POST/DELETE
    exit;
}

if ($method === "GET") {
    $stmt = $pdo->query("SELECT * FROM events ORDER BY event_date");
    echo json_encode($stmt->fetchAll());

} elseif ($method === "POST") {
    $data = json_decode(file_get_contents("php://input"), true);

    if (empty($data["title"]) || empty($data["event_date"])) {
        http_response_code(400);
        echo json_encode(["error" => "title and event_date are required"]);
        exit;
    }

    $stmt = $pdo->prepare(
        "INSERT INTO events (title, description, event_date, category) VALUES (?, ?, ?, ?)"
    );
    $stmt->execute([
        $data["title"],
        $data["description"] ?? "",
        $data["event_date"],
        $data["category"] ?? "general",
    ]);

    http_response_code(201);
    echo json_encode(["id" => $pdo->lastInsertId()]);

} elseif ($method === "DELETE") {
    $id = $_GET["id"] ?? null;
    if (!$id) {
        http_response_code(400);
        echo json_encode(["error" => "id is required"]);
        exit;
    }
    $stmt = $pdo->prepare("DELETE FROM events WHERE id = ?");
    $stmt->execute([$id]);
    echo json_encode(["deleted" => $stmt->rowCount()]);

} else {
    http_response_code(405);
    echo json_encode(["error" => "method not allowed"]);
}
```
Explained piece by piece:
- `header("Content-Type: application/json")` tells the client "I'm sending JSON".
- `Access-Control-Allow-*` lines are **CORS**. Browsers (and Flutter *web*) block calls to a different address unless the server allows it. Phones/emulators don't care, the admin page does.
- `$_SERVER["REQUEST_METHOD"]` tells us GET/POST/DELETE.
- `file_get_contents("php://input")` reads the JSON body sent by the client. **`$_POST` will not work** for JSON bodies.
- `?? ""` means "use this default if missing".
- Validation (`empty(...)`) protects the database from bad input.

### Test it (before touching Flutter!)
Browser: `http://localhost/academic_api/events.php` → you should see JSON.

```bash
curl -X POST http://localhost/academic_api/events.php \
  -H "Content-Type: application/json" \
  -d '{"title":"Orientation","event_date":"2027-02-01","category":"general"}'

curl -X DELETE "http://localhost/academic_api/events.php?id=4"
```

### Summary
Method = verb, URL = noun. GET reads, POST creates, DELETE removes. Validate input, use prepared statements, return proper status codes, and test with the browser/`curl` first.

---

## Lesson 8 — Connecting Flutter to the API

### Why
Now we replace `dummyEvents` with real data. Because the UI already works, only the data source changes.

### Step 1: add the `http` package
```bash
cd /home/meron/flu
flutter pub add http
```

### Step 2: teach `Event` to read JSON
Add to `Event` in `model/event.dart`:
```dart
factory Event.fromJson(Map<String, dynamic> json) {
  return Event(
    id: int.parse(json["id"].toString()),
    title: json["title"],
    description: json["description"] ?? "",
    date: DateTime.parse(json["event_date"]),   // "2026-12-10" works directly
    category: json["category"],
  );
}
```
**Why `int.parse(json["id"].toString())`?** PHP/MySQL may send numbers as strings (`"1"`). This handles both.

### Step 3: the service — `lib/services/api_service.dart`
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/event.dart';

class ApiService {
  // Android emulator: 10.0.2.2 means "my computer".  Real phone: use your PC's IP.
  static const baseUrl = "http://10.0.2.2/academic_api";

  static Future<List<Event>> fetchEvents() async {
    final response = await http.get(Uri.parse("$baseUrl/events.php"));

    if (response.statusCode != 200) {
      throw Exception("Server error ${response.statusCode}");
    }

    final List data = jsonDecode(response.body);
    return data.map((item) => Event.fromJson(item)).toList();
  }
}
```
Explained:
- `Future` = "a value that will arrive later" (network takes time).
- `async/await` = wait for the answer without freezing the screen.
- `jsonDecode` turns JSON text into Dart lists/maps; `.map(...).toList()` turns each map into an `Event`.

**Where to point `baseUrl`:**

| Running on | Use |
|---|---|
| Android emulator | `10.0.2.2` |
| Real phone (same Wi-Fi) | Your PC's IP, e.g. `192.168.1.5` |
| Flutter web / Linux desktop | `localhost` |

(`localhost` inside an Android emulator means the emulator itself, a very common mistake.)

Plain `http://` on a real Android 9+ device needs cleartext permission in `android/app/src/main/AndroidManifest.xml`: add `android:usesCleartextTraffic="true"` to the `<application>` tag, and `<uses-permission android:name="android.permission.INTERNET"/>` above it. Fine for learning; use HTTPS in production.

### Step 4: show it with `FutureBuilder`
Replace `HomeScreen`'s body:
```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Event>>(
      future: ApiService.fetchEvents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Could not load events\n${snapshot.error}"));
        }
        final events = snapshot.data!;
        return ListView.builder(
          itemCount: events.length,
          itemBuilder: (context, i) => EventCard(event: events[i]),
        );
      },
    );
  }
}
```
**Why three branches?** Real networks have three states: loading, failed, success. A good app shows all three, never a blank screen.

### Difference: dummy vs API data
| | `dummyEvents` | `ApiService.fetchEvents()` |
|---|---|---|
| Available | instantly | after a delay |
| Can fail | no | yes (no Wi-Fi, server off) |
| Type | `List<Event>` | `Future<List<Event>>` |

### Summary
`http.get` → `jsonDecode` → `Event.fromJson` → `FutureBuilder`. Handle loading, error, and success.

---

## Lesson 9 — AJAX with JavaScript (the admin page)

### Why
Without AJAX, adding an event means the whole page reloads. **AJAX** = the page talks to the server in the background and updates only part of itself. It feels instant.

### Concept
"AJAX" is an idea, not a library. Modern JS does it with `fetch()`.

### Differences: ways to do AJAX
| Tool | Notes |
|---|---|
| `XMLHttpRequest` | Old, verbose. You'll see it in old tutorials |
| `fetch()` | Modern, built into browsers, **what we use** |
| jQuery `$.ajax` | Needs a library; fine but unnecessary now |
| Axios | A library wrapping fetch; useful in big projects |

Also: **AJAX vs normal form submit**. A normal `<form action=...>` reloads the page; AJAX doesn't.

### `admin.html`
```html
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><title>Admin - Academic Calendar</title></head>
<body>
  <h1>Manage Events</h1>

  <form id="eventForm">
    <input id="title" placeholder="Title" required>
    <input id="date" type="date" required>
    <select id="category">
      <option value="exam">Exam</option>
      <option value="holiday">Holiday</option>
      <option value="registration">Registration</option>
    </select>
    <button type="submit">Add</button>
  </form>
  <p id="message"></p>

  <ul id="eventList"></ul>

  <script src="admin.js"></script>
</body>
</html>
```

### `admin.js`
```js
const API = "events.php";   // same folder as admin.html, so no CORS trouble

async function loadEvents() {
  const response = await fetch(API);
  const events = await response.json();

  const list = document.getElementById("eventList");
  list.innerHTML = "";
  events.forEach(ev => {
    const li = document.createElement("li");
    li.textContent = `${ev.event_date} - ${ev.title} (${ev.category}) `;

    const btn = document.createElement("button");
    btn.textContent = "Delete";
    btn.onclick = () => deleteEvent(ev.id);

    li.appendChild(btn);
    list.appendChild(li);
  });
}

async function addEvent(e) {
  e.preventDefault();                       // stop the normal page reload
  const body = {
    title: document.getElementById("title").value,
    event_date: document.getElementById("date").value,
    category: document.getElementById("category").value,
  };

  const response = await fetch(API, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

  const msg = document.getElementById("message");
  if (response.ok) {
    msg.textContent = "Event added!";
    e.target.reset();
    loadEvents();                           // refresh the list, no page reload
  } else {
    const err = await response.json();
    msg.textContent = "Error: " + err.error;
  }
}

async function deleteEvent(id) {
  if (!confirm("Delete this event?")) return;
  await fetch(`${API}?id=${id}`, { method: "DELETE" });
  loadEvents();
}

document.getElementById("eventForm").addEventListener("submit", addEvent);
loadEvents();
```
Explained:
- `async/await` is the same idea as Dart's: wait for the server without freezing the page.
- `e.preventDefault()` is the key AJAX trick: it cancels the page reload.
- `JSON.stringify` turns a JS object into JSON text for the request body, which matches what `json_decode(php://input)` expects in PHP.
- After each change we call `loadEvents()` so the list updates in place.
- `textContent` (not `innerHTML`) inserts titles safely; it prevents someone from injecting scripts through an event title.

Put `admin.html`, `admin.js`, `events.php`, `config.php` in the same folder and open `http://localhost/academic_api/admin.html`.

> Note: this page has **no password**, so anyone can open it. Fine for learning on your own PC; add login (Phase 6) before putting it online.

### Summary
AJAX = background request + update part of the page. Use `fetch`, `preventDefault`, JSON bodies, and re-load the list after changes.

---

## Lesson 10 — Debugging checklist

Work from the database upward. Find the first layer that fails.

| Symptom | Check |
|---|---|
| Flutter shows error / blank | Open the API URL in a browser. Does it show JSON? |
| Browser shows PHP error text | Check `config.php` user/password/database name |
| Browser shows "connection refused" | Apache/MySQL not started in XAMPP |
| Empty `[]` | Table has no rows; check phpMyAdmin |
| Works in browser, fails in Android emulator | Using `localhost` instead of `10.0.2.2` |
| Admin page: "blocked by CORS policy" | Missing `Access-Control-Allow-*` headers, or page opened from another address |
| POST gives 400 | `Content-Type: application/json` header missing, or empty fields |
| Flutter: `type 'String' is not a subtype of 'int'` | `id` arrives as `"1"`; use `int.parse(json["id"].toString())` |
| Date parse crash | Column isn't `YYYY-MM-DD` |

Tools: browser DevTools → **Network** tab (see every request and reply), PHP error log, Flutter `print(response.body)`.

---

## Lesson 11 — Cheat sheet

| Concept | One-line meaning | Where in project |
|---|---|---|
| Widget | Building block of Flutter UI | `EventCard`, `HomeScreen` |
| Stateless / Stateful | Fixed / changes with `setState` | card / tabbed page |
| Model | Class describing your data | `Event` |
| Future / async | Result arrives later | `fetchEvents()` |
| Database / table | Permanent storage / spreadsheet | `events` |
| CRUD | Create, Read, Update, Delete | INSERT, SELECT, UPDATE, DELETE |
| PHP | Server-side language | `events.php` |
| PDO + prepared stmt | Safe DB access | `config.php`, `?` placeholders |
| REST API | URL + method = action | GET/POST/DELETE `events.php` |
| JSON | Text format for data | request and response bodies |
| CORS | Browser rule about cross-address calls | headers in `events.php` |
| AJAX / fetch | Background request from JS | `admin.js` |

### Suggested learning pace
- Phase 1 (Flutter, dummy data): 3–4 days
- Phase 2–3 (MySQL + PHP API): 3–4 days
- Phase 4 (connect Flutter): 2 days
- Phase 5 (admin AJAX): 2 days

Build one phase at a time and test each before moving on.

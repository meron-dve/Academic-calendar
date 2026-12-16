-- Academic Calendar database
-- Run with:  sudo mysql < schema.sql

CREATE DATABASE IF NOT EXISTS academic_calendar CHARACTER SET utf8mb4;
USE academic_calendar;

-- 1. USERS: admins, students and parents all live in one table.
--    The "role" column says which kind of person it is.
CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,      -- never store the real password
  role          ENUM('admin','student','parent') NOT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. PARENT_STUDENT: links a parent to their child(ren).
--    One parent can have many children; one student can have two parents.
CREATE TABLE parent_student (
  parent_id  INT NOT NULL,
  student_id INT NOT NULL,
  PRIMARY KEY (parent_id, student_id),
  FOREIGN KEY (parent_id)  REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. EVENTS: the calendar itself.
--    "audience" decides who sees the event.
CREATE TABLE events (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(100) NOT NULL,
  description TEXT,
  event_date  DATE NOT NULL,
  category    VARCHAR(30) NOT NULL DEFAULT 'general',
  audience    ENUM('all','students','parents') NOT NULL DEFAULT 'all',
  created_by  INT NULL,                     -- which admin added it
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

-- 4. MESSAGES: powers the "Messages" tab.
CREATE TABLE messages (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  sender_id   INT NOT NULL,
  receiver_id INT NOT NULL,
  body        TEXT NOT NULL,
  is_read     BOOLEAN NOT NULL DEFAULT FALSE,
  sent_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sender_id)   REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Sample events (users are created later through PHP so passwords get hashed properly)
INSERT INTO events (title, description, event_date, category, audience) VALUES
 ('Final Exams',         'All departments, main campus', '2026-12-10', 'exam',         'all'),
 ('Winter Break',        'No classes',                   '2026-12-20', 'holiday',      'all'),
 ('Spring Registration', 'Online registration opens',    '2027-01-05', 'registration', 'students'),
 ('Parents Meeting',     'Progress discussion',          '2027-01-15', 'meeting',      'parents');

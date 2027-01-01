CREATE TABLE categories (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE plans (id INTEGER PRIMARY KEY, title TEXT);
CREATE TABLE exercises (id INTEGER PRIMARY KEY, name TEXT, category_id INTEGER, kind TEXT);
CREATE TABLE workouts (id INTEGER PRIMARY KEY, plan_id INTEGER, started_at TEXT, ended_at TEXT);
CREATE TABLE exercise_sets (
  id INTEGER PRIMARY KEY,
  exercise_id INTEGER,
  workout_id INTEGER,
  timestamp TEXT,
  reps REAL,
  load_kg REAL,
  body_weight_kg REAL,
  duration_ms INTEGER,
  distance_metres REAL,
  notes TEXT
);
CREATE TABLE body_weights (id INTEGER PRIMARY KEY, timestamp TEXT, weight_kg REAL);

INSERT INTO categories VALUES (1, 'Chest'), (2, 'Legs');
INSERT INTO plans VALUES (1, 'Morning training');
INSERT INTO exercises VALUES
  (1, 'Bench press', 1, 'strength'),
  (2, 'Running', 2, 'cardio');
INSERT INTO workouts VALUES (1, 1, '2026-08-04 09:00:00', '2026-08-04 09:45:00');
INSERT INTO exercise_sets VALUES
  (1, 1, 1, '2026-08-04 09:05:00', 8, 60.5, 68, 0, 0, '  steady   reps  '),
  (2, 1, 1, '2026-08-04 09:10:00', 6, 62.5, 68, 0, 0, ''),
  (3, 2, 1, '2026-08-04 09:15:00', 0, 0, 68, 1500000, 5000, 'easy'),
  (4, 1, NULL, '2026-08-05 10:00:00', 4, 55, 0, 0, 0, ''),
  (5, 1, 1, '2026-08-04 09:20:00', 0, 0, 0, 0, 0, 'empty');
INSERT INTO body_weights VALUES
  (1, '2026-08-04 08:00:00', 68.3),
  (2, '2026-08-05 08:00:00', 0);

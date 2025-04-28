CREATE TABLE users (
  username TEXT PRIMARY KEY,
  email TEXT NOT NUll,
  role TEXT NOT NULL,
  year_of_study TEXT,
  verified BOOLEAN DEFAULT 0,

  profile_pic TEXT,
  goals TEXT,
  background TEXT,

  iv BLOB NOT NULL,
  salt BLOB NOT NULL,
  data_crypt BLOB NOT NULL,
  mentee_count INTEGER DEFAULT 0
);

CREATE TABLE applications (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mentee_username TEXT,
  mentor_username TEXT,
  justification TEXT,
  status TEXT DEFAULT 'pending', 
  created_at DATETIME
);

CREATE TABLE reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  reporter TEXT,
  reported_user TEXT,
  role TEXT,
  reason TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE matches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mentor_username TEXT NOT NULL,
  mentee_username TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

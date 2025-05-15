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
  mentee_count INTEGER DEFAULT 0,
  mentee_capacity INTEGER,
  experienced_badge BOOLEAN DEFAULT FALSE,
  first_name TEXT,
  last_name TEXT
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

CREATE TABLE withdrawals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  requester TEXT NOT NULL,
  target TEXT NOT NULL,
  role TEXT CHECK(role IN ('Mentor', 'Mentee')) NOT NULL,
  justification TEXT NOT NULL,
  status TEXT CHECK(status IN('pending', 'approved', 'denied')) DEFAULT 'pending',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE default_settings (
  key TEXT PRIMARY KEY,
  value TEXT
);

CREATE TABLE flagged_users (
  username TEXT PRIMARY KEY,
  reason TEXT NOT NULL,
  flagged_by TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  status TEXT DEFAULT 'flagged',
);

CREATE TABLE archived_users (
  username TEXT PRIMARY KEY,
  email TEXT,
  role TEXT,
  deleted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  deleted_by TEXT,
  reason TEXT
);
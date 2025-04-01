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
  data_crypt BLOB NOT NULL
);
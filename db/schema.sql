CREATE TABLE users (
  username TEXT PRIMARY KEY,
  email TEXT,
  iv BLOB,
  salt BLOB,
  data_crypt BLOB,
  job TEXT
);
-- ساخت جدول کلاس‌ها
CREATE TABLE classes (
  classId TEXT PRIMARY KEY,
  password TEXT,
  teacher TEXT
);

-- ساخت جدول پیام‌ها
CREATE TABLE messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  classId TEXT,
  user TEXT,
  text TEXT,
  time TEXT
);

-- ساخت جدول کاربران آنلاین
CREATE TABLE online_users (
  username TEXT,
  classId TEXT,
  lastSeen INTEGER,
  role TEXT,
  PRIMARY KEY (username, classId)
);

-- ساخت جدول تخته سفید
CREATE TABLE whiteboard (
  classId TEXT PRIMARY KEY,
  data TEXT
);

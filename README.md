# 🎓 کلاس مجازی - Virtual Classroom

یک اپلیکیشن کلاس مجازی قدرتمند با قابلیت چت real-time، تخته سفید، آپلود فایل و PWA که روی **Cloudflare Workers** اجرا می‌شود.

## ✨ امکانات

| امکان | توضیحات |
|-------|---------|
| 🔐 **سیستم احراز هویت** | ورود با نام و شناسه کلاس، رمز عبور فقط برای معلم |
| 💬 **چت real-time** | ارسال و دریافت پیام با آپدیت خودکار هر ۲ ثانیه |
| 📊 **تخته سفید** | فقط معلم می‌تواند روی تخته سفید رسم کند |
| 📎 **آپلود فایل** | آپلود عکس (فشرده‌سازی خودکار) و فایل‌های PDF, ZIP, DOC |
| 👥 **افراد آنلاین** | نمایش لیست افراد آنلاین در کلاس |
| 🔗 **لینک جلسه** | تنظیم لینک جلسه آنلاین (مثل Skyroom) |
| 📱 **PWA** | قابل نصب روی موبایل و کار آفلاین |
| 🗑️ **مدیریت کلاس** | حذف پیام‌ها و پاک کردن کلاس توسط معلم |

## 🏗️ معماری

```
Cloudflare Workers
├── D1 Database (SQLite)
│   ├── classes (شناسه کلاس، رمز، نام معلم)
│   ├── messages (پیام‌های چت)
│   ├── online_users (کاربران آنلاین)
│   └── whiteboard (داده‌های تخته سفید)
│
└── KV Storage
    ├── class_{id}_{timestamp}_{filename} (فایل‌های آپلودی)
    └── meeting_{id} (لینک جلسه آنلاین)
```

## 🚀 نصب و راه‌اندازی

### پیش‌نیازها

- Node.js 18+
- حساب Cloudflare (رایگان)
- Wrangler CLI

### ۱. نصب Wrangler

```bash
npm install -g wrangler
```

### ۲. کلون پروژه

```bash
git clone https://github.com/naderuser/classroom.git
cd classroom
```

### ۳. ساخت دیتابیس D1

```bash
wrangler d1 create classroom-db
```

خروجی دستور بالا یک `database_id` می‌دهد. آن را در فایل `wrangler.toml` جایگزین کنید:

```toml
[[d1_databases]]
binding = "DB"
database_name = "classroom-db"
database_id = "YOUR_DATABASE_ID_HERE"  # ← اینجا
```

### ۴. ساخت جداول دیتابیس

فایل `schema.sql` را بسازید:

```sql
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
```

اجرای اسکیما:

```bash
wrangler d1 execute classroom-db --file=schema.sql --local
wrangler d1 execute classroom-db --file=schema.sql --remote
```

### ۵. ساخت KV Namespace

```bash
wrangler kv:namespace create FILES_KV
```

یک `id` دریافت می‌کنید. آن را در `wrangler.toml` جایگزین کنید:

```toml
[[kv_namespaces]]
binding = "FILES_KV"
id = "YOUR_KV_ID_HERE"  # ← اینجا
```

### ۶. دیپلوی

```bash
wrangler deploy
```

## 📖 راهنمای استفاده

### برای معلمان

1. **ساخت کلاس جدید:**
   - وارد شوید با یک نام و شناسه کلاس دلخواه
   - رمز عبور تعیین کنید
   - شما به عنوان **معلم** ثبت می‌شوید

2. **استفاده از امکانات معلم:**
   - 📊 می‌توانید روی تخته سفید رسم کنید
   - ❌ می‌توانید پیام‌ها را حذف کنید
   - 🗑️ می‌توانید کل کلاس را پاک کنید
   - 🔗 می‌توانید لینک جلسه آنلاین تنظیم کنید
   - 📋 لینک دعوت دانش‌آموزان را کپی کنید

### برای دانش‌آموزان

1. **ورود به کلاس:**
   - روی لینک دعوت کلیک کنید یا شناسه کلاس را وارد کنید
   - نام خود را بنویسید (بدون رمز)
   - شما به عنوان **دانش‌آموز** وارد می‌شوید

2. **امکانات دانش‌آموز:**
   - 💬 ارسال پیام
   - 📷 آپلود عکس
   - 📄 دانلود فایل‌ها
   - 👁️ مشاهده تخته سفید (فقط مشاهده، بدون رسم)
   - 🎙️ ورود به جلسه آنلاین

## 🔧 API Endpoints

| Method | Endpoint | توضیحات |
|--------|----------|---------|
| POST | `/api/login` | ثبت‌نام/ورود |
| POST | `/api/logout` | خروج |
| POST | `/api/heartbeat` | ثبت حضور آنلاین |
| GET | `/api/get-messages` | دریافت پیام‌ها |
| POST | `/api/send-message` | ارسال پیام |
| POST | `/api/delete-message` | حذف پیام (فقط معلم) |
| POST | `/api/clear-class` | پاک کردن کلاس (فقط معلم) |
| POST | `/api/upload-file` | آپلود فایل |
| GET | `/api/get-whiteboard` | دریافت تخته سفید |
| POST | `/api/update-whiteboard` | ذخیره تخته سفید |
| POST | `/api/set-meeting-link` | تنظیم لینک جلسه |
| GET | `/api/get-meeting-link` | دریافت لینک جلسه |

## 📱 نصب به عنوان PWA

این اپلیکیشن از PWA (Progressive Web App) پشتیبانی می‌کند:

1. در مرورگر موبایل به آدرس اپلیکیشن بروید
2. از منوی مرورگر گزینه **"Add to Home Screen"** را بزنید
3. آیکون اپ روی صفحه اصلی ظاهر می‌شود

## 🛠️ توسعه محلی

```bash
# اجرای محلی
wrangler dev

# تست با curl
curl -X POST https://classroom.your-subdomain.workers.dev/api/login \
  -H "Content-Type: application/json" \
  -d '{"username": "معلم", "classId": "math-101", "password": "1234"}'
```

## 📁 ساختار فایل‌ها

```
classroom/
├── worker.js         # کد اصلی Worker
├── wrangler.toml     # تنظیمات Wrangler
├── schema.sql        # اسکیمای دیتابیس
└── README.md        # مستندات
```

## 🌐 متغیرهای محیطی

در صورت نیاز، متغیرهای محیطی را در Cloudflare Dashboard تنظیم کنید:

| متغیر | توضیحات |
|-------|---------|
| - | همه تنظیمات در wrangler.toml |

## 📄 لایسنس

MIT License

## 🤝 مشارکت

برای گزارش باگ یا پیشنهاد ویژگی جدید، Issue بزنید.

---

ساخته شده با ❤️ روی Cloudflare Workers
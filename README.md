# OpenCode Dashboard — Hostless (branch: `hostless`)

این برنچ نسخه‌ی **Hostless** پروژه است (برنچ `main` نسخه‌ی DockHosting را نگه می‌دارد و دست نخورده باقی می‌ماند).

Hostless یک PaaS شبیه DockHosting است که از گیت‌هاب دپلوی می‌گیرد، ولی قراردادش فرق دارد:
- اپ باید روی `0.0.0.0:$PORT` گوش بدهد (پورت را Hostless ست می‌کند).
- فایل‌سیستم read-only است، به‌جز `/root` و `/tmp` — به همین دلیل ورک‌اسپیس و دیتای اوپن‌کد زیر `/root` گذاشته شده‌اند.
- پلن Free همیشه روشن است و نمی‌خوابد، ولی استخر منابعش محدود است: **0.3 vCPU / 512 MiB** برای همه‌ی پروژه‌ها. فایل `hostless.yaml` دقیقاً با همین اندازه تنظیم شده.

## قدم ۱ — ساخت حساب و اپ در Hostless

1. در [web.hostless.cloud](https://web.hostless.cloud) با گیت‌هاب ثبت‌نام کن (اکانت جدید از اول روی پلن Free شروع می‌شود).
2. یه **Project** بساز (یا از پروژه‌ی پیش‌فرض استفاده کن).
3. **Create resource → App** را بزن و یه اسم بده، مثلاً `opencode-dashboard`.

## قدم ۲ — اتصال ریپو

1. **GitHub** را انتخاب کن؛ اگه وصل نیست **Connect GitHub** را بزن.
2. اپ Hostless روی گیت‌هاب را روی ریپوی خودت نصب کن: `assiiifrashii-star/opencode-dockhosting` (گزینه‌ی **Only select repositories**).
3. برنچ را **`hostless`** انتخاب کن.

## قدم ۳ — تنظیمات بیلد و اجرا

- **Build System:** ‏`Docker`
- **Start Command:** اگه فیلدش را خواست، این را بذار (در `hostless.yaml` هم هست و بعد از دپلوی اعمال می‌شود):

  ```
  opencode serve --hostname 0.0.0.0 --port $PORT
  ```

## قدم ۴ — متغیرها

در بخش **Environment** این‌ها را اضافه کن (⚠️ هرگز داخل گیت نذار):

| متغیر | مقدار |
|---|---|
| `OPENCODE_PASSWORD` | رمز داشبورد |
| `ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY` | کلید API پرووایدر مدل |

متغیر `PORT` را وارد نکن — Hostless خودش ست می‌کند.

## قدم ۵ — دپلوی و ورود

1. **Create App / Deploy** را بزن و تا Healthy شدن صبر کن.
2. آدرس اپ (URL که داشبورد نشان می‌دهد) را باز کن.
3. ورود: یوزرنیم `opencode` و رمز همان `OPENCODE_PASSWORD`.

از این به بعد هر push به برنچ `hostless` خودش اتوماتیک دیپلوی می‌شود. جلسات و فایل‌ها چون روی `/root` هستند با هر ری‌استارت پاک می‌شوند (مثل DockHosting)؛ برای ماندگاری، بعداً می‌توانی یه Disk به اپ وصل کنی.

## اجرای لوکال با docker (تست)

```bash
docker build -t opencode-dash .
docker run -d --name opencode-dash -p 4096:4096 \
  -e PORT=4096 -e OPENCODE_PASSWORD="a-long-secret" \
  opencode-dash
# http://localhost:4096  →  username: opencode
```

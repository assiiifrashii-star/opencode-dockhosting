# OpenCode Dashboard on DockHosting

این ریپو یک `Dockerfile` دارد که سرور وب اوپن‌کد (`opencode serve`) را روی ایمیج رسمی اجرا می‌کند؛ خروجی‌اش این است که **لینک دپلوی DockHosting تبدیل به داشبورد وب OpenCode می‌شود**.

طراحی برای اولین دپلوی بدون خطا: بیلد فقط یک pull از ایمیج عمومی رسمی است (هیچ `apk add` یا نصب اضافه‌ای ندارد)، پورت روی **4096 ثابت** است و رمز از Variables خوانده می‌شود، نه از گیت.

## قدم ۱ — ساخت ریپو در GitHub

1. برو به <https://github.com/new>
2. نام ریپو: `opencode-dockhosting` (خصوصی یا عمومی فرقی ندارد)
3. **تیک «Add a README» را نزن** — ریپو باید کاملاً خالی باشد.
4. دکمه **Create repository** را بزن.

## قدم ۲ — آپلود فایل‌ها (push)

```bash
git remote add origin https://github.com/YOUR_USERNAME/opencode-dockhosting.git
git push -u origin main
```

> اگر با خطای احراز هویت مواجه شدی، موقع push رمز نزن؛ GitHub ازت یک **Personal Access Token** می‌خواهد (Settings → Developer settings → Personal access tokens → Tokens (classic) با دسترسی `repo`).

## قدم ۳ — اتصال به DockHosting

1. در [app.dockhosting.dev](https://app.dockhosting.dev) پروژه جدید بساز: **Where's your code? → GitHub**، ریپوی بالا و برنچ `main` را انتخاب کن.
2. آدرس دلخواهت را انتخاب کن، مثلاً `opencode-panel` → لینک نهایی می‌شود:
   `https://opencode-panel.dockhosting.cloud`
3. متغیرها را **قبل از اولین Deploy** وارد کن (در صفحه Setup یا تب **Variables** پروژه):

   | متغیر | مقدار |
   |---|---|
   | `OPENCODE_PASSWORD` | رمز داشبورد (⚠️ هرگز داخل گیت یا Dockerfile نذار) |
   | `ANTHROPIC_API_KEY` (یا کلید پرووایدر دلخواه) | کلید API مدل |

   ⚠️ متغیر `PORT` اضافه **نکن** — پورت سرور روی 4096 ثابت است.
   اگر Variables را بعد از Deploy اضافه کردی، یک بار **Redeploy** بزن تا اعمال شود.

4. در **Settings** پروژه دقیقاً این‌ها را ست کن:

   - **Port:** `4096`
   - **Start command:** خالی
   - **Health check:** خالی

5. **Deploy** را بزن و تا Live شدن صبر کن.

## قدم ۴ — ورود به داشبورد

لینک `https://opencode-panel.dockhosting.cloud` را در مرورگر باز کن:

- **Username:** `opencode`
- **Password:** همان `OPENCODE_PASSWORD` که در Variables گذاشتی

## اگر خطای 502 دیدی

معمولاً یعنی پورت مسیریابی با پورت گوش‌دهی یکی نیست. چک کن: **Settings → Port = 4096** باشد، متغیر `PORT` دستی تعریف نکرده باشی، و در لاگ‌های دپلوی خطای `pull` یا `exit` نباشد.

## نکات مهم

- **پلن Free بعد از ۱ ساعت بی‌کاری می‌خوابد** و با بازدید بعدی چند ثانیه طول می‌کشد تا بیدار شود؛ برای استفاده دائمی پلن Hobby (۵ دلار) لازم است.
- **فایل‌های داخل کانتینر با هر redeploy پاک می‌شوند.** جلسات در `~/.local/share/opencode` ذخیره می‌شوند؛ برای ماندگاری آن‌ها در پلن‌های پولی از Persistent Storage استفاده کن و مسیر `/root/.local/share/opencode` را به آن mount کن.
- **امنیت:** این داشبورد دسترسی اجرای دستور داخل کانتینر می‌دهد و آدرسش عمومی است. رمز را طولانی و قوی انتخاب کن و هرگز در گیت کامیتش نکن. اگر `OPENCODE_PASSWORD` ست نشده باشد، سرور با یک رمز رندوم بالا می‌آید که در لاگ کانتینر چاپ می‌شود.
- **آپدیت نسخه اوپن‌کد:** در Dockerfile خط `FROM ghcr.io/anomalyco/opencode:2.6.6` را به نسخه جدیدتر تغییر بده و push کن.

## اجرای لوکال با docker (تست قبل از دپلوی)

```bash
docker build -t opencode-dash .
docker run -d --name opencode-dash -p 4096:4096 \
  -e OPENCODE_PASSWORD="a-long-secret" \
  -e ANTHROPIC_API_KEY \
  opencode-dash
# http://localhost:4096  →  username: opencode
```

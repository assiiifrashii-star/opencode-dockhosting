# OpenCode Dashboard — DockHosting & Hostless

این ریپو یک `Dockerfile` دارد که سرور وب اوپن‌کد (`opencode serve`) را روی ایمیج رسمی اجرا می‌کند؛ خروجی‌اش این است که **لینک دپلوی پلتفرم تبدیل به داشبورد وب OpenCode می‌شود**. فایل `hostless.yaml` کانفیگ Hostless را داخل ریپو نگه می‌دارد (روی DockHosting بی‌اثر است).

تفاوت دو پلتفرم در قرارداد اجراست:
- **Hostless:** اپ باید روی `0.0.0.0:$PORT` گوش بدهد، روت read-only است (به‌جز `/root` و `/tmp`)، پلن رایگانش نمی‌خوابد ولی استخر منابعش `0.3 vCPU / 512 MiB` است — `hostless.yaml` دقیقاً با همین اندازه تنظیم شده.
- **DockHosting:** روی پورت `EXPOSE` مسیریابی می‌کند؛ پلن رایگانش بعد از ۱ ساعت بی‌کاری می‌خوابد.

## استقرار روی Chronlink

1. در [chronlink.com/signup](https://www.chronlink.com/signup) با **GitHub** ثبت‌نام کن (پلن Sandbox رایگان و بدون کارت: 0.5vCPU / 1GB RAM؛ ثبت‌نام با ایمیل کد ۶ رقمی می‌خواهد، با گیت‌هاب مستقیم وارد می‌شوی).
2. از داشبورد **Import from GitHub** (یا ‏`+ New App → Docker / Compose`) → ریپوی `opencode-dockhosting` و برنچ `main` را انتخاب کن. داکرفایل روت ریپو خودکار پیدا می‌شود.
3. **Container Port = ‏4096** بذار (مطابق `EXPOSE` داکرفایل) و Start Command اختیاری را خالی بذار تا CMD داکرفایل اجرا شود.
4. در تب **Environment**: ‏`OPENCODE_PASSWORD` + کلید پرووایدرت (`ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY`). متغیر `PORT` وارد نکن. (طبق داکس، تغییر متغیرها روی دپلوی/ری‌استارت بعدی اعمال می‌شود — اگه بعد از دپلوی اضافه‌شان کردی یه بار **Deploy/Restart** بزن.)
5. **Deploy** → بعد از Healthy شدن، آدرس `*.chronlink.site` را باز کن → لاگین: `opencode` + رمزت.

کانتینرهای Chronlink persistent و always-on هستند و WebSocket/SSE را نیتیو پشتیبانی می‌کنند (برای ریل‌تایم داشبورد لازم است). هر push به `main` بیلد و کات‌اورِ healthchecked جدید می‌سازد و قبلی تا سالم‌شدن نسخه‌ی جدید سرو می‌دهد.

## استقرار روی Railway

1. در [railway.com](https://railway.com) با گیت‌هاب لاگین کن (اکانت جدید تریال ۳۰ روزه دارد: بدون کارت، بدون خواب، تا 1GB رم).
2. **New Project → Deploy from GitHub repo** → ریپو و برنچ `main` را انتخاب کن. Railway داکرفایل روت ریپو را خودکار پیدا و بیلد می‌کند.
3. در تب **Variables** بذار: `OPENCODE_PASSWORD` + کلید پرووایدرت (`ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY`). متغیر `PORT` را دست نزن (Railway خودش ست می‌کند و داکرفایل ما همان را می‌خواند).
4. توی تنظیمات سرویس **Generate Domain** را بزن تا دامنه‌ی `*.up.railway.app` بگیری، صبر کن دیپلوی Healthy شود، بازش کن → لاگین: `opencode` + رمزت.

## استقرار روی Belmo

⚠️ روی پلن رایگان Starter بیلد Dockerfile مجاز نیست (Pro می‌خواهد) — برای تست رایگان از این پلتفرم استفاده نکن.

1. در [dashboard.belmo.io](https://dashboard.belmo.io/signup) با گیت‌هاب ثبت‌نام کن (پلن Starter رایگان، بدون کارت، همیشه روشن).
2. اپ Belmo را روی همین ریپو نصب کن و یه **Service** از نوع HTTP/API بساز؛ ریپو و برنچ `main` را انتخاب کن.
3. Belmo داکرفایل روت ریپو را پیدا می‌کند و ترافیک را به پورت `EXPOSE 4096` مسیریابی می‌کند؛ Start Command را خالی بذار تا CMD داکرفایل اجرا شود.
4. در متغیرهای محیطی سرویس بذار: `OPENCODE_PASSWORD` + کلید پرووایدرت (`ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY`). متغیر `PORT` وارد نکن.
5. **Deploy** بزن، صبر کن Healthy شود، بعد آدرسی که داشبورد می‌دهد را باز کن → لاگین: `opencode` + رمزت.

## استقرار روی Hostless

1. در [web.hostless.cloud](https://web.hostless.cloud) با گیت‌هاب ثبت‌نام کن (اکانت جدید روی پلن Free شروع می‌شود).
2. **Create resource → App** و یه اسم بده (مثلاً `opencode-dashboard`).
3. گیت‌هاب را وصل کن، اپ Hostless را روی همین ریپو نصب کن و برنچ **`main`** را انتخاب کن.
4. **Build System = Docker**. اگه Start Command خواست، این را بذار (در `hostless.yaml` هم هست):

   ```
   opencode serve --hostname 0.0.0.0 --port $PORT
   ```

5. در **Environment**: ‏`OPENCODE_PASSWORD` + کلید پرووایدرت (`ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY`). متغیر `PORT` وارد نکن.
6. **Create App / Deploy** → صبر کن Healthy بشه → URL اپ را باز کن → لاگین: `opencode` + رمزت.

## استقرار روی EthioDeploy

1. در [ethiodeploy.com](https://ethiodeploy.com) با گیت‌هاب ثبت‌نام کن (پلن رایگان بدون کارت است).
2. اپ EthioDeploy را روی همین ریپو نصب کن و **New Project** بساز؛ ریپو و برنچ `main` را انتخاب کن.
3. توی **Settings → Build & Deploy**: ‏**Builder = Dockerfile** را انتخاب کن و **Start Command** را روی `opencode serve --hostname 0.0.0.0 --port $PORT` بذار (چون EthioDeploy روی PORT خودش یعنی 3000 روت می‌کند). فایل `hostless.yaml` روی EthioDeploy بی‌اثر است.
4. در بخش **Environment variables**: ‏`OPENCODE_PASSWORD` + کلید پرووایدرت (`ANTHROPIC_API_KEY` یا `OPENROUTER_API_KEY`) را اضافه کن؛ برای رمز اگه گزینه‌ی **Runtime only** دارد فعالش کن. متغیر `PORT` وارد نکن (EthioDeploy خودش `PORT=3000` می‌دهد و داکرفایل ما همان را می‌خواند).
5. **Deploy** → بعد از پاس‌شدن health check، سایت روی `<project>.ethiodeploy.app` بالا می‌آید → لاگین: `opencode` + رمزت.

⚠️ پلن رایگان EthioDeploy فقط **256MB رم** دارد و بعد از ۳۰ دقیقه بی‌کاری می‌خوابد (اولین بازدید چند ثانیه طول می‌کشد). اگه اوپن‌کد با ارور OOM/crash بالا نیامد، محدودیت رم رایگان است نه کانفیگ.

## استقرار روی DockHosting

1. در [app.dockhosting.dev](https://app.dockhosting.dev) پروژه از GitHub بساز، ریپو و برنچ `main` را انتخاب کن.
2. در تب **Variables** بذار: `OPENCODE_PASSWORD` + کلید پرووایدرت + **`PORT=4096`**.
3. در **Settings** پروژه: **Port = 4096**، **Start command** خالی، **Health check** خالی.
4. **Deploy** → لینک `your-app.dockhosting.cloud` را باز کن → لاگین: `opencode` + رمزت.

## نکات مشترک

- رمز را **فقط** در Variables/Environment پلتفرم بذار، هرگز در گیت کامیت نکن.
- جلسات و فایل‌ها ephemeral ـ‌اند و با ری‌استارت/دپلوی پاک می‌شوند؛ برای ماندگاری باید بعداً دیسک وصل کنی.
- **امنیت:** این داشبورد دسترسی اجرای دستور می‌دهد و آدرسش عمومی است؛ رمز طولانی و قوی انتخاب کن.

## اجرای لوکال با docker (تست)

```bash
docker build -t opencode-dash .
docker run -d --name opencode-dash -p 4096:4096 \
  -e PORT=4096 -e OPENCODE_PASSWORD="a-long-secret" \
  opencode-dash
# http://localhost:4096  →  username: opencode
```

# HealthMate AI — Team Testing Guide / دليل اختبار الفريق

---

## English

### 1. Install the APK
1. Download **`HealthMate-AI-vX.Y.Z-universal.apk`** (or `arm64` for modern Android phones) from the GitHub Releases link.
2. Open the downloaded `.apk` file on your Android phone.
3. If prompted, tap **Settings → Allow from this source** (*Install unknown apps*), then tap **Install**.

### 2. First Launch & Cold Start Note
- The cloud API is hosted on Render's **free tier**, which sleeps after 15 minutes of inactivity.
- Your **first request** after sleep may take **up to 60 seconds**. The app will show **"Waking up the server, this can take up to a minute..."** and retry automatically.

### 3. Privacy Notice
- **Use demo values only.** Do **not** enter real personal or patient medical records — the demo server is public.
- Educational estimates only; **not a medical diagnosis**.

### 4. What to Test (Checklist)
- [ ] **Home**: Connection pill (`Connected` / `Waking` / `Offline`), `Last check` card, 3 model cards.
- [ ] **Forms**: Diabetes (3 steps), Heart (3 steps), Sleep (2 steps) — sliders, `-/+` steppers, tap-to-type, `Use demo value`, `Reset to demo values`.
- [ ] **Results**: 270° gauge, Top factors, Sleep reliability card (`Experimental`), Disclaimer.
- [ ] **Models (Report)**: `10×10` waffle grid, 3 KPI tiles, `Technical details` accordion.
- [ ] **History**: Filter chips, swipe-to-delete + `Undo`.
- [ ] **Settings**: Dark / Light mode, **English / العربية (RTL)**, Test Connection.

---

## العربية

### ١. تثبيت التطبيق (APK)
1. حمّل ملف **`HealthMate-AI-vX.Y.Z-universal.apk`** من صفحة الإصدارات على GitHub.
2. افتح الملف على هاتفك الأندرويد.
3. عند الطلب، فعّل **السماح بتثبيت التطبيقات من هذا المصدر** (*Unknown apps*) ثم اضغط **تثبيت**.

### ٢. ملاحظة التشغيل الأول (استيقاظ الخادم)
- الخادم السحابي مستضاف على الخطة المجانية في Render، ويتوقف مؤقتاً بعد ١٥ دقيقة من عدم الاستخدام.
- قد يستغرق **أول طلب** بعد التوقف حتى **٦٠ ثانية**. سيعرض التطبيق رسالة **"جاري تشغيل الخادم، قد يستغرق ذلك حتى دقيقة واحدة..."** وسيحاول تلقائياً.

### ٣. تنبيه الخصوصية
- **استخدم القيم التجريبية فقط.** لا تُدخل بيانات طبية حقيقية أو شخصية لأن الخادم التجريبي عام.
- التطبيق للتقديرات التعليمية فقط وليس تشخيصاً طبياً.

### ٤. قائمة الاختبار السريعة
- [ ] **الرئيسية**: حالة الاتصال (`متصل` / `جاري التشغيل` / `غير متصل`) وبطاقات النماذج الثلاثة.
- [ ] **النماذج**: السكري (٣ خطوات)، القلب (٣ خطوات)، النوم (خطوتان) — المنزلق، أزرار `+/-`، والكتابة المباشرة.
- [ ] **النتائج**: مقياس الخطورة، أهم العوامل، وموثوقية نموذج النوم التجريبي.
- [ ] **التقرير**: شبكة ١٠٠ نقطة، مؤشرات الأداء، والتفاصيل التقنية.
- [ ] **السجل**: التصفية، السحب للحذف مع التراجع (`Undo`).
- [ ] **الإعدادات**: الوضع الداكن/الفاتح، واللغة **العربية (RTL) / English**.

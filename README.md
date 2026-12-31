# HDMI Switch Controller (PC ↔ PlayStation)

نظام بسيط لإدارة التبديل بين **الكمبيوتر** و**البلايستيشن** عبر محول **USB-SERIAL CH340** مع التكيف التلقائي مع تغيّر رقم منفذ `COM` (مثل `COM3` أو `COM4` أو `COM5`).

## ⚠️ أهم ملاحظة قبل البدء
- **قبل كل شيء:** يجب تشغيل ملف **`Run.bat`** أولًا؛ فهو الذي يتحقق من اسم/رقم منفذ القطعة (`COM`) ويسجّله تلقائيًا داخل الملفات المستخرجة (`com_port.txt` و`PC2PS.bat` و`PS2PC.bat`).

---

## كيف تعمل الدورة الكاملة؟

1. **التحقق من المنفذ وتوليد الملفات (`Run.bat`):**
   - تشغيل **`Run.bat`** الذي يستدعي **`make_ports.ps1`**.
   - يبحث السكربت عن قطعة **`CH340`** في إدارة الأجهزة.
   - إذا لم تكن متصلة، يظهر تنبيه إنجليزي (**Please connect the switch device.**) مع خيار **Retry** لإعادة الفحص.
   - عند العثور على المنفذ، يحدّث **`com_port.txt`** ويولّد ملفَي **`PC2PS.bat`** و**`PS2PC.bat`** في نفس المجلد.

2. **بدء الجلسة (كمبيوتر ← بلايستيشن) عبر `pc2ps.exe`:**
   - يشغّل **`pc2ps.exe`** ملف **`PC2PS.bat`** لنقل الشاشة من الكمبيوتر إلى البلايستيشن.
   - يبقى السكربت شغّالًا في انتظار أي ضغطة زر من الكيبورد.
   - بمجرد ضغط المستخدم على أي زر، ينفّذ باقي الكود الذي يشغّل **`PS2PC.bat`** لإرجاع الشاشة من البلايستيشن إلى الكمبيوتر ثم يغلق.

3. **إنهاء الجلسة من برنامج إدارة المقهى عبر `Ps2PcExit.exe`:**
   - يستدعي برنامج إدارة المقهى ملف **`Ps2PcExit.exe`** عند انتهاء وقت الزبون وإغلاق الحساب.
   - يشغّل **`PS2PC.bat`** مباشرة لإرجاع العرض إلى الكمبيوتر ثم يغلق فورًا.

---

## هيكل المجلد

```text
SwitchTool/
├── Run.bat
├── make_ports.ps1
├── com_port.txt          # يُنشأ تلقائيًا
├── PC2PS.bat             # يُنشأ تلقائيًا
├── PS2PC.bat             # يُنشأ تلقائيًا
├── pc2ps.ahk
├── Ps2PcExit.ahk
├── pc2ps.exe             # ناتج التحويل من AHK
├── Ps2PcExit.exe         # ناتج التحويل من AHK
└── README.md
```

---

## كود `pc2ps.ahk` (AutoHotkey v2)

```autohotkey
#Requires AutoHotkey v2.0

dir := A_ScriptDir
firstBat := dir "\PC2PS.bat"
secondBat := dir "\PS2PC.bat"

if !FileExist(firstBat) {
    MsgBox("لم يتم العثور على الملف: " firstBat, "خطأ", 16)
    ExitApp
}

if !FileExist(secondBat) {
    MsgBox("لم يتم العثور على الملف: " secondBat, "خطأ", 16)
    ExitApp
}

; 1. تشغيل PC2PS.bat لنقل العرض من الكمبيوتر إلى البلايستيشن
RunWait(A_ComSpec ' /c "' firstBat '"', dir, "Hide")

; 2. الانتظار حتى يضغط المستخدم أي زر في الكيبورد
ih := InputHook("L1 T0")
ih.KeyOpt("{All}", "E")
ih.Start()
ih.Wait()

; 3. تشغيل PS2PC.bat لإرجاع العرض من البلايستيشن إلى الكمبيوتر
RunWait(A_ComSpec ' /c "' secondBat '"', dir, "Hide")

; 4. إغلاق البرنامج بالكامل
ExitApp
```

---

## كود `Ps2PcExit.ahk` (AutoHotkey v2)

```autohotkey
#Requires AutoHotkey v2.0

dir := A_ScriptDir
batPath := dir "\PS2PC.bat"

if !FileExist(batPath) {
    MsgBox("لم يتم العثور على الملف: " batPath, "خطأ", 16)
    ExitApp
}

RunWait(A_ComSpec ' /c "' batPath '"', dir, "Hide")
ExitApp
```

---

## التعديل وإعادة البناء (Build)
- عدّل **`pc2ps.ahk`** أو **`Ps2PcExit.ahk`** عند الحاجة.
- حوّلهما إلى `.exe` عبر **AutoHotkey v2** (أداة `Ahk2Exe` أو القائمة اليمنى ← Compile Script).
- تأكد من وضع جميع ملفات `.exe` في **نفس المجلد** مع **`PC2PS.bat`** و**`PS2PC.bat`**.

## نقاط تحقق سريعة
- **تغيّر منفذ USB:** أعد تشغيل **`Run.bat`** أولًا لتحديث **`com_port.txt`** و**`PC2PS.bat`** و**`PS2PC.bat`**.
- **تعليق المنفذ بعد تجربة AHK:** أغلق أي عملية عالقة من **Task Manager** وأعد توصيل كابل **`CH340`**.
- **تنبيه مهم حول `>`:** إذا لم يستجب جهاز السويتش لصيغة `@echo sw i03 > com3` في بيئتك، راجع طريقة الإرسال التسلسلي المعتمدة في أداتك.

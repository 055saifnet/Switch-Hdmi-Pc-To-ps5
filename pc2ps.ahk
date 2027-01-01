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

; 1. تشغيل PC2PS.bat
RunWait(A_ComSpec ' /c "' firstBat '"', dir, "Hide")

; 2. انتظار أي كبسة زر من الكيبورد
ih := InputHook("L1 T0")
ih.KeyOpt("{All}", "E")
ih.Start()
ih.Wait()

; 3. تشغيل PS2PC.bat
RunWait(A_ComSpec ' /c "' secondBat '"', dir, "Hide")

; 4. إغلاق البرنامج
ExitApp
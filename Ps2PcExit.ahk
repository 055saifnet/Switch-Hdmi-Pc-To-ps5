#Requires AutoHotkey v2.0

batPath := A_ScriptDir "\PS2PC.bat"

if !FileExist(batPath) {
    MsgBox("لم يتم العثور على الملف: " batPath, "خطأ", 16)
    ExitApp
}

Run('"' batPath '"', A_ScriptDir, "Hide")
ExitApp
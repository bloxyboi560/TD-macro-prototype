#Requires AutoHotkey v2.0
#SingleInstance Force
SendMode "Event"
CoordMode "Mouse", "Client"
CoordMode "Pixel", "Client"
global R := "ahk_exe RobloxPlayerBeta.exe", rec := false, on := false, steps := [], t0 := 0, held := Map()
global file := A_ScriptDir "\macro.txt", cfg := A_ScriptDir "\settings.ini"
ih := InputHook("V")
ih.KeyOpt("{All}", "N")
ih.KeyOpt("{F1}{F2}{F3}{F4}{F5}", "-N")
ih.OnKeyDown := (h, vk, sc) => Key(vk, sc, "down")
ih.OnKeyUp := (h, vk, sc) => Key(vk, sc, "up")
Tutorial()

Size(&w, &h) => WinGetClientPos(,, &w, &h, R)
Add(type, a, b) {
    if rec
        steps.Push([A_TickCount - t0, type, a, b])
}
Key(vk, sc, dir) {
    name := GetKeyName(Format("vk{:x}sc{:x}", vk, sc))
    if (dir = "down" && held.Has(name))
        return
    if (dir = "down")
        held[name] := 1
    else if held.Has(name)
        held.Delete(name)
    if WinActive(R)
        Add("K", name, dir)
}
Btn(button, dir) {
    MouseGetPos &x, &y
    Size(&w, &h)
    Add(button " " dir, x / w, y / h)
}

F1:: {
    global rec, steps, t0, on
    if !WinExist(R)
        return MsgBox("Open Roblox first.")
    on := false, rec := true, steps := [], t0 := A_TickCount
    held.Clear()
    ih.Start()
    ToolTip "Recording. F2 stops.", 10, 10
}
F2:: {
    global rec, on
    on := false
    ToolTip
    if !rec
        return
    rec := false
    ih.Stop()
    Size(&w, &h)
    out := w / h "`n"
    for s in steps
        out .= s[1] "|" s[2] "|" s[3] "|" s[4] "`n"
    if FileExist(file)
        FileDelete file
    FileAppend out, file
}
F3:: {
    global on
    if (on || rec || !FileExist(file) || !WinExist(R))
        return
    on := true
    while on {
        Play()
        Wait(5000)
    }
}
F4:: {
    MouseGetPos &x, &y
    Size(&w, &h)
    IniWrite x / w "|" y / h "|" PixelGetColor(x, y), cfg, "rc", "point"
    MsgBox "Reconnect button saved."
}
F5:: Tutorial()

#HotIf WinActive(R)
~*LButton:: Btn("Left", "D")
~*LButton up:: Btn("Left", "U")
~*RButton:: Btn("Right", "D")
~*RButton up:: Btn("Right", "U")
#HotIf

Play() {
    lines := StrSplit(Trim(FileRead(file), "`r`n"), "`n", "`r")
    from := Number(lines.RemoveAt(1)), start := A_TickCount
    for line in lines {
        s := StrSplit(line, "|")
        if !Wait(Number(s[1]) - (A_TickCount - start)) || !WinExist(R)
            return
        WinActivate R
        if (s[2] = "K") {
            Send "{" s[3] " " s[4] "}"
            continue
        }
        Size(&w, &h)
        k := from / (w / h), x := Number(s[3])
        x := x < 0.15 ? x * k : x > 0.85 ? 1 - (1 - x) * k : 0.5 + (x - 0.5) * k
        MouseMove x * w, Number(s[4]) * h, 3
        MouseMove 1, 0, 0, "R"
        b := StrSplit(s[2], " ")
        Click b[1], b[2]
    }
}

Wait(ms) {
    global on
    end := A_TickCount + ms, check := A_TickCount
    while (on && A_TickCount < end) {
        if (A_TickCount >= check) {
            check := A_TickCount + 10000
            if Reconnect()
                return false
        }
        Sleep 20
    }
    return on
}

Reconnect() {
    p := IniRead(cfg, "rc", "point", "")
    if (p = "" || !WinExist(R))
        return false
    p := StrSplit(p, "|")
    WinActivate R
    Size(&w, &h)
    x := p[1] * w, y := p[2] * h
    if !PixelSearch(&fx, &fy, x - 2, y - 2, x + 2, y + 2, Integer(p[3]), 10)
        return false
    MouseMove x, y
    MouseMove 1, 0, 0, "R"
    Click
    Sleep 45000
    return true
}

Tutorial() {
    MsgBox "F1 record (in Roblox)`nF2 stop`nF3 play on repeat`nF5 this help`n`nReconnect: turn internet off until Roblox shows Reconnect, point the mouse at an empty part of that button, press F4, turn internet on.`n`nRecordings are saved in macro.txt. Share that file with others.", "MacroTD tutorial"
}

#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ============================================================
; AUTO REFINE / MARKET BOT
; ============================================================
;
; SETUP:
;   Right Click = Save coordinates
;
;   1 = Start / Resume
;   2 = Stop script
;   9 = Reset setup
;   0 = Close script
;
;   4 = Change chest location to current mouse position
;
; ============================================================

; ============================================================
; COORDINATE MODE
; ============================================================

CoordMode "Mouse", "Screen"

; ============================================================
; SETTINGS
; ============================================================

configFile := A_ScriptDir "\auto_refine_config.json"

; Hold time of right click on chests
chestHoldTime := 4500

; UI delays
workshopDelay := 1000
refineTabDelay := 300
refineClickDelay := 70
inventoryDelay := 100
marketDelay := 1000
marketButtonDelay := 100

; Refine double click interval
doubleClickDelay := 70


; ============================================================
; GLOBAL STATE
; ============================================================

state := "SETUP"
setupStep := 1
inventoryIndex := 0

running := false
stopRequested := false

config := {
    chest: "",
    inventory: [],
    workshop: "",
    refineTab: "",
    refineButton: "",
    workshopClose: "",
    market: "",
    putIn: "",
    sell: ""
}

; Highlight overlay
highlightGuis := []
highlightsVisible := true

; ============================================================
; GUI
; ============================================================

instructionGui := Gui(
    "+AlwaysOnTop -Caption +ToolWindow",
    "Auto Refine"
)

instructionGui.BackColor := "202020"

instructionGui.SetFont("s10", "Segoe UI")

instructionText := instructionGui.Add(
    "Text",
    "x15 y15 w390 h270 cFFFFFF",
    ""
)

instructionGui.Show(
    "x" . (A_ScreenWidth - 430)
    . " y30 w420 h300"
)


; ============================================================
; LOAD CONFIG
; ============================================================

if FileExist(configFile)
{
    try
    {
        LoadConfig()

        if ConfigIsComplete()
        {
            state := "READY"

            ; Show all saved points
            RefreshHighlights()

            ShowReady()
        }
        else
        {
            StartSetup()
        }
    }
    catch
    {
        StartSetup()
    }
}
else
{
    StartSetup()
}


; ============================================================
; START SETUP
; ============================================================

StartSetup()
{
    global state, setupStep, inventoryIndex, config

    state := "SETUP"
    setupStep := 1
    inventoryIndex := 0

    config := {
        chest: "",
        inventory: [],
        workshop: "",
        refineTab: "",
        refineButton: "",
        workshopClose: "",
        market: "",
        putIn: "",
        sell: ""
    }

    ; Remove old highlights
    ClearHighlights()

    ShowSetupInstruction()
}


; ============================================================
; SETUP GUI
; ============================================================

ShowSetupInstruction()
{
    global setupStep, inventoryIndex

    if setupStep = 1
    {
        ShowInstruction(
            "SETUP — 1 / 9`n`n"
            . "RIGHT CLICK on the chests you want to open.`n`n"
            . "This point will be saved as the chest location."
        )
    }
    else if setupStep = 2
    {
        ShowInstruction(
            "SETUP — INVENTORY`n`n"
            . "RIGHT CLICK each inventory slot in order.`n`n"
            . "Slot " . inventoryIndex . " / 35"
        )
    }
    else if setupStep = 3
    {
        ShowInstruction(
            "SETUP — 3 / 9`n`n"
            . "RIGHT CLICK on the workshop."
        )
    }
    else if setupStep = 4
    {
        ShowInstruction(
            "SETUP — 4 / 9`n`n"
            . "RIGHT CLICK on the Refining menu tab. (Bottom side of the workshop)"
        )
    }
    else if setupStep = 5
    {
        ShowInstruction(
            "SETUP — 5 / 9`n`n"
            . "RIGHT CLICK on the Refining button. (Button that refines the items, not the tab menu)"
        )
    }
    else if setupStep = 6
    {
        ShowInstruction(
            "SETUP — 6 / 9`n`n"
            . "RIGHT CLICK on the workshop close button."
        )
    }
    else if setupStep = 7
    {
        ShowInstruction(
            "SETUP — 7 / 9`n`n"
            . "RIGHT CLICK on the Market."
        )
    }
    else if setupStep = 8
    {
        ShowInstruction(
            "SETUP — 8 / 9`n`n"
            . "RIGHT CLICK on the Put in button. (Shows up below the inventory when market is open)"
        )
    }
    else if setupStep = 9
    {
        ShowInstruction(
            "SETUP — 9 / 9`n`n"
            . "RIGHT CLICK on the Sell button."
        )
    }
}


; ============================================================
; SETUP RIGHT CLICK
; ============================================================

~RButton Up::
{
    global state, setupStep, inventoryIndex, config

    if state != "SETUP"
        return

    MouseGetPos &x, &y

    point := {
        x: x,
        y: y
    }

    if setupStep = 1
    {
        config.chest := point

        ; Update highlights
        RefreshHighlights()

        setupStep := 2
        inventoryIndex := 1

        ShowSetupInstruction()
        return
    }

    if setupStep = 2
    {
        config.inventory.Push(point)

        ; Update highlights
        RefreshHighlights()

        if inventoryIndex >= 35
        {
            setupStep := 3
            ShowSetupInstruction()
        }
        else
        {
            inventoryIndex++
            ShowSetupInstruction()
        }

        return
    }

    if setupStep = 3
    {
        config.workshop := point

        RefreshHighlights()

        setupStep := 4
        ShowSetupInstruction()
        return
    }

    if setupStep = 4
    {
        config.refineTab := point

        RefreshHighlights()

        setupStep := 5
        ShowSetupInstruction()
        return
    }

    if setupStep = 5
    {
        config.refineButton := point

        RefreshHighlights()

        setupStep := 6
        ShowSetupInstruction()
        return
    }

    if setupStep = 6
    {
        config.workshopClose := point

        RefreshHighlights()

        setupStep := 7
        ShowSetupInstruction()
        return
    }

    if setupStep = 7
    {
        config.market := point

        RefreshHighlights()

        setupStep := 8
        ShowSetupInstruction()
        return
    }

    if setupStep = 8
    {
        config.putIn := point

        RefreshHighlights()

        setupStep := 9
        ShowSetupInstruction()
        return
    }

    if setupStep = 9
    {
        config.sell := point

        SaveConfig()

        state := "READY"

        ; Final highlight refresh
        RefreshHighlights()

        ShowReady()
        return
    }
}


; ============================================================
; READY
; ============================================================

ShowReady()
{
    ShowInstruction(
        "AUTO REFINE — READY`n`n"
        . "Make sure the inventory is open and empty before starting.`n`n"
        . "1  →  Start / resume script`n"
        . "2  →  Stop script completely`n"
        . "3  →  Change chest location to current mouse position`n"
        . "5  →  Toggle highlights`n`n"
        . "9  →  Reset setup`n`n"
        . "0  →  Close script`n`n"
        . "Setup saved as JSON."
    )
}


; ============================================================
; 1 = START / RESUME
; ============================================================

1::
{
    global state, running, stopRequested

    if state = "SETUP"
        return

    if running
        return

    running := true
    stopRequested := false
    state := "RUNNING"

    ; Keep highlights visible while running
    RefreshHighlights()

    RunAutomation()
}


; ============================================================
; 2 = STOP COMPLETELY
; ============================================================

2::
{
    global running, stopRequested, state

    stopRequested := true
    running := false
    state := "STOPPED"

    ; Release any held right click
    Click "Right Up"

    ; Highlights remain visible

    ShowInstruction(
        "STOPPED`n`n"
        . "The script has been completely stopped.`n`n"
        . "Make sure the inventory is open and empty before starting.`n`n"
        . "1  →  Start / resume script`n"
        . "2  →  Stop script completely`n"
        . "3  →  Change chest location to current mouse position`n"
        . "5  →  Toggle highlights`n`n"
        . "9  →  Reset setup`n`n"
        . "0  →  Close script`n`n"
        . "Setup saved as JSON."
    )
}


; ============================================================
; 9 = RESET SETUP
; ============================================================

9::
{
    global running, stopRequested

    stopRequested := true
    running := false

    Click "Right Up"

    StartSetup()
}


; ============================================================
; 3 = CHEST SWAP
; ============================================================

3::
{
    global state, config

    if state = "SETUP"
        return

    MouseGetPos &x, &y

    config.chest := {
        x: x,
        y: y
    }

    SaveConfig()

    ; Replace old chest highlight with new one
    RefreshHighlights()

    ShowInstruction(
        "CHEST LOCATION UPDATED`n`n"
        . "New chest:`n"
        . "X: " . x . "  Y: " . y . "`n`n"
        . "Make sure the inventory is open and empty before starting.`n`n"
        . "1  →  Start / resume script`n"
        . "2  →  Stop script completely`n"
        . "3  →  Change chest location to current mouse position`n"
        . "5  →  Toggle highlights`n`n"
        . "9  →  Reset setup`n`n"
        . "0  →  Close script`n`n"
        . "Setup saved as JSON."
    )
}

; ============================================================
; 5 = TOGGLE HIGHLIGHTS
; ============================================================

5::
{
    global highlightsVisible

    highlightsVisible := !highlightsVisible

    if highlightsVisible
    {
        RefreshHighlights()
    }
    else
    {
        ClearHighlights()
    }
}

; ============================================================
; MAIN AUTOMATION
; ============================================================

RunAutomation()
{
    global running, stopRequested, config
    global inventoryIndex, chestHoldTime
    global workshopDelay, refineTabDelay
    global refineClickDelay, inventoryDelay
    global marketDelay, marketButtonDelay
    global doubleClickDelay

    while running
    {
        ; ----------------------------------------------------
        ; 1. CHEST
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "CHEST`n"
            . "Opening chest..."
        )

        MoveTo(config.chest)

        Click "Right Down"

        if !WaitWithStop(chestHoldTime)
        {
            Click "Right Up"
            return
        }

        Click "Right Up"


        ; ----------------------------------------------------
        ; 2. WORKSHOP
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "WORKSHOP`n"
            . "Opening workshop..."
        )

        MoveTo(config.workshop)
        Click

        if !WaitWithStop(workshopDelay)
            return


        ; ----------------------------------------------------
        ; 3. REFINE TAB
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "REFINE`n"
            . "Opening Refine menu..."
        )

        MoveTo(config.refineTab)
        Click

        if !WaitWithStop(refineTabDelay)
            return


        ; ----------------------------------------------------
        ; 4. 35 INVENTORY ITEMS
        ; ----------------------------------------------------

        Loop 35
        {
            if !CheckStop()
                return

            inventoryIndex := A_Index

            ShowRunning(
                "REFINING`n"
                . "Item: " . inventoryIndex . " / 35"
            )

            point := config.inventory[A_Index]

            ; Right click item
            MoveTo(point)
            Click "Right"

            if !WaitWithStop(inventoryDelay)
                return

            ; Refining double click
            MoveTo(config.refineButton)

            Click

            if !WaitWithStop(doubleClickDelay)
                return

            Click

            if !WaitWithStop(refineClickDelay)
                return
        }


        ; ----------------------------------------------------
        ; 5. CLOSE WORKSHOP
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "WORKSHOP`n"
            . "Closing workshop..."
        )

        MoveTo(config.workshopClose)
        Click

        if !WaitWithStop(workshopDelay)
            return


        ; ----------------------------------------------------
        ; 6. MARKET
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "MARKET`n"
            . "Going to market..."
        )

        MoveTo(config.market)
        Click

        if !WaitWithStop(marketDelay)
            return


        ; ----------------------------------------------------
        ; 7. PUT IN / SELL × 3
        ; ----------------------------------------------------

        Loop 3
        {
            if !CheckStop()
                return

            ShowRunning(
                "MARKET`n"
                . "Selling: " . A_Index . " / 3"
            )

            ; Put in
            MoveTo(config.putIn)
            Click

            if !WaitWithStop(marketButtonDelay)
                return

            ; Sell
            MoveTo(config.sell)
            Click

            if !WaitWithStop(marketButtonDelay)
                return
        }


        ; ----------------------------------------------------
        ; 8. CLOSE MARKET
        ; ----------------------------------------------------

        if !CheckStop()
            return

        ShowRunning(
            "MARKET`n"
            . "Closing market..."
        )

        MoveTo(config.workshopClose)
        Click

        if !WaitWithStop(marketDelay)
            return


        ; ----------------------------------------------------
        ; CYCLE COMPLETE
        ; ----------------------------------------------------

        ShowRunning(
            "CYCLE COMPLETE`n"
            . "Starting new cycle..."
        )

        if !WaitWithStop(300)
            return
    }
}


; ============================================================
; STOP CHECK
; ============================================================

CheckStop()
{
    global running, stopRequested

    if stopRequested || !running
    {
        running := false
        Click "Right Up"
        return false
    }

    return true
}


; ============================================================
; STOP-AWARE SLEEP
; ============================================================

WaitWithStop(ms)
{
    global running, stopRequested

    elapsed := 0
    interval := 20

    while elapsed < ms
    {
        if stopRequested || !running
        {
            Click "Right Up"
            return false
        }

        Sleep interval
        elapsed += interval
    }

    return true
}


; ============================================================
; MOUSE MOVEMENT
; ============================================================

MoveTo(point)
{
    MouseMove point.x, point.y, 0
}


; ============================================================
; HIGHLIGHT SYSTEM
; ============================================================

RefreshHighlights()
{
    global config

    ClearHighlights()

    if !highlightsVisible
        return

    if IsObject(config.chest)
        CreateHighlight(config.chest, "CHEST")

    for index, point in config.inventory
        CreateHighlight(point, index)

    if IsObject(config.workshop)
        CreateHighlight(config.workshop, "WORK")

    if IsObject(config.refineTab)
        CreateHighlight(config.refineTab, "TAB")

    if IsObject(config.refineButton)
        CreateHighlight(config.refineButton, "REF")

    if IsObject(config.workshopClose)
        CreateHighlight(config.workshopClose, "CLOSE")

    if IsObject(config.market)
        CreateHighlight(config.market, "MARKET")

    if IsObject(config.putIn)
        CreateHighlight(config.putIn, "PUT")

    if IsObject(config.sell)
        CreateHighlight(config.sell, "SELL")
}


CreateHighlight(point, label)
{
    global highlightGuis

    ; IMPORTANT:
    ; Do not call the variable "gui".
    ; In AHK v2 Gui() is also a class/function name.

    highlightWindow := Gui(
        "+AlwaysOnTop -Caption +ToolWindow +E0x20"
    )

    highlightWindow.BackColor := "202020"

    highlightWindow.SetFont(
        "s9 Bold",
        "Segoe UI"
    )

    ; Marker
    marker := highlightWindow.Add(
        "Text",
        "x0 y0 w22 h22 Center cFF4040",
        "●"
    )

    marker.SetFont(
        "s14 Bold",
        "Segoe UI"
    )

    ; Label
    labelControl := highlightWindow.Add(
        "Text",
        "x24 y2 w75 h20 cFFFFFF",
        label
    )

    labelControl.SetFont(
        "s9 Bold",
        "Segoe UI"
    )

    ; Show directly at the saved screen coordinates.
    ; This also works on secondary monitors.
    highlightWindow.Show(
        "NA x" . (point.x - 10)
        . " y" . (point.y - 10)
        . " w105 h25"
    )

    ; Make only the background transparent.
    ; Text and marker remain visible.
    WinSetTransColor(
        "202020",
        highlightWindow.Hwnd
    )

    highlightGuis.Push(highlightWindow)
}


ClearHighlights()
{
    global highlightGuis

    for highlightWindow in highlightGuis
    {
        try highlightWindow.Destroy()
    }

    highlightGuis := []
}

; ============================================================
; GUI STATUS
; ============================================================

ShowInstruction(text)
{
    global instructionText, instructionGui

    instructionText.Value := text

    instructionGui.Show(
        "NA x" . (A_ScreenWidth - 430)
        . " y30 w420 h300"
    )
}


ShowRunning(text)
{
    global instructionText, instructionGui

    instructionText.Value := "AUTO REFINE — RUNNING`n`n"
        . text
        . "`n`nDo not move the mouse while script is running."
        . "`n`n2  → STOP"

    instructionGui.Show(
        "NA x" . (A_ScreenWidth - 430)
        . " y30 w420 h300"
    )
}


; ============================================================
; JSON SAVE
; ============================================================

SaveConfig()
{
    global config, configFile

    json := "{`n"

    json .= '  "chest": ' . PointToJson(config.chest) . ",`n"

    json .= '  "inventory": [`n'

    for index, point in config.inventory
    {
        json .= "    " . PointToJson(point)

        if index < config.inventory.Length
            json .= ","

        json .= "`n"
    }

    json .= "  ],`n"

    json .= '  "workshop": ' . PointToJson(config.workshop) . ",`n"
    json .= '  "refineTab": ' . PointToJson(config.refineTab) . ",`n"
    json .= '  "refineButton": ' . PointToJson(config.refineButton) . ",`n"
    json .= '  "workshopClose": ' . PointToJson(config.workshopClose) . ",`n"
    json .= '  "market": ' . PointToJson(config.market) . ",`n"
    json .= '  "putIn": ' . PointToJson(config.putIn) . ",`n"
    json .= '  "sell": ' . PointToJson(config.sell) . "`n"

    json .= "}"

    try FileDelete configFile

    FileAppend json, configFile, "UTF-8"
}


PointToJson(point)
{
    return '{"x":' . point.x . ',"y":' . point.y . '}'
}


; ============================================================
; JSON LOAD
; ============================================================

LoadConfig()
{
    global config, configFile

    json := FileRead(configFile, "UTF-8")

    config.chest := ParsePoint(json, "chest")

    config.inventory := []

    inventoryStart := InStr(json, '"inventory"')
    inventoryStart := InStr(json, "[", false, inventoryStart)

    inventoryEnd := InStr(json, "]", false, inventoryStart)

    inventoryText :=
        SubStr(
            json,
            inventoryStart,
            inventoryEnd - inventoryStart + 1
        )

    pos := 1

    while RegExMatch(
        inventoryText,
        '\{"x":(-?\d+),"y":(-?\d+)\}',
        &match,
        pos
    )
    {
        config.inventory.Push({
            x: Integer(match[1]),
            y: Integer(match[2])
        })

        pos := match.Pos + match.Len
    }

    config.workshop := ParsePoint(json, "workshop")
    config.refineTab := ParsePoint(json, "refineTab")
    config.refineButton := ParsePoint(json, "refineButton")
    config.workshopClose := ParsePoint(json, "workshopClose")
    config.market := ParsePoint(json, "market")
    config.putIn := ParsePoint(json, "putIn")
    config.sell := ParsePoint(json, "sell")
}


ParsePoint(json, key)
{
    pattern :=
        '"' . key . '"\s*:\s*\{"x":(-?\d+),"y":(-?\d+)\}'

    if !RegExMatch(json, pattern, &match)
        throw Error("Missing configuration: " . key)

    return {
        x: Integer(match[1]),
        y: Integer(match[2])
    }
}


; ============================================================
; CONFIG CHECK
; ============================================================

ConfigIsComplete()
{
    global config

    if !IsObject(config.chest)
        return false

    if config.inventory.Length != 35
        return false

    if !IsObject(config.workshop)
        return false

    if !IsObject(config.refineTab)
        return false

    if !IsObject(config.refineButton)
        return false

    if !IsObject(config.workshopClose)
        return false

    if !IsObject(config.market)
        return false

    if !IsObject(config.putIn)
        return false

    if !IsObject(config.sell)
        return false

    return true
}


; ============================================================
; CLOSE SCRIPT
; ============================================================

0::
{
    Click "Right Up"

    ClearHighlights()

    ExitApp
}

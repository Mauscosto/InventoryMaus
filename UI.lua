local _, ns = ...

local frame = CreateFrame("Frame", "InventoryMausFrame", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(640, 460)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetFrameStrata("DIALOG")
frame:Hide()

frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
frame.title:SetPoint("LEFT", frame.TitleBg, "LEFT", 8, 0)
frame.title:SetText("InventoryMaus Exporter")

-- State tracking for UI controls
local filterCheckboxes = {}
local csvCheckbox
local editBox

-- Helper: returns sorted filter names from ns.FILTERS
local function getSortedFilterKeys()
    local keys = {}
    for k in pairs(ns.FILTERS or {}) do
        table.insert(keys, k)
    end
    table.sort(keys)
    return keys
end

-- Helper: reads checked filter boxes and runs export
function ns.RunUIExport()
    local activeFilters = {}
    local activeFilterNames = {}

    for name, cb in pairs(filterCheckboxes) do
        if cb:GetChecked() and ns.FILTERS[name] then
            table.insert(activeFilters, ns.FILTERS[name])
            table.insert(activeFilterNames, name)
        end
    end
    table.sort(activeFilterNames)

    local useCSV = csvCheckbox and csvCheckbox:GetChecked()
    local label = #activeFilterNames > 0 and table.concat(activeFilterNames, ", ") or "all"

    if useCSV then
        local csvOutput = ns.GenerateCSV(activeFilters)
        ns.ShowPopup(string.format("InventoryMaus — CSV [%s]", label), csvOutput)
    else
        local jsonOutput = ns.GenerateJSON(activeFilters, activeFilterNames)
        ns.ShowPopup(string.format("InventoryMaus — JSON [%s]", label), jsonOutput)
    end
end

-- Top Control Panel Container
local controlsPanel = CreateFrame("Frame", nil, frame)
controlsPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -30)
controlsPanel:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -30)
controlsPanel:SetHeight(86)

local filterHeader = controlsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
filterHeader:SetPoint("TOPLEFT", controlsPanel, "TOPLEFT", 0, 0)
filterHeader:SetText("Filters (leave all unchecked to export everything):")

-- Dynamically create filter checkboxes in a 4-column grid
local filterKeys = getSortedFilterKeys()
local cols = 4
local colWidth = 148
local rowHeight = 22

for idx, key in ipairs(filterKeys) do
    local row = math.floor((idx - 1) / cols)
    local col = (idx - 1) % cols

    local cb = CreateFrame("CheckButton", "InventoryMausFilterCB_" .. key, controlsPanel, "UICheckButtonTemplate")
    cb:SetSize(22, 22)
    cb:SetPoint("TOPLEFT", filterHeader, "BOTTOMLEFT", col * colWidth, -4 - (row * rowHeight))

    cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cb.text:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    cb.text:SetText(key)

    cb:SetScript("OnClick", function()
        ns.RunUIExport()
    end)

    filterCheckboxes[key] = cb
end

-- Adjust control panel height based on number of filter rows
local totalRows = math.max(1, math.ceil(#filterKeys / cols))
local gridBottomOffset = 18 + (totalRows * rowHeight)

-- Format Toggle & Action Bar
local actionBar = CreateFrame("Frame", nil, controlsPanel)
actionBar:SetPoint("TOPLEFT", controlsPanel, "TOPLEFT", 0, -gridBottomOffset)
actionBar:SetPoint("TOPRIGHT", controlsPanel, "TOPRIGHT", 0, -gridBottomOffset)
actionBar:SetHeight(28)

csvCheckbox = CreateFrame("CheckButton", "InventoryMausCSVCheck", actionBar, "UICheckButtonTemplate")
csvCheckbox:SetSize(24, 24)
csvCheckbox:SetPoint("LEFT", actionBar, "LEFT", 0, 0)
csvCheckbox.text = csvCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
csvCheckbox.text:SetPoint("LEFT", csvCheckbox, "RIGHT", 2, 0)
csvCheckbox.text:SetText("CSV Format (unchecked = JSON)")
csvCheckbox:SetScript("OnClick", function()
    ns.RunUIExport()
end)

local clearBtn = CreateFrame("Button", nil, actionBar, "UIPanelButtonTemplate")
clearBtn:SetSize(85, 22)
clearBtn:SetPoint("RIGHT", actionBar, "RIGHT", 0, 0)
clearBtn:SetText("Clear Filters")
clearBtn:SetScript("OnClick", function()
    for _, cb in pairs(filterCheckboxes) do
        cb:SetChecked(false)
    end
    ns.RunUIExport()
end)

local exportBtn = CreateFrame("Button", nil, actionBar, "UIPanelButtonTemplate")
exportBtn:SetSize(80, 22)
exportBtn:SetPoint("RIGHT", clearBtn, "LEFT", -6, 0)
exportBtn:SetText("Refresh")
exportBtn:SetScript("OnClick", function()
    ns.RunUIExport()
end)

local debugBtn = CreateFrame("Button", nil, actionBar, "UIPanelButtonTemplate")
debugBtn:SetSize(85, 22)
debugBtn:SetPoint("RIGHT", exportBtn, "LEFT", -6, 0)
debugBtn:SetText("Debug IDs")
debugBtn:SetScript("OnClick", function()
    ns.ShowPopup("InventoryMaus — Debug Item IDs", ns.GenerateDebugText())
end)

controlsPanel:SetHeight(gridBottomOffset + 32)

-- Scrollable Output EditBox
local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", controlsPanel, "BOTTOMLEFT", 0, -6)
scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 40)

editBox = CreateFrame("EditBox", nil, scrollFrame)
editBox:SetMultiLine(true)
editBox:SetFontObject(ChatFontNormal)
editBox:SetWidth(580)
editBox:SetAutoFocus(true)
editBox:SetScript("OnEscapePressed", function()
    frame:Hide()
end)
scrollFrame:SetScrollChild(editBox)

-- Bottom Bar: Hint, Select All, and Close
local hintText = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
hintText:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 15)
hintText:SetText("Ctrl+C to copy • Esc or Close to dismiss")

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
closeBtn:SetSize(85, 24)
closeBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 10)
closeBtn:SetText("Close")
closeBtn:SetScript("OnClick", function()
    frame:Hide()
end)

local selectAllBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
selectAllBtn:SetSize(85, 24)
selectAllBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)
selectAllBtn:SetText("Select All")
selectAllBtn:SetScript("OnClick", function()
    editBox:SetFocus()
    editBox:HighlightText()
end)

-- Syncs UI checkboxes when opened via slash command arguments (e.g., /xport herbs csv)
function ns.SyncUIState(selectedFilterNames, isCSV)
    local lookup = {}
    for _, name in ipairs(selectedFilterNames or {}) do
        lookup[name:lower()] = true
    end
    for name, cb in pairs(filterCheckboxes) do
        cb:SetChecked(lookup[name] == true)
    end
    if csvCheckbox then
        csvCheckbox:SetChecked(isCSV == true)
    end
end

function ns.ShowPopup(titleText, bodyText)
    frame.title:SetText(titleText)
    frame:Show()
    editBox:SetText(bodyText)
    editBox:HighlightText()
    editBox:SetFocus()
end

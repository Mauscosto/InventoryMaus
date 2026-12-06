local _, ns = ...

local frame = CreateFrame("Frame", "InventoryMausFrame", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(520, 390)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()

frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
frame.title:SetPoint("LEFT", frame.TitleBg, "LEFT", 6, 0)
frame.title:SetText("InventoryMaus Export")

-- Bottom Close button
local closeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
closeBtn:SetSize(90, 24)
closeBtn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 10)
closeBtn:SetText("Close")
closeBtn:SetScript("OnClick", function()
    frame:Hide()
end)

-- Helper hint text next to Close button
local hintText = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
hintText:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 16)
hintText:SetText("Press Ctrl+C to copy • Esc or Close to dismiss")

-- Scrollable EditBox
local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 12, -32)
scrollFrame:SetPoint("BOTTOMRIGHT", -30, 40)

local editBox = CreateFrame("EditBox", nil, scrollFrame)
editBox:SetMultiLine(true)
editBox:SetFontObject(ChatFontNormal)
editBox:SetWidth(465)
editBox:SetAutoFocus(true)
editBox:SetScript("OnEscapePressed", function()
    frame:Hide()
end)
scrollFrame:SetScrollChild(editBox)

function ns.ShowPopup(titleText, bodyText)
    frame.title:SetText(titleText)
    frame:Show()
    editBox:SetText(bodyText)
    editBox:HighlightText()
    editBox:SetFocus()
end

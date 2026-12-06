local addonName, ns = ...

local function printHelp()
    print("|cff00ff00InventoryMaus Commands:|r")
    print("  |cffffcc00/xport|r — Export bags and cached/live bank items to JSON.")
    print("  |cffffcc00/xport csv|r — Export bags and cached/live bank items to CSV.")
    print("  |cffffcc00/xport <filters> [csv]|r — Export matching categories (e.g., |cffffffff/xport herbs,asgconsumes csv|r).")
    print("  |cffffcc00/xport debug|r — Open popup with copy-pasteable |cffffffff[itemID]=true|r lines for |cffffffffItemSets.lua|r.")
    print("  |cffffcc00/xport help|r — Show this help message.")
    print("|cff00ff00Available Filters:|r " .. ns.GetAvailableFilterNames())
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("BANKFRAME_CLOSED")
eventFrame:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
eventFrame:RegisterEvent("BAG_UPDATE")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        InventoryMaus_BankCache = InventoryMaus_BankCache or {}
    elseif event == "PLAYER_ENTERING_WORLD" then
        ns.UpdateBagCache()
    elseif event == "BANKFRAME_OPENED" then
        ns.isBankOpen = true
        ns.UpdateBagCache()
        ns.UpdateBankCache()
    elseif event == "BANKFRAME_CLOSED" then
        ns.UpdateBagCache()
        ns.UpdateBankCache()
        ns.isBankOpen = false
    elseif event == "PLAYERBANKSLOTS_CHANGED" then
        if ns.isBankOpen then
            ns.UpdateBankCache()
        end
    elseif event == "BAG_UPDATE" and arg1 then
        if arg1 >= 0 and arg1 <= 4 then
            ns.UpdateBagCache()
        elseif ns.isBankOpen and arg1 >= 5 and arg1 <= 11 then
            ns.UpdateBankCache()
        end
    end
end)

-- Slash command: /xport [filter1,filter2,...] [csv] | debug | help
SLASH_INVENTORYMAUS1 = "/xport"
SlashCmdList["INVENTORYMAUS"] = function(msg)
    local rawInput = strtrim(msg or ""):lower()

    if rawInput == "help" or rawInput == "?" then
        printHelp()
        return
    end

    if rawInput == "debug" then
        ns.ShowPopup("InventoryMaus Debug (Ctrl+C to Copy)", ns.GenerateDebugText())
        return
    end

    local useCSV = false
    local activeFilters = {}
    local activeFilterNames = {}

    if rawInput ~= "" then
        for token in rawInput:gmatch("[^,%s]+") do
            if token == "csv" then
                useCSV = true
            else
                local rule = ns.FILTERS[token]
                if not rule then
                    print("|cffff5555InventoryMaus:|r Unknown filter '" .. token .. "'. Type |cffffcc00/xport help|r to see valid options.")
                    return
                end
                table.insert(activeFilters, rule)
                table.insert(activeFilterNames, token)
            end
        end
    end

    local filterLabel = #activeFilterNames > 0 and table.concat(activeFilterNames, ", ") or "all"

    if useCSV then
        local csvOutput = ns.GenerateCSV(activeFilters)
        ns.ShowPopup(string.format("InventoryMaus CSV [%s]", filterLabel), csvOutput)
    else
        local jsonOutput = ns.GenerateJSON(activeFilters, activeFilterNames)
        ns.ShowPopup(string.format("InventoryMaus JSON [%s]", filterLabel), jsonOutput)
    end
end

local _, ns = ...

local GetItemInfoInstantFunc = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetItemNameByIDFunc = (C_Item and C_Item.GetItemNameByID) or GetItemInfo

ns.isBankOpen = false

-- Build dynamic filter lookup
ns.FILTERS = {
    tradegoods = { classID = 7 },
    consumable = { classID = 0 },
}

for setName, itemTable in pairs(ns.ITEM_SETS or {}) do
    ns.FILTERS[setName:lower()] = { itemSet = itemTable }
end

function ns.GetAvailableFilterNames()
    local names = {}
    for k in pairs(ns.FILTERS) do
        table.insert(names, k)
    end
    table.sort(names)
    return table.concat(names, ", ")
end

local function escapeJSON(str)
    str = tostring(str or "")
    str = str:gsub('\\', '\\\\')
    str = str:gsub('"', '\\"')
    str = str:gsub('\n', '\\n')
    str = str:gsub('\r', '\\r')
    str = str:gsub('\t', '\\t')
    return str
end

local function escapeCSV(val)
    local str = tostring(val or "")
    if str:find('[,"\n\r]') then
        str = '"' .. str:gsub('"', '""') .. '"'
    end
    return str
end

local function matchesAnyFilter(itemID, activeFilters)
    if #activeFilters == 0 then
        return true
    end

    local _, _, _, _, _, classID = GetItemInfoInstantFunc(itemID)

    for _, rule in ipairs(activeFilters) do
        if rule.itemSet and rule.itemSet[itemID] then
            return true
        end
        if rule.classID and classID == rule.classID then
            return true
        end
    end
    return false
end

local function addCount(map, itemID, name, count)
    if not map[itemID] then
        map[itemID] = { itemID = itemID, name = name, count = 0 }
    end
    map[itemID].count = map[itemID].count + count
end

local function scanBagList(bagIDs)
    local rawItems = {}
    for _, bagID in ipairs(bagIDs) do
        local numSlots = C_Container.GetContainerNumSlots(bagID) or 0
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bagID, slot)
            if info and info.itemID then
                local name = GetItemNameByIDFunc(info.itemID) or info.itemName or "Unknown"
                addCount(rawItems, info.itemID, name, info.stackCount or 1)
            end
        end
    end
    return rawItems
end

local function ensureCacheTable()
    if type(InventoryMaus_BankCache) ~= "table" then
        InventoryMaus_BankCache = {}
    end
    if InventoryMaus_BankCache.items and not InventoryMaus_BankCache.bank then
        InventoryMaus_BankCache.bank = InventoryMaus_BankCache.items
        InventoryMaus_BankCache.bankUpdated = InventoryMaus_BankCache.lastUpdated
        InventoryMaus_BankCache.items = nil
    end
end

function ns.UpdateBagCache()
    ensureCacheTable()
    InventoryMaus_BankCache.bagsUpdated = date("%Y-%m-%d %H:%M:%S")
    InventoryMaus_BankCache.bags = scanBagList({ 0, 1, 2, 3, 4 })
end

function ns.UpdateBankCache()
    if not ns.isBankOpen then
        return
    end
    ensureCacheTable()
    local timestamp = date("%Y-%m-%d %H:%M:%S")
    InventoryMaus_BankCache.lastUpdated = timestamp
    InventoryMaus_BankCache.bankUpdated = timestamp
    InventoryMaus_BankCache.bank = scanBagList({ -1, 5, 6, 7, 8, 9, 10, 11 })
end

-- Shared collector for both JSON and CSV exporters
local function collectFilteredMaps(activeFilters)
    ns.UpdateBagCache()
    if ns.isBankOpen then
        ns.UpdateBankCache()
    end

    local bagMap = {}
    local bankMap = {}
    local combinedMap = {}
    local cache = InventoryMaus_BankCache or {}

    for itemID, data in pairs(cache.bags or {}) do
        if matchesAnyFilter(itemID, activeFilters) then
            local freshName = GetItemNameByIDFunc(itemID) or data.name or "Unknown"
            addCount(bagMap, itemID, freshName, data.count)
            addCount(combinedMap, itemID, freshName, data.count)
        end
    end

    local hasBankData = cache.bank ~= nil
    local bankSource = ns.isBankOpen and "live" or (hasBankData and "cached" or "none")
    local bankTimestamp = cache.bankUpdated or cache.lastUpdated or "never"

    if hasBankData then
        for itemID, data in pairs(cache.bank) do
            if matchesAnyFilter(itemID, activeFilters) then
                local freshName = GetItemNameByIDFunc(itemID) or data.name or "Unknown"
                addCount(bankMap, itemID, freshName, data.count)
                addCount(combinedMap, itemID, freshName, data.count)
            end
        end
    else
        print("|cffffcc00InventoryMaus:|r No cached bank data yet—visit a banker once to cache your bank.")
    end

    return bagMap, bankMap, combinedMap, bankSource, bankTimestamp
end

local function sortItemMap(itemMap)
    local list = {}
    for _, data in pairs(itemMap) do
        table.insert(list, data)
    end
    table.sort(list, function(a, b)
        return a.name < b.name
    end)
    return list
end

local function serializeItemMapJSON(itemMap)
    local entries = {}
    for _, data in ipairs(sortItemMap(itemMap)) do
        table.insert(entries, string.format(
            '{"itemID":%d,"name":"%s","totalCount":%d}',
            data.itemID,
            escapeJSON(data.name),
            data.count
        ))
    end
    return entries
end

function ns.GenerateJSON(activeFilters, activeFilterNames)
    local bagMap, bankMap, combinedMap, bankSource, bankTimestamp = collectFilteredMaps(activeFilters)

    local filterJsonArray = #activeFilterNames > 0
        and ('["' .. table.concat(activeFilterNames, '", "') .. '"]')
        or '["all"]'

    return string.format(
        '{\n  "character": "%s",\n  "realm": "%s",\n  "filters": %s,\n  "bankSource": "%s",\n  "bankLastUpdated": "%s",\n  "combined": [\n    %s\n  ],\n  "bags": [\n    %s\n  ],\n  "bank": [\n    %s\n  ]\n}',
        escapeJSON(UnitName("player")),
        escapeJSON(GetRealmName()),
        filterJsonArray,
        bankSource,
        escapeJSON(bankTimestamp),
        table.concat(serializeItemMapJSON(combinedMap), ",\n    "),
        table.concat(serializeItemMapJSON(bagMap), ",\n    "),
        table.concat(serializeItemMapJSON(bankMap), ",\n    ")
    )
end

function ns.GenerateCSV(activeFilters)
    local bagMap, bankMap, combinedMap = collectFilteredMaps(activeFilters)
    local charName = UnitName("player") or "Unknown"
    local realmName = GetRealmName() or "Unknown"

    local rows = {
        "Character,Realm,ItemID,ItemName,BagCount,BankCount,TotalCount"
    }

    for _, data in ipairs(sortItemMap(combinedMap)) do
        local bagCount = (bagMap[data.itemID] and bagMap[data.itemID].count) or 0
        local bankCount = (bankMap[data.itemID] and bankMap[data.itemID].count) or 0
        table.insert(rows, table.concat({
            escapeCSV(charName),
            escapeCSV(realmName),
            tostring(data.itemID),
            escapeCSV(data.name),
            tostring(bagCount),
            tostring(bankCount),
            tostring(data.count),
        }, ","))
    end

    return table.concat(rows, "\n")
end

function ns.GenerateDebugText()
    ns.UpdateBagCache()
    if ns.isBankOpen then
        ns.UpdateBankCache()
    end

    local cache = InventoryMaus_BankCache or {}
    local bankStatus = ns.isBankOpen and "LIVE" or (cache.bankUpdated and ("CACHED (" .. cache.bankUpdated .. ")") or "NONE")

    local lines = {
        "-- ItemSets.lua status: " .. (next(ns.ITEM_SETS or {}) and "LOADED" or "MISSING (restart WoW client)"),
        "-- Bank source: " .. bankStatus,
        "-- Copy lines below into ItemSets.lua:\n"
    }
    local seen = {}

    local function formatItemLine(itemID, fallbackName)
        if seen[itemID] then return end
        seen[itemID] = true
        local _, itemType, itemSubType, _, _, classID, subclassID = GetItemInfoInstantFunc(itemID)
        local name = GetItemNameByIDFunc(itemID) or fallbackName or "Unknown"
        table.insert(lines, string.format(
            "[%d]=true, -- %s (classID=%s, sub=%s, %s/%s)",
            itemID, name, tostring(classID), tostring(subclassID), tostring(itemType), tostring(itemSubType)
        ))
    end

    for itemID, data in pairs(cache.bags or {}) do
        formatItemLine(itemID, data.name)
    end
    for itemID, data in pairs(cache.bank or {}) do
        formatItemLine(itemID, data.name)
    end

    return table.concat(lines, "\n")
end

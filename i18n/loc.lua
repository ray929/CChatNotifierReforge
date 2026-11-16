local _addonName, _addon = ...;

-- All locale tables ship in one package and load unconditionally; the active one is
-- picked at runtime (client locale, or a manual override stored in the saved
-- variables). That is what makes "change language" a /reload away instead of
-- requiring a separate download per language.

local localeTables = {};
local currentCode = "enUS";

local L = setmetatable({}, {
    __index = function(_, key)
        local tbl = localeTables[currentCode];
        local value = tbl and tbl[key];
        if value == nil then
            local en = localeTables["enUS"];
            value = en and en[key];
        end
        if value == nil then
            return key;
        end
        return value;
    end;
});

--- Register a locale table and return it so the locale file can fill it in.
-- @param code The locale code, e.g. "enUS", "zhCN", "zhTW"
-- @return The table to write localized strings into
function _addon:AddLocalization(code)
    localeTables[code] = {};
    return localeTables[code];
end

--- Check whether a locale ships with the addon.
function _addon:HasLocale(code)
    return localeTables[code] ~= nil;
end

--- Select the active locale.
-- @param code "auto", nil, or a locale code
-- @return The locale code that actually became active
function _addon:SetLocale(code)
    if code == nil or code == "auto" or code == "" then
        code = GetLocale();
    end
    if not localeTables[code] then
        code = "enUS";
    end
    currentCode = code;
    return currentCode;
end

function _addon:GetLocaleCode()
    return currentCode;
end

--- Read one key from a specific locale table, ignoring the active locale.
-- Used where a stored setting has to be compared against every shipped default.
-- @param code Locale code, e.g. "enUS"
-- @param key Localization key
-- @return The value, or nil when that locale does not define the key
function _addon:GetLocalizedValue(code, key)
    local tbl = localeTables[code];
    if tbl then
        return tbl[key];
    end
    return nil;
end

--- Localization table. Missing keys fall back to enUS, then to the key itself.
function _addon:GetLocalization()
    return L;
end

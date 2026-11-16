local _addonName, _addon = ...;
local L = _addon:GetLocalization();

local eventFrame = CreateFrame("Frame");
local handlers = {};

local issecretvalue = _G.issecretvalue;
local FCF_StartAlertFlash = _G.FCF_StartAlertFlash;

local WATCHED_EVENTS = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL" };

local playerName = nil;
local notifyTimes = {};          -- player key -> GetTime() of last notification
local index = { entries = {}, globalBlocks = {} };

----------------------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------------------

local function Trim(value)
    return (tostring(value or ""):gsub("^%s*(.-)%s*$", "%1"));
end

local function GetPlayerName()
    if playerName == nil then
        playerName = UnitName("player") or "";
    end
    return playerName;
end

--- Strip the "-Realm" part off a cross-realm name.
local function NameWithoutRealm(name)
    if type(name) ~= "string" then
        return "";
    end
    local dash = name:find("-", 1, true);
    if dash then
        return name:sub(1, dash - 1);
    end
    return name;
end

--- Secret values (12.x) can reach chat payloads while a dungeon or raid encounter
-- runs. Searching one of those throws, so drop it instead of erroring.
local function IsReadable(value)
    if value == nil then
        return false;
    end
    if issecretvalue and issecretvalue(value) then
        return false;
    end
    return true;
end

----------------------------------------------------------------------------------------------------------------
-- Search parsing
--
-- One entry is one line in the list UI. A line may hold comma separated
-- alternatives. Inside an alternative "&" and "+" join required terms, "-" marks
-- an excluded term. An alternative made only of excluded terms becomes a global
-- block: it filters every notification the addon produces, which is what a lone
-- "-aa" line is for.
----------------------------------------------------------------------------------------------------------------

local function ParseEntry(entry)
    local parsed = { segments = {}, globalBlocks = {} };

    for chunk in tostring(entry):gmatch("[^,]+") do
        local segment = { match = {}, block = {} };

        for sign, term in chunk:gmatch("([&+%-]?)([^&+%-]+)") do
            term = Trim(term):lower();
            if term ~= "" then
                if sign == "-" then
                    table.insert(segment.block, term);
                else
                    table.insert(segment.match, term);
                end
            end
        end

        if #segment.match == 0 then
            for _, term in ipairs(segment.block) do
                table.insert(parsed.globalBlocks, term);
            end
        else
            table.insert(parsed.segments, segment);
        end
    end

    return parsed;
end

--- Rebuild the match index after any change to the list or an entry state.
function _addon:RefreshIndex()
    local entries = {};
    local names = {};
    local globalBlocks = {};

    for key in pairs(CChatNotifier_data) do
        table.insert(names, key);
    end
    table.sort(names);

    for _, key in ipairs(names) do
        local data = CChatNotifier_data[key];
        local parsed = ParseEntry(key);
        parsed.key = key;
        parsed.active = (data and data.active) and true or false;
        table.insert(entries, parsed);

        if parsed.active then
            for _, term in ipairs(parsed.globalBlocks) do
                table.insert(globalBlocks, term);
            end
        end
    end

    index.entries = entries;
    index.globalBlocks = globalBlocks;
end

--- Match one entry against an already lower-cased message.
-- @return the matched term plus its start and end position in the message
local function MatchEntry(entry, lowerMsg)
    for _, segment in ipairs(entry.segments) do
        local matchedTerm, startPos, endPos = nil, nil, nil;

        for _, term in ipairs(segment.match) do
            local first, last = lowerMsg:find(term, 1, true);
            if not first then
                matchedTerm = nil;
                break;
            end
            if not matchedTerm then
                matchedTerm, startPos, endPos = term, first, last;
            end
        end

        if matchedTerm then
            local blocked = false;
            for _, term in ipairs(segment.block) do
                if lowerMsg:find(term, 1, true) then
                    blocked = true;
                    break;
                end
            end
            if not blocked then
                return matchedTerm, startPos, endPos;
            end
        end
    end
    return nil;
end

----------------------------------------------------------------------------------------------------------------
-- Notification text
----------------------------------------------------------------------------------------------------------------

--- Build the notification line from the user format.
function _addon:FormNotifyMsg(search, source, from, msg, searchstart, searchend)
    local formed = CChatNotifier_settings.outputFormat or "";
    if formed == "" then
        return "";
    end

    -- Default color: <<RRGGBB>>, plain reset when absent
    local defaultColor = "|r";
    local fstart, fend = formed:find("<<%x%x%x%x%x%x>>");
    if fstart then
        defaultColor = "|cFF" .. formed:sub(fstart + 2, fend - 2);
        formed = formed:gsub("<<%x%x%x%x%x%x>>", function()
            return defaultColor;
        end);
    end
    formed = formed:gsub("<>", function()
        return defaultColor;
    end);

    -- Inline colors: <RRGGBB>
    fstart, fend = formed:find("<%x%x%x%x%x%x>");
    while fstart do
        local token = formed:sub(fstart, fend);
        local color = "|cFF" .. formed:sub(fstart + 1, fend - 1);
        formed = formed:gsub(token, function()
            return color;
        end, 1);
        fstart, fend = formed:find("<%x%x%x%x%x%x>");
    end

    local function Replace(token, value)
        formed = formed:gsub(token, function()
            return value or "";
        end);
    end

    local name = NameWithoutRealm(from);

    Replace("{K}", search);
    Replace("{S}", source);
    Replace("{P}", string.format("|Hplayer:%s|h%s|h", name, name));

    if searchstart and searchstart > 1 then
        Replace("{MS}", msg:sub(1, searchstart - 1));
    else
        Replace("{MS}", "");
    end

    Replace("{MF}", msg:sub(searchstart or 1, searchend or 0));

    if searchend and searchend < #msg then
        Replace("{ME}", msg:sub(searchend + 1));
    else
        Replace("{ME}", "");
    end

    local hours, minutes = GetGameTime();
    Replace("{T}", string.format("%02d:%02d", hours or 0, minutes or 0));

    return formed;
end

local function GetChatFrame(frameIndex)
    if type(frameIndex) ~= "number" then
        frameIndex = 1;
    end
    local chatFrame = _G["ChatFrame" .. frameIndex];
    if chatFrame and chatFrame.AddMessage then
        return chatFrame;
    end
    return _G["ChatFrame1"];
end

--- Print the notification, play the sound and flash the tab.
function _addon:PostNotification(notiMsg, frameIndex)
    local chatFrame = GetChatFrame(frameIndex);
    if not chatFrame then
        return;
    end

    if Trim(notiMsg) == "" then
        self:PrintError(L["ERR_NOTIFY_FORMAT_MISSING"]);
    else
        chatFrame:AddMessage(notiMsg);
    end

    local soundId = CChatNotifier_settings.soundId;
    if soundId and soundId ~= "" then
        pcall(PlaySoundFile, soundId, "Master");
    end

    if FCF_StartAlertFlash then
        pcall(FCF_StartAlertFlash, chatFrame);
    end
end

----------------------------------------------------------------------------------------------------------------
-- Chat handling
----------------------------------------------------------------------------------------------------------------

local function IsThrottled(playerKey)
    local window = tonumber(CChatNotifier_settings.antiSpamWindow) or 0;
    if window <= 0 then
        return false;
    end
    local last = notifyTimes[playerKey];
    return last ~= nil and (GetTime() - last) < window;
end

local function SearchMessage(msg, from, source)
    if not IsReadable(msg) or type(msg) ~= "string" or msg == "" then
        return;
    end
    if not IsReadable(from) then
        return;
    end

    local playerKey = NameWithoutRealm(from);
    if playerKey == "" or playerKey == GetPlayerName() then
        return;
    end

    if IsThrottled(playerKey) then
        return;
    end

    local lowerMsg = msg:lower();

    for _, term in ipairs(index.globalBlocks) do
        if lowerMsg:find(term, 1, true) then
            return;
        end
    end

    for _, entry in ipairs(index.entries) do
        if entry.active then
            local term, startPos, endPos = MatchEntry(entry, lowerMsg);
            if term then
                notifyTimes[playerKey] = GetTime();
                _addon:PostNotification(
                    _addon:FormNotifyMsg(term, source, from, msg, startPos, endPos),
                    CChatNotifier_settings.chatFrame
                );
                return;
            end
        end
    end
end

local function UpdateEventRegistration()
    local active = CChatNotifier_settings and CChatNotifier_settings.isActive;
    for _, event in ipairs(WATCHED_EVENTS) do
        if active then
            eventFrame:RegisterEvent(event);
        else
            eventFrame:UnregisterEvent(event);
        end
    end
    _addon:MinimapButtonUpdate();
end

--- Force monitoring on or off.
function _addon:SetActive(state)
    CChatNotifier_settings.isActive = state and true or false;
    UpdateEventRegistration();
    if self.MainUI_RefreshToggle then
        self:MainUI_RefreshToggle();
    end
end

--- Toggle monitoring on or off.
function _addon:ToggleAddon()
    self:SetActive(not CChatNotifier_settings.isActive);
end

----------------------------------------------------------------------------------------------------------------
-- List operations
----------------------------------------------------------------------------------------------------------------

--- Add a search line.
-- @return true when it was added, false when it already existed or was empty
function _addon:AddToList(search)
    search = Trim(search);
    if search == "" then
        return false;
    end
    if CChatNotifier_data[search] then
        return false;
    end

    CChatNotifier_data[search] = { active = true };
    self:RefreshIndex();
    self:MainUI_UpdateList();
    return true;
end

function _addon:RemoveFromList(search)
    CChatNotifier_data[search] = nil;
    self:RefreshIndex();
    self:MainUI_UpdateList();
end

--- Toggle one entry.
-- @return the new state
function _addon:ToggleEntry(search)
    local entry = CChatNotifier_data[search];
    if entry then
        entry.active = not entry.active;
        self:RefreshIndex();
        return entry.active;
    end
    return false;
end

function _addon:ClearList()
    for key in pairs(CChatNotifier_data) do
        CChatNotifier_data[key] = nil;
    end
    self:RefreshIndex();
    self:MainUI_UpdateList();
end

----------------------------------------------------------------------------------------------------------------
-- Events
----------------------------------------------------------------------------------------------------------------

function handlers.ADDON_LOADED(addonName)
    if addonName ~= _addonName then
        return;
    end
    eventFrame:UnregisterEvent("ADDON_LOADED");

    _addon:SetupSettings();
    _addon:RefreshIndex();
    _addon:InitMainUI();
    _addon:InitMinimapButton();
    _addon:BuildOptionsPanel();

    UpdateEventRegistration();

    if CChatNotifier_settings.firstStart then
        CChatNotifier_settings.firstStart = false;
        print(L["FIRST_START_MSG"]);
    end
end

function handlers.CHAT_MSG_CHANNEL(text, from, _language, channelName)
    SearchMessage(text, from, channelName or "");
end

--- The Settings API may not be loaded yet when our ADDON_LOADED runs, so retry once
-- the player is in the world.
function handlers.PLAYER_LOGIN()
    eventFrame:UnregisterEvent("PLAYER_LOGIN");
    if not _addon.optionsCategory then
        _addon:RegisterOptionsCategory();
    end
end

function handlers.CHAT_MSG_SAY(text, from)
    SearchMessage(text, from, L["VICINITY"]);
end

function handlers.CHAT_MSG_YELL(text, from)
    SearchMessage(text, from, L["VICINITY"]);
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    local handler = handlers[event];
    if handler then
        handler(...);
    end
end);
eventFrame:RegisterEvent("ADDON_LOADED");
eventFrame:RegisterEvent("PLAYER_LOGIN");

----------------------------------------------------------------------------------------------------------------
-- Slash command
----------------------------------------------------------------------------------------------------------------

SLASH_CCHATNOTIFIER1 = "/ccn";
SlashCmdList["CCHATNOTIFIER"] = function(arg)
    local raw = Trim(arg);
    local command = raw:lower();

    if command == "config" or command == "options" then
        _addon:OpenOptions();
        return;
    end

    if command == "help" or command == "?" then
        print(L["MSG_HELP"]);
        return;
    end

    if command:sub(1, 4) == "add " then
        local search = Trim(raw:sub(5));
        if search ~= "" then
            if _addon:AddToList(search) then
                print(string.format(L["MSG_ENTRY_ADDED"], search));
            else
                _addon:PrintError(L["UI_ADDFORM_ERR_EXISTS"]);
            end
        end
        return;
    end

    _addon:MainUI_OpenList();
end

----------------------------------------------------------------------------------------------------------------
-- Output helpers
----------------------------------------------------------------------------------------------------------------

function _addon:PrintError(msg)
    print("|cFFFF3333" .. _addonName .. ": " .. tostring(msg):gsub("|r", "|cFFFF3333"));
end

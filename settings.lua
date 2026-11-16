local _addonName, _addon = ...;
local L = _addon:GetLocalization();
local W = _addon.Widgets;

local MAX_ANTISPAM = 300;

-- The 1.1 default format, kept so an upgrade from the old version can be told
-- apart from a hand-edited format.
local LEGACY_FORMAT = "<<ccaaaa>>[{T}] Found <00ff00>{K}<>! [{S}]<ff66ff>[{P}]<>: <ffffaa>{MS}<00ff00>{MF}<ffffaa>{ME}";

local SOUND_TELL = "Sound/Interface/iTellMessage.ogg";
local SOUND_FOGHORN = "Sound/Doodad/LightHouseFogHorn.ogg";
local SOUND_DWARF = "Sound/Character/Dwarf/DwarfMale/DwarfMaleDeathA.ogg";
local SOUND_ARROW_HIT = "Sound/Item/Weapons/Bow/ArrowHitC.ogg";
local SOUND_ARROW_HIT2 = "Sound/Item/Weapons/Bow/ArrowHitA.ogg";
local SOUND_AXE_CRIT = "Sound/Item/Weapons/Axe2H/m2haxehitmetalweaponcrit.ogg";

local SOUND_ORDER = {
    "",
    SOUND_TELL,
    SOUND_FOGHORN,
    SOUND_DWARF,
    SOUND_ARROW_HIT,
    SOUND_ARROW_HIT2,
    SOUND_AXE_CRIT,
};

local DEFAULTSETTINGS = {
    firstStart = true,
    isActive = true,
    chatFrame = 1,
    soundId = SOUND_TELL,
    showMinimapButton = true,
    snapToMinimap = true,
    outputFormat = "",              -- filled from the active locale
    antiSpamWindow = 45,
    language = "auto",
    formatLocale = nil,             -- marks the format as already localized once
    version = "",
};

----------------------------------------------------------------------------------------------------------------
-- Small compatibility shims
----------------------------------------------------------------------------------------------------------------

local function GetAddonVersion()
    local name = _addonName;
    if _G.C_AddOns and _G.C_AddOns.GetAddOnMetadata then
        return _G.C_AddOns.GetAddOnMetadata(name, "Version") or "";
    end
    if _G.GetAddOnMetadata then
        return _G.GetAddOnMetadata(name, "Version") or "";
    end
    return "";
end

local function ChatWindowInfo(index)
    if _G.FCF_GetChatWindowInfo then
        return _G.FCF_GetChatWindowInfo(index);
    end
    if _G.GetChatWindowInfo then
        return _G.GetChatWindowInfo(index);
    end
    return nil;
end

local function SoundLabel(id)
    if id == SOUND_TELL then return L["SOUND_TELL"] end
    if id == SOUND_FOGHORN then return L["SOUND_FOGHORN"] end
    if id == SOUND_DWARF then return L["SOUND_DWARF"] end
    if id == SOUND_ARROW_HIT then return L["SOUND_ARROW_HIT"] end
    if id == SOUND_ARROW_HIT2 then return L["SOUND_ARROW_HIT2"] end
    if id == SOUND_AXE_CRIT then return L["SOUND_AXE_CRIT"] end
    return id;
end

----------------------------------------------------------------------------------------------------------------
-- Settings setup
----------------------------------------------------------------------------------------------------------------

--- Handle side effects of a changed setting.
function _addon:AfterSettingsChange()
    self:MinimapButtonUpdate();
    if CChatNotifier_settings.snapToMinimap and self.MinimapButtonSnap then
        self:MinimapButtonSnap();
    end
end

--- Normalize saved variables and pick the active locale.
function _addon:SetupSettings()
    if type(CChatNotifier_data) ~= "table" then
        CChatNotifier_data = {};
    end
    if type(CChatNotifier_settings) ~= "table" then
        CChatNotifier_settings = {};
    end

    for key, value in pairs(DEFAULTSETTINGS) do
        if CChatNotifier_settings[key] == nil then
            CChatNotifier_settings[key] = value;
        end
    end

    -- Drop keys the addon no longer knows about.
    for key in pairs(CChatNotifier_settings) do
        if DEFAULTSETTINGS[key] == nil then
            CChatNotifier_settings[key] = nil;
        end
    end

    CChatNotifier_settings.version = GetAddonVersion();

    -- Entries saved by 1.x carry a "words" list; the reforge parses the key itself,
    -- so a stale list would only confuse whoever reads the saved variables.
    for _, data in pairs(CChatNotifier_data) do
        if type(data) == "table" then
            data.words = nil;
            if data.active == nil then
                data.active = true;
            end
        end
    end

    if CChatNotifier_settings.antiSpamWindow == nil then
        CChatNotifier_settings.antiSpamWindow = DEFAULTSETTINGS.antiSpamWindow;
    end

    self:SetLocale(CChatNotifier_settings.language);

    -- Fill in the default format, and re-localize it for people upgrading from 1.x,
    -- whose saved format is the old English template.
    local format = CChatNotifier_settings.outputFormat;
    if format == nil or format == "" or format == LEGACY_FORMAT then
        CChatNotifier_settings.outputFormat = L["CHAT_NOTIFY_FORMAT"];
    end

    if not CChatNotifier_settings.formatLocale then
        CChatNotifier_settings.formatLocale = self:GetLocaleCode();
    end
end

----------------------------------------------------------------------------------------------------------------
-- Options panel
----------------------------------------------------------------------------------------------------------------

local function ChatFrameOptions()
    local options = {};
    local count = _G.NUM_CHAT_WINDOWS or 10;

    for index = 1, count do
        local name, _, _, _, _, _, shown, _, docked = ChatWindowInfo(index);
        if name and name ~= "" and (shown or docked) then
            table.insert(options, { value = index, text = name });
        end
    end

    if #options == 0 then
        table.insert(options, { value = 1, text = _G.ChatFrame1 and _G.ChatFrame1.name or "1" });
    end
    return options;
end

local function LanguageOptions()
    local options = {
        { value = "auto", text = string.format(L["LANG_AUTO"], GetLocale()) },
        { value = "enUS", text = "English" },
        { value = "zhCN", text = "简体中文" },
        { value = "zhTW", text = "正體中文" },
    };
    return options;
end

local function SoundOptions()
    local options = {};
    for _, id in ipairs(SOUND_ORDER) do
        table.insert(options, { value = id, text = (id == "") and L["SOUND_NO_SOUND"] or SoundLabel(id) });
    end
    return options;
end

--- Build the settings panel and register it as a Settings category.
function _addon:BuildOptionsPanel()
    if self.optionsPanel then
        return;
    end

    -- The settings window is shorter than this panel's content, and a Settings
    -- canvas does not scroll on its own, so everything below lives in a scroll
    -- child and the canvas itself only ever fills the visible area.
    local panel = CreateFrame("Frame", "CChatNotifierOptionsPanel", UIParent);
    panel:SetSize(600, 520);
    self.optionsPanel = panel;

    local scroll = CreateFrame("ScrollFrame", nil, panel);
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -4);
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -4, 4);
    scroll:EnableMouseWheel(true);
    self.optionsScroll = scroll;

    local content = CreateFrame("Frame", nil, scroll);
    content:SetWidth(560);
    scroll:SetScrollChild(content);

    local function ScrollBy(delta)
        local range = scroll:GetVerticalScrollRange() or 0;
        local value = (scroll:GetVerticalScroll() or 0) - delta * 40;
        if value < 0 then
            value = 0;
        elseif value > range then
            value = range;
        end
        scroll:SetVerticalScroll(value);
    end

    scroll:SetScript("OnMouseWheel", function(_, delta)
        ScrollBy(delta);
    end);

    local settings = CChatNotifier_settings;
    local y = -10;

    local function Place(frame, height, indent)
        frame:SetPoint("TOPLEFT", content, "TOPLEFT", indent or 10, y);
        y = y - (height or 22) - 8;
    end

    -- General
    local generalHeading = W.Heading(content, L["SETTINGS_HEAD_GENERAL"]);
    generalHeading:SetPoint("TOPLEFT", content, "TOPLEFT", 10, y);
    y = y - 28;

    local languagePicker = W.Picker(content, L["SETTINGS_LANGUAGE"], 200);
    languagePicker:SetOptions(LanguageOptions);
    languagePicker:SetValue(settings.language);
    languagePicker:SetOnSelect(function(value)
        settings.language = value;
        print(L["MSG_RELOAD_REQUIRED"]);
    end);
    Place(languagePicker, 22, 190);

    local activeBox = W.Checkbox(content, L["SETTINGS_ACTIVE"]);
    activeBox:SetChecked(settings.isActive and true or false);
    activeBox:Refresh();
    activeBox:SetScript("OnClick", function(self)
        _addon:SetActive(self:GetChecked() and true or false);
    end);
    W.SetTooltip(activeBox, L["SETTINGS_ACTIVE_TT"]);
    Place(activeBox, 18, 12);

    local chatFramePicker = W.Picker(content, L["SETTINGS_CHATFRAME"], 200);
    chatFramePicker:SetOptions(ChatFrameOptions);
    chatFramePicker:SetValue(settings.chatFrame);
    chatFramePicker:SetOnSelect(function(value)
        settings.chatFrame = value;
    end);
    Place(chatFramePicker, 22, 190);

    local soundPicker = W.Picker(content, L["SETTINGS_SOUNDID"], 200);
    soundPicker:SetOptions(SoundOptions);
    soundPicker:SetValue(settings.soundId);
    soundPicker:SetOnSelect(function(value)
        settings.soundId = value;
        if value ~= "" then
            pcall(PlaySoundFile, value, "Master");
        end
    end);
    Place(soundPicker, 22, 190);

    local antiSpamRow = CreateFrame("Frame", nil, content);
    antiSpamRow:SetSize(340, 22);
    local antiSpamLabel = W.Text(antiSpamRow, L["SETTINGS_ANTISPAM"], "GameFontHighlight");
    antiSpamLabel:SetPoint("LEFT", 0, 0);

    local antiSpam = W.EditBox(antiSpamRow, 60, 22);
    antiSpam:SetNumeric(true);
    antiSpam:SetPoint("LEFT", antiSpamLabel, "RIGHT", 6, 0);
    antiSpam:SetText(tostring(settings.antiSpamWindow or 0));
    antiSpam:SetScript("OnEnterPressed", function(self)
        self:ClearFocus();
    end);
    antiSpam:SetScript("OnEditFocusLost", function(self)
        local value = tonumber(self:GetText()) or 0;
        value = math.max(0, math.min(MAX_ANTISPAM, math.floor(value)));
        settings.antiSpamWindow = value;
        self:SetText(tostring(value));
    end);
    W.SetTooltip(antiSpam, L["SETTINGS_ANTISPAM_TT"]);
    Place(antiSpamRow, 22);

    local showMinimap = W.Checkbox(content, L["SETTINGS_MINIMAP"]);
    showMinimap:SetChecked(settings.showMinimapButton and true or false);
    showMinimap:Refresh();
    showMinimap:SetScript("OnClick", function(self)
        settings.showMinimapButton = self:GetChecked() and true or false;
        self:Refresh();
        _addon:AfterSettingsChange();
    end);
    W.SetTooltip(showMinimap, L["SETTINGS_MINIMAP_TT"]);
    Place(showMinimap, 18, 12);

    local snapMinimap = W.Checkbox(content, L["SETTINGS_SNAP_MINIMAP"]);
    snapMinimap:SetChecked(settings.snapToMinimap and true or false);
    snapMinimap:Refresh();
    snapMinimap:SetScript("OnClick", function(self)
        settings.snapToMinimap = self:GetChecked() and true or false;
        self:Refresh();
        _addon:AfterSettingsChange();
    end);
    W.SetTooltip(snapMinimap, L["SETTINGS_SNAP_MINIMAP_TT"]);
    Place(snapMinimap, 18, 12);

    -- Search syntax help
    local searchHeading = W.Heading(content, L["SETTINGS_HEAD_SEARCH"]);
    searchHeading:SetPoint("TOPLEFT", content, "TOPLEFT", 10, y);
    y = y - 28;

    -- Width first, text second: a font string measures its wrapped height only once
    -- its width is known, and the layout below depends on that height.
    local searchHelp = W.Text(content, nil, "GameFontHighlightSmall");
    searchHelp:SetPoint("TOPLEFT", content, "TOPLEFT", 14, y);
    searchHelp:SetWidth(560);
    searchHelp:SetJustifyH("LEFT");
    searchHelp:SetText(L["SETTINGS_SEARCH_DESC"]);
    y = y - math.max(searchHelp:GetStringHeight() or 0, 60) - 14;

    -- Notification format
    local formatHeading = W.Heading(content, L["SETTINGS_HEAD_FORMAT"]);
    formatHeading:SetPoint("TOPLEFT", content, "TOPLEFT", 10, y);
    y = y - 28;

    local formatHelp = W.Text(content, nil, "GameFontHighlightSmall");
    formatHelp:SetPoint("TOPLEFT", content, "TOPLEFT", 14, y);
    formatHelp:SetWidth(560);
    formatHelp:SetJustifyH("LEFT");
    formatHelp:SetText(L["SETTINGS_FORMAT_DESC"]);
    y = y - math.max(formatHelp:GetStringHeight() or 0, 100) - 12;

    local preview = W.Text(content, "", "GameFontHighlightSmall");
    preview:SetPoint("TOPLEFT", content, "TOPLEFT", 14, y - 16);
    preview:SetWidth(560);
    preview:SetJustifyH("LEFT");
    y = y - 40;

    local formatEdit = W.EditBox(content, 560, 60, true);
    formatEdit:SetText(settings.outputFormat or "");
    Place(formatEdit, 60);

    local function UpdatePreview()
        local previous = settings.outputFormat;
        settings.outputFormat = formatEdit:GetText();
        preview:SetText(_addon:FormNotifyMsg("mankrik", L["VICINITY"], UnitName("player") or "Player",
            "LFM mankriks wife exploration team!", 5, 11));
        settings.outputFormat = previous;
    end

    formatEdit:SetScript("OnTextChanged", function()
        UpdatePreview();
    end);
    formatEdit:SetScript("OnEditFocusLost", function(self)
        settings.outputFormat = self:GetText();
        UpdatePreview();
    end);

    local testButton = W.Button(content, L["SETTINGS_TEST_CHAT"], 130);
    testButton:SetPoint("TOPLEFT", content, "TOPLEFT", 14, y);
    testButton:SetScript("OnClick", function()
        local previous = settings.outputFormat;
        settings.outputFormat = formatEdit:GetText();
        _addon:PostNotification(
            _addon:FormNotifyMsg("mankrik", L["VICINITY"], UnitName("player") or "Player",
                "LFM mankriks wife exploration team!", 5, 11),
            settings.chatFrame
        );
        settings.outputFormat = previous;
    end);

    local resetButton = W.Button(content, L["SETTINGS_FORMAT_RESET"], 170);
    resetButton:SetPoint("LEFT", testButton, "RIGHT", 10, 0);
    resetButton:SetScript("OnClick", function()
        settings.outputFormat = L["CHAT_NOTIFY_FORMAT"];
        formatEdit:SetText(settings.outputFormat);
        UpdatePreview();
    end);

    y = y - 34;

    content:SetHeight(math.abs(y) + 20);
    scroll:SetVerticalScroll(0);

    UpdatePreview();
    self.panelFormatEdit = formatEdit;

    self:RegisterOptionsCategory();
end

--- Register the panel as a Settings category. Safe to call repeatedly: the Settings
-- API can be unavailable while addons load, so it is retried on PLAYER_LOGIN.
-- @return true when the category exists afterwards
function _addon:RegisterOptionsCategory()
    if self.optionsCategory then
        return true;
    end
    if not self.optionsPanel then
        return false;
    end
    if not (_G.Settings and _G.Settings.RegisterCanvasLayoutCategory) then
        return false;
    end

    local category = _G.Settings.RegisterCanvasLayoutCategory(self.optionsPanel, _addonName);
    _G.Settings.RegisterAddOnCategory(category);
    self.optionsCategory = category;
    return true;
end

--- Open the settings category of this addon.
function _addon:OpenOptions()
    if not self:RegisterOptionsCategory() then
        self:PrintError("settings category is unavailable");
        return;
    end

    if _G.Settings and _G.Settings.OpenToCategory then
        local id = self.optionsCategory.GetID and self.optionsCategory:GetID() or _addonName;
        if pcall(_G.Settings.OpenToCategory, id) then
            return;
        end
        pcall(_G.Settings.OpenToCategory, _addonName);
    end
end

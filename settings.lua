local _addonName, _addon = ...;
local L = _addon:GetLocalization();
local W = _addon.Widgets;

local MAX_ANTISPAM = 300;

-- Two columns for the whole options page: every label starts at LABEL_X, every
-- control at CONTROL_X. Labels therefore read as one left-aligned column instead
-- of a ragged right-aligned edge.
local LABEL_X = 14;
local CONTROL_X = 190;
local LABEL_WIDTH = CONTROL_X - LABEL_X;

local IMG_LOGO = "Interface\\AddOns\\CChatNotifier\\img\\logo";
local IMG_LOGO_OFF = "Interface\\AddOns\\CChatNotifier\\img\\logoo";

-- Every shipped default format. The 1.1 English template is byte for byte the same
-- as the enUS default, so it needs no separate entry.
local DEFAULT_FORMAT_LOCALES = { "enUS", "zhCN", "zhTW" };

-- Blizzard's sound files cannot be played by path since 8.2.0, so a sound is stored
-- as a short key and resolved to a SOUNDKIT entry by the addon (see main.lua).
local DEFAULT_SOUND = "tell";

local DEFAULTSETTINGS = {
    firstStart = true,
    isActive = true,
    chatFrame = 1,
    soundId = DEFAULT_SOUND,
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

--- Version string as shown to the player.
--
-- CurseForge substitutes @project-version@ with the tag name, and the tag
-- convention in this ecosystem is v-prefixed (BigWigs, ElvUI and Details all tag
-- that way). The prefix is dropped here so the page reads "2.0.0" instead of
-- "v2.0.0"; the tag itself keeps it.
local function GetAddonVersion()
    local name = _addonName;
    local version = "";

    if _G.C_AddOns and _G.C_AddOns.GetAddOnMetadata then
        version = _G.C_AddOns.GetAddOnMetadata(name, "Version") or "";
    elseif _G.GetAddOnMetadata then
        version = _G.GetAddOnMetadata(name, "Version") or "";
    end

    return (tostring(version):gsub("^[vV]", ""));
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

----------------------------------------------------------------------------------------------------------------
-- Saved variables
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

    -- A saved value can still be "", a string left over from 1.x, or a stale
    -- float. Anything that is not a number makes the throttle silently disappear,
    -- so it is normalized to a whole number inside the allowed range.
    local window = tonumber(CChatNotifier_settings.antiSpamWindow);
    if window == nil then
        window = DEFAULTSETTINGS.antiSpamWindow;
    end
    window = math.floor(window);
    if window < 0 then
        window = 0;
    elseif window > MAX_ANTISPAM then
        window = MAX_ANTISPAM;
    end
    CChatNotifier_settings.antiSpamWindow = window;

    self:SetLocale(CChatNotifier_settings.language);

    -- 1.x stored a Blizzard sound path here, and those stopped playing in 8.2.0.
    -- Anything that is neither an empty choice nor a known key falls back to the
    -- default instead of leaving the picker pointing at nothing.
    local sound = CChatNotifier_settings.soundId;
    if sound ~= "" and self:GetSoundChoice(sound) == nil then
        CChatNotifier_settings.soundId = DEFAULT_SOUND;
    end

    -- A saved format that still equals a shipped default has never been edited, so
    -- it follows the active locale instead of freezing the language it was born in.
    -- Anything else is the player's own text and is left alone.
    local format = CChatNotifier_settings.outputFormat;
    local isDefault = (format == nil or format == "");
    if not isDefault then
        for _, code in ipairs(DEFAULT_FORMAT_LOCALES) do
            if format == self:GetLocalizedValue(code, "CHAT_NOTIFY_FORMAT") then
                isDefault = true;
                break;
            end
        end
    end

    if isDefault then
        CChatNotifier_settings.outputFormat = L["CHAT_NOTIFY_FORMAT"];
    end

    CChatNotifier_settings.formatLocale = self:GetLocaleCode();
end

----------------------------------------------------------------------------------------------------------------
-- Option values
----------------------------------------------------------------------------------------------------------------

--- Display name for one chat window. The client reports "" for a tab the player
-- never renamed, and reports nothing at all while the frames are still being
-- created, so a localized "Chat <n>" is used instead of a bare number.
local function ChatFrameLabel(index, name)
    if type(name) == "string" and name ~= "" then
        return name;
    end
    local frame = _G["ChatFrame" .. index];
    if frame and type(frame.name) == "string" and frame.name ~= "" then
        return frame.name;
    end
    return string.format(L["CHATFRAME_FMT"], index);
end

local function ChatFrameOptions()
    local options = {};
    local count = _G.NUM_CHAT_WINDOWS or 10;

    for index = 1, count do
        local name, _, _, _, _, _, shown, _, docked = ChatWindowInfo(index);
        local frame = _G["ChatFrame" .. index];
        -- Window 1 is always offered: right after login it can report neither
        -- shown nor docked, and the picker then used to fall back to "1".
        if frame and (index == 1 or shown or docked) then
            table.insert(options, { value = index, text = ChatFrameLabel(index, name) });
        end
    end

    if #options == 0 then
        table.insert(options, { value = 1, text = string.format(L["CHATFRAME_FMT"], 1) });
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
    local options = { { value = "", text = L["SOUND_NO_SOUND"] } };
    for _, choice in ipairs(_addon.soundChoices) do
        table.insert(options, { value = choice.key, text = L[choice.label] });
    end
    return options;
end

-- A picker instead of a free text field: the value is always visible, and a
-- numeric edit box on this client swallowed the text it was given at build time.
local ANTISPAM_CHOICES = { 0, 10, 15, 20, 30, 45, 60, 90, 120, 300 };

local function AntiSpamLabel(seconds)
    if seconds <= 0 then
        return L["ANTISPAM_OFF"];
    end
    return string.format(L["ANTISPAM_SECONDS"], seconds);
end

local function AntiSpamOptions()
    local values = {};
    for _, seconds in ipairs(ANTISPAM_CHOICES) do
        table.insert(values, seconds);
    end

    -- A value typed into an earlier build stays selectable rather than being
    -- rewritten to whatever the nearest choice would be.
    local stored = tonumber(CChatNotifier_settings.antiSpamWindow) or 0;
    local found = false;
    for _, seconds in ipairs(values) do
        if seconds == stored then
            found = true;
            break;
        end
    end
    if not found then
        table.insert(values, stored);
        table.sort(values);
    end

    local options = {};
    for _, seconds in ipairs(values) do
        table.insert(options, { value = seconds, text = AntiSpamLabel(seconds) });
    end
    return options;
end

----------------------------------------------------------------------------------------------------------------
-- Language switching
----------------------------------------------------------------------------------------------------------------

--- Resolve a stored language setting to the locale code it activates.
-- "auto" follows the client, exactly as SetLocale does at load time.
local function ResolveLocale(code)
    if code == nil or code == "auto" or code == "" then
        return GetLocale();
    end
    return code;
end

--- Offer a reload when the picked language is not the one on screen.
-- The picker value is already saved, so declining only postpones the switch:
-- the next login starts in the new language either way.
-- @return true when the setting differs from the live locale
local function PromptReload(language)
    if ResolveLocale(language) == _addon:GetLocaleCode() then
        return false;
    end

    local dialogs = _G.StaticPopupDialogs;
    local show = _G.StaticPopup_Show;

    -- Registered lazily: the popup table belongs to Blizzard and may not exist
    -- yet when this file loads on a client that builds it later.
    if dialogs and show then
        dialogs["CCHATNOTIFIER_RELOAD"] = {
            text = L["MSG_RELOAD_PROMPT"],
            button1 = L["BTN_RELOAD"],
            button2 = L["BTN_LATER"],
            OnAccept = function()
                if _G.ReloadUI then
                    _G.ReloadUI();
                end
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        };
        if pcall(show, "CCHATNOTIFIER_RELOAD") then
            return true;
        end
    end

    print(L["MSG_RELOAD_REQUIRED"]);
    return true;
end

----------------------------------------------------------------------------------------------------------------
-- Overview page: what the addon category itself shows
----------------------------------------------------------------------------------------------------------------

--- Update the live status line and logo on the overview page.
function _addon:RefreshStatus()
    local panel = self.overviewPanel;
    if not panel or not panel.statusText then
        return;
    end

    local active = CChatNotifier_settings and CChatNotifier_settings.isActive;
    if active then
        panel.statusText:SetText(L["OVERVIEW_STATUS_ON"]);
        panel.statusText:SetTextColor(0.3, 1, 0.3);
    else
        panel.statusText:SetText(L["OVERVIEW_STATUS_OFF"]);
        panel.statusText:SetTextColor(1, 0.35, 0.35);
    end

    if panel.logo then
        panel.logo:SetTexture(active and IMG_LOGO or IMG_LOGO_OFF);
    end
end

--- Build the page shown when the addon category itself is selected.
function _addon:BuildOverviewPanel()
    if self.overviewPanel then
        return self.overviewPanel;
    end

    local panel = CreateFrame("Frame", "CChatNotifierOverviewPanel", UIParent);
    panel:SetSize(600, 520);
    self.overviewPanel = panel;

    local logo = panel:CreateTexture(nil, "ARTWORK");
    logo:SetSize(48, 48);
    logo:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -18);
    logo:SetTexture(IMG_LOGO);
    panel.logo = logo;

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge");
    title:SetPoint("LEFT", logo, "RIGHT", 14, 12);
    title:SetText(_addonName);
    title:SetTextColor(1, 0.82, 0);

    local version = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    version:SetPoint("LEFT", logo, "RIGHT", 14, -12);
    version:SetText(string.format(L["OVERVIEW_VERSION"], GetAddonVersion()));

    local desc = W.Text(panel, nil, "GameFontHighlight");
    desc:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -84);
    desc:SetWidth(560);
    desc:SetJustifyH("LEFT");
    desc:SetText(L["OVERVIEW_DESC"]);

    local status = W.Text(panel, "", "GameFontNormal");
    status:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -18);
    panel.statusText = status;

    local hint = W.Text(panel, nil, "GameFontHighlightSmall");
    hint:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, -16);
    hint:SetWidth(560);
    hint:SetJustifyH("LEFT");
    hint:SetText(L["OVERVIEW_HINT"]);

    local listButton = W.Button(panel, L["SUB_LIST"], 160, 24);
    listButton:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -20);
    listButton:SetScript("OnClick", function()
        _addon:OpenSettings("list");
    end);

    local optionsButton = W.Button(panel, L["SUB_OPTIONS"], 160, 24);
    optionsButton:SetPoint("LEFT", listButton, "RIGHT", 10, 0);
    optionsButton:SetScript("OnClick", function()
        _addon:OpenSettings("options");
    end);

    panel:SetScript("OnShow", function()
        _addon:RefreshStatus();
    end);

    self:RefreshStatus();
    return panel;
end

----------------------------------------------------------------------------------------------------------------
-- Options page
----------------------------------------------------------------------------------------------------------------

--- Wire a checkbox to a boolean setting.
--
-- The target state is derived from the setting instead of being read back with
-- GetChecked, and the box is redrawn before the side effects run. A CheckButton
-- flips its own flag on click, so a handler that forgets Refresh() leaves the
-- gold square lit while the setting underneath already changed.
-- @param box The checkbox created by W.Checkbox
-- @param getValue Returns the current value of the setting
-- @param setValue Stores a new value and applies its side effects
local function BindCheckbox(box, getValue, setValue)
    box.getValue = getValue;

    box:SetChecked(getValue() and true or false);
    box:Refresh();

    box:SetScript("OnClick", function(self)
        local wanted = not getValue();
        self:SetChecked(wanted);
        self:Refresh();
        setValue(wanted);
    end);
end

--- Redraw the parts of the options page that depend on live client state.
-- The chat window list is not complete while addons load, so the picker is
-- refreshed at PLAYER_LOGIN and every time the page is shown.
function _addon:RefreshOptionsWidgets()
    -- Redraw the hand drawn checkboxes from the settings: the state can change
    -- while the page is hidden (slash command, minimap button), and a stale mark
    -- reads as "the switch does not work".
    local boxes = { self.activeBox, self.showMinimapBox, self.snapMinimapBox };
    for _, box in ipairs(boxes) do
        if box and box.getValue then
            box:SetChecked(box.getValue() and true or false);
            box:Refresh();
        end
    end

    -- Re-read the stored value: the row is built while the saved variables are
    -- still being normalized on a first install.
    local antiSpam = self.antiSpamPicker;
    if antiSpam then
        antiSpam:SetOptions(AntiSpamOptions);
        antiSpam:SetValue(CChatNotifier_settings.antiSpamWindow);
    end

    local picker = self.chatFramePicker;
    if not picker then
        return;
    end

    local options = ChatFrameOptions();
    local current = CChatNotifier_settings.chatFrame;
    local valid = false;
    for _, option in ipairs(options) do
        if option.value == current then
            valid = true;
            break;
        end
    end

    if not valid and options[1] then
        CChatNotifier_settings.chatFrame = options[1].value;
    end

    picker:SetOptions(ChatFrameOptions);
    picker:SetValue(CChatNotifier_settings.chatFrame);
end

--- Build the options page and register it as a Settings subcategory.
function _addon:BuildOptionsPanel()
    if self.optionsPanel then
        return self.optionsPanel;
    end

    -- The settings window is shorter than this page's content, and a Settings
    -- canvas does not scroll on its own, so everything below lives in a scroll
    -- child and the canvas itself only ever fills the visible area.
    local panel = CreateFrame("Frame", "CChatNotifierOptionsPanel", UIParent);
    panel:SetSize(600, 520);
    self.optionsPanel = panel;

    -- Chat window names are only reliable once the client finished building the
    -- chat frames, so the dependent rows are rebuilt whenever the page appears.
    panel:SetScript("OnShow", function()
        _addon:RefreshOptionsWidgets();
    end);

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

    scroll:SetScript("OnSizeChanged", function(_, width)
        content:SetWidth(math.max(width, 200));
    end);

    local settings = CChatNotifier_settings;
    local y = -10;

    local function Place(frame, height, indent)
        frame:SetPoint("TOPLEFT", content, "TOPLEFT", indent or 10, y);
        y = y - (height or 22) - 8;
    end

    -- General
    local generalHeading = W.Heading(content, L["SETTINGS_HEAD_GENERAL"]);
    generalHeading:SetPoint("TOPLEFT", content, "TOPLEFT", LABEL_X, y);
    y = y - 28;

    local languagePicker = W.Picker(content, L["SETTINGS_LANGUAGE"], 200, LABEL_WIDTH);
    languagePicker:SetOptions(LanguageOptions);
    languagePicker:SetValue(settings.language);
    languagePicker:SetOnSelect(function(value)
        settings.language = value;
        PromptReload(value);
    end);
    Place(languagePicker, 22, CONTROL_X);

    local activeBox = W.Checkbox(content, L["SETTINGS_ACTIVE"]);
    BindCheckbox(activeBox,
        function()
            return CChatNotifier_settings.isActive;
        end,
        function(value)
            _addon:SetActive(value);
        end);
    W.SetTooltip(activeBox, L["SETTINGS_ACTIVE_TT"]);
    Place(activeBox, 26, 12);
    self.activeBox = activeBox;

    local chatFramePicker = W.Picker(content, L["SETTINGS_CHATFRAME"], 200, LABEL_WIDTH);
    chatFramePicker:SetOptions(ChatFrameOptions);
    chatFramePicker:SetValue(settings.chatFrame);
    chatFramePicker:SetOnSelect(function(value)
        settings.chatFrame = value;
    end);
    Place(chatFramePicker, 22, CONTROL_X);
    self.chatFramePicker = chatFramePicker;

    local soundPicker = W.Picker(content, L["SETTINGS_SOUNDID"], 200, LABEL_WIDTH);
    soundPicker:SetOptions(SoundOptions);
    soundPicker:SetValue(settings.soundId);
    soundPicker:SetOnSelect(function(value)
        settings.soundId = value;
        _addon:PlayNotificationSound(value);
    end);
    Place(soundPicker, 22, CONTROL_X);

    local antiSpamPicker = W.Picker(content, L["SETTINGS_ANTISPAM"], 200, LABEL_WIDTH);
    antiSpamPicker:SetOptions(AntiSpamOptions);
    antiSpamPicker:SetValue(settings.antiSpamWindow);
    antiSpamPicker:SetOnSelect(function(value)
        settings.antiSpamWindow = value;
    end);
    W.SetTooltip(antiSpamPicker, L["SETTINGS_ANTISPAM_TT"]);
    Place(antiSpamPicker, 22, CONTROL_X);
    self.antiSpamPicker = antiSpamPicker;

    local showMinimap = W.Checkbox(content, L["SETTINGS_MINIMAP"]);
    BindCheckbox(showMinimap,
        function()
            return CChatNotifier_settings.showMinimapButton;
        end,
        function(value)
            CChatNotifier_settings.showMinimapButton = value;
            _addon:AfterSettingsChange();
        end);
    W.SetTooltip(showMinimap, L["SETTINGS_MINIMAP_TT"]);
    Place(showMinimap, 26, 12);
    self.showMinimapBox = showMinimap;

    local snapMinimap = W.Checkbox(content, L["SETTINGS_SNAP_MINIMAP"]);
    BindCheckbox(snapMinimap,
        function()
            return CChatNotifier_settings.snapToMinimap;
        end,
        function(value)
            CChatNotifier_settings.snapToMinimap = value;
            _addon:AfterSettingsChange();
        end);
    W.SetTooltip(snapMinimap, L["SETTINGS_SNAP_MINIMAP_TT"]);
    Place(snapMinimap, 26, 12);
    self.snapMinimapBox = snapMinimap;

    -- Search syntax help
    local searchHeading = W.Heading(content, L["SETTINGS_HEAD_SEARCH"]);
    searchHeading:SetPoint("TOPLEFT", content, "TOPLEFT", LABEL_X, y);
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
    formatHeading:SetPoint("TOPLEFT", content, "TOPLEFT", LABEL_X, y);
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
    return panel;
end

----------------------------------------------------------------------------------------------------------------
-- Category registration
----------------------------------------------------------------------------------------------------------------

--- Build every page once. Nothing is registered yet; that happens in
-- RegisterSettingsCategories, which can be retried.
function _addon:BuildSettings()
    if self.settingsBuilt then
        return;
    end
    self.settingsBuilt = true;

    self:BuildOverviewPanel();
    self:BuildListPage();
    self:BuildOptionsPanel();
    self:RegisterSettingsCategories();
end

--- Register the addon as a Settings category with two subcategories.
--
-- Safe to call repeatedly: the Settings API can be unavailable while addons load,
-- so the call is retried on PLAYER_LOGIN. If the client has no subcategory support
-- the two pages are registered as separate top-level categories instead, so the
-- settings stay reachable.
-- @return true when the categories exist afterwards
function _addon:RegisterSettingsCategories()
    if self.categoryParent then
        return true;
    end
    if not (self.overviewPanel and self.listPanel and self.optionsPanel) then
        return false;
    end

    local Settings = _G.Settings;
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then
        return false;
    end

    local parent = Settings.RegisterCanvasLayoutCategory(self.overviewPanel, _addonName);
    if not parent then
        return false;
    end
    Settings.RegisterAddOnCategory(parent);
    self.categoryParent = parent;

    -- pcall: if a client rejects the subcategory call we still want the parent
    -- category to survive, and the fallback below to take over.
    if Settings.RegisterCanvasLayoutSubcategory then
        local okList, listCategory = pcall(Settings.RegisterCanvasLayoutSubcategory, parent, self.listPanel, L["SUB_LIST"]);
        if okList then
            self.categoryList = listCategory;
        end
        local okOptions, optionsCategory = pcall(Settings.RegisterCanvasLayoutSubcategory, parent, self.optionsPanel, L["SUB_OPTIONS"]);
        if okOptions then
            self.categoryOptions = optionsCategory;
        end
    end

    if not self.categoryList then
        self.categoryList = Settings.RegisterCanvasLayoutCategory(self.listPanel, _addonName .. " - " .. L["SUB_LIST"]);
        Settings.RegisterAddOnCategory(self.categoryList);
    end
    if not self.categoryOptions then
        self.categoryOptions = Settings.RegisterCanvasLayoutCategory(self.optionsPanel, _addonName .. " - " .. L["SUB_OPTIONS"]);
        Settings.RegisterAddOnCategory(self.categoryOptions);
    end

    return true;
end

local function CategoryID(category)
    if not category then
        return nil;
    end
    if category.GetID then
        local id = category:GetID();
        if id then
            return id;
        end
    end
    return category.ID;
end

--- Open the settings window on one of our pages.
-- @param which "list", "options", or nil for the keyword list
function _addon:OpenSettings(which)
    if not self:RegisterSettingsCategories() then
        self:PrintError(L["MSG_SETTINGS_UNAVAILABLE"]);
        return;
    end

    local target;
    if which == "options" then
        target = self.categoryOptions;
    elseif which == "list" then
        target = self.categoryList;
    else
        target = self.categoryList or self.categoryParent;
    end

    if not (_G.Settings and _G.Settings.OpenToCategory) then
        return;
    end

    local id = CategoryID(target);
    if id and pcall(_G.Settings.OpenToCategory, id) then
        return;
    end
    pcall(_G.Settings.OpenToCategory, _addonName);
end

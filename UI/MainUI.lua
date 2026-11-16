local _addonName, _addon = ...;
local L = _addon:GetLocalization();
local W = _addon.Widgets;

local ROW_HEIGHT = 27;
local PADDING = 8;
local TITLE_HEIGHT = 42;
local MIN_HEIGHT = 300;
local MAX_HEIGHT = 620;

local IMG_ON = "Interface\\AddOns\\CChatNotifier\\img\\on";
local IMG_OFF = "Interface\\AddOns\\CChatNotifier\\img\\off";
local IMG_TRASH = "Interface\\AddOns\\CChatNotifier\\img\\trash";
local IMG_PLUS = "Interface\\AddOns\\CChatNotifier\\img\\iplus";
local IMG_CLOSE = "Interface\\AddOns\\CChatNotifier\\img\\iclose";
local IMG_BAR = "Interface\\AddOns\\CChatNotifier\\img\\bar";
local IMG_GRABBER = "Interface\\AddOns\\CChatNotifier\\img\\grabber_s";
local IMG_LOGO = "Interface\\AddOns\\CChatNotifier\\img\\logo";
local IMG_LOGO_OFF = "Interface\\AddOns\\CChatNotifier\\img\\logoo";

local frame;
local rows = {};
local offset = 0;
local sortedKeys = {};
local contentMode = "LIST";

----------------------------------------------------------------------------------------------------------------
-- Row rendering
----------------------------------------------------------------------------------------------------------------

local function VisibleRowCount()
    if not frame or not frame.scrollFrame or not frame.emptyText then
        return 0;
    end
    local height = frame.scrollFrame:GetHeight();
    return math.max(1, math.floor(height / ROW_HEIGHT));
end

local function ClampOffset()
    local total = #sortedKeys;
    local maxOffset = math.max(0, total - VisibleRowCount());
    if offset > maxOffset then offset = maxOffset end
    if offset < 0 then offset = 0 end
end

local function RefreshRows()
    ClampOffset();

    local count = VisibleRowCount();
    local total = #sortedKeys;

    for i = 1, count do
        local row = rows[i];
        if not row then
            break;
        end

        local key = sortedKeys[i + offset];
        if key then
            local data = CChatNotifier_data[key];
            local active = (data and data.active) and true or false;

            row.key = key;
            row.text:SetText(key);
            row.toggle:SetIcon(active and IMG_ON or IMG_OFF);

            if active then
                row:SetBackdropColor(0.2, 0.2, 0.2, 0.8);
                row.text:SetTextColor(1, 1, 1, 1);
            else
                row:SetBackdropColor(0.2, 0.2, 0.2, 0.4);
                row.text:SetTextColor(0.5, 0.5, 0.5, 1);
            end
            row:Show();
        else
            row.key = nil;
            row:Hide();
        end
    end

    if total == 0 then
        frame.emptyText:Show();
    else
        frame.emptyText:Hide();
    end
end

local function ScrollBy(delta)
    offset = offset - delta;
    RefreshRows();
end

----------------------------------------------------------------------------------------------------------------
-- Content switching
----------------------------------------------------------------------------------------------------------------

local function ShowContent(mode)
    contentMode = mode;
    frame.addForm:Hide();
    frame.deleteAllForm:Hide();
    frame.scrollFrame:Hide();
    frame.emptyText:Hide();

    if mode == "ADD" then
        frame.addForm:Show();
        frame.addForm.edit:SetFocus();
    elseif mode == "RM" then
        frame.deleteAllForm:Show();
    else
        frame.scrollFrame:Show();
        RefreshRows();
    end
end

----------------------------------------------------------------------------------------------------------------
-- Build
----------------------------------------------------------------------------------------------------------------

local function CreateRow(index)
    local row = CreateFrame("Frame", nil, frame.scrollFrame, "BackdropTemplate");
    row:SetHeight(ROW_HEIGHT);
    row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT);
    row:SetPoint("TOPRIGHT", 0, -(index - 1) * ROW_HEIGHT);
    row:SetBackdrop({ bgFile = IMG_BAR });
    row:SetBackdropColor(0.2, 0.2, 0.2, 0.8);

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
    row.text:SetPoint("LEFT", 10, 0);
    row.text:SetPoint("RIGHT", -70, 0);
    row.text:SetJustifyH("LEFT");

    row.del = W.IconButton(row, IMG_CLOSE, 14);
    row.del:SetPoint("RIGHT", -10, 0);
    W.SetTooltip(row.del, L["UI_TOOLTIP_REMOVE"]);
    row.del:SetScript("OnClick", function(self)
        local key = self:GetParent().key;
        if key then
            _addon:RemoveFromList(key);
        end
    end);

    row.toggle = W.IconButton(row, IMG_ON, 14);
    row.toggle:SetPoint("RIGHT", row.del, "LEFT", -14, 0);
    W.SetTooltip(row.toggle, L["UI_TOOLTIP_ROW_TOGGLE"]);
    row.toggle:SetScript("OnClick", function(self)
        local parent = self:GetParent();
        if parent.key then
            _addon:ToggleEntry(parent.key);
            RefreshRows();
        end
    end);

    rows[index] = row;
    return row;
end

local function EnsureRows()
    local needed = VisibleRowCount();
    for i = 1, needed do
        if not rows[i] then
            CreateRow(i);
        end
    end
end

function _addon:InitMainUI()
    if frame then
        return;
    end

    frame = CreateFrame("Frame", "CChatNotifierMainFrame", UIParent, "BackdropTemplate");
    frame:SetSize(320, 380);
    frame:SetPoint("CENTER");
    frame:SetFrameStrata("DIALOG");
    W.ApplyBackdrop(frame, 0.05, 0.05, 0.06, 0.94, 0.6, 0.5, 0.2);
    frame:SetMovable(true);
    frame:EnableMouse(true);
    frame:SetClampedToScreen(true);
    frame:SetResizable(true);
    -- SetMinResize / SetMaxResize were removed in 10.0; SetResizeBounds carries both.
    W.SetResizeBounds(frame, 280, MIN_HEIGHT, 420, MAX_HEIGHT);
    frame:Hide();

    -- Title bar: whole strip is a drag handle
    local titleBar = CreateFrame("Frame", nil, frame);
    titleBar:SetPoint("TOPLEFT", 6, -6);
    titleBar:SetPoint("TOPRIGHT", -6, -6);
    titleBar:SetHeight(TITLE_HEIGHT - 12);
    titleBar:EnableMouse(true);
    titleBar:SetScript("OnMouseDown", function()
        frame:StartMoving();
    end);
    titleBar:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing();
    end);

    frame.logo = titleBar:CreateTexture(nil, "ARTWORK");
    frame.logo:SetSize(24, 24);
    frame.logo:SetPoint("LEFT", 4, 0);
    frame.logo:SetTexture(IMG_LOGO);

    frame.title = W.Text(titleBar, _addonName, "GameFontNormal");
    frame.title:SetPoint("LEFT", frame.logo, "RIGHT", 6, 0);

    local closeButton = W.IconButton(titleBar, IMG_CLOSE, 16);
    closeButton:SetPoint("RIGHT", -2, 0);
    closeButton:SetScript("OnClick", function()
        frame:Hide();
    end);

    local deleteAllButton = W.IconButton(titleBar, IMG_TRASH, 16);
    deleteAllButton:SetPoint("RIGHT", closeButton, "LEFT", -10, 0);
    W.SetTooltip(deleteAllButton, L["UI_TOOLTIP_DELETE_ALL"]);
    deleteAllButton:SetScript("OnClick", function()
        ShowContent("RM");
    end);

    local addButton = W.IconButton(titleBar, IMG_PLUS, 16);
    addButton:SetPoint("RIGHT", deleteAllButton, "LEFT", -10, 0);
    W.SetTooltip(addButton, L["UI_TOOLTIP_ADD"]);
    addButton:SetScript("OnClick", function()
        _addon:MainUI_ShowAddForm();
    end);

    frame.toggleButton = W.IconButton(titleBar, IMG_ON, 16);
    frame.toggleButton:SetPoint("RIGHT", addButton, "LEFT", -10, 0);
    W.SetTooltip(frame.toggleButton, L["UI_TOOLTIP_TOGGLE"]);
    frame.toggleButton:SetScript("OnClick", function()
        _addon:ToggleAddon();
    end);

    local settingsButton = W.Button(titleBar, L["UI_BTN_SETTINGS"], 42, 18);
    settingsButton:SetPoint("RIGHT", frame.toggleButton, "LEFT", -8, 0);
    W.SetTooltip(settingsButton, L["UI_TOOLTIP_SETTINGS"]);
    settingsButton:SetScript("OnClick", function()
        _addon:OpenOptions();
    end);

    -- Scroll area
    local scrollFrame = CreateFrame("ScrollFrame", nil, frame);
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 6 + PADDING, -(TITLE_HEIGHT + 4));
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(6 + PADDING), 6 + PADDING);
    -- Rows are parented straight to the scroll frame and moved by hand, so the
    -- frame has to clip them itself. The method is only present on newer clients.
    if scrollFrame.SetClipsChildren then
        scrollFrame:SetClipsChildren(true);
    end
    scrollFrame:EnableMouseWheel(true);
    scrollFrame:SetScript("OnMouseWheel", function(_, delta)
        ScrollBy(delta);
    end);
    frame.scrollFrame = scrollFrame;

    frame.emptyText = W.Text(frame, L["MSG_LIST_EMPTY"], "GameFontDisableSmall");
    frame.emptyText:SetPoint("TOP", frame, "TOP", 0, -(TITLE_HEIGHT + 30));
    frame.emptyText:SetWidth(240);
    frame.emptyText:Hide();

    -- Add form
    local addForm = CreateFrame("Frame", nil, frame);
    addForm:SetPoint("TOPLEFT", frame, "TOPLEFT", 6 + PADDING, -(TITLE_HEIGHT + 4));
    addForm:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(6 + PADDING), 6 + PADDING);
    addForm:Hide();

    addForm.title = W.Text(addForm, L["UI_ADDFORM_TITLE"], "GameFontNormal");
    addForm.title:SetPoint("TOPLEFT", 6, -6);

    addForm.hint = W.Text(addForm, L["UI_ADDFORM_NAME"], "GameFontHighlightSmall");
    addForm.hint:SetPoint("TOPLEFT", addForm.title, "BOTTOMLEFT", 0, -10);
    addForm.hint:SetPoint("TOPRIGHT", addForm, "TOPRIGHT", -6, -40);
    addForm.hint:SetJustifyH("LEFT");

    addForm.edit = W.EditBox(addForm, 240, 26);
    addForm.edit:SetPoint("TOPLEFT", addForm.hint, "BOTTOMLEFT", 0, -8);
    addForm.edit:SetPoint("TOPRIGHT", addForm, "TOPRIGHT", -6, -78);

    addForm.ok = W.Button(addForm, L["UI_ADDFORM_ADD_BUTTON"], 120);
    addForm.ok:SetPoint("TOPLEFT", addForm.edit, "BOTTOMLEFT", 0, -12);
    addForm.ok:SetScript("OnClick", function()
        local search = addForm.edit:GetText();
        if W.Trim(search) == "" then
            _addon:PrintError(L["UI_ADDFORM_ERR_NO_INPUT"]);
            return;
        end
        if not _addon:AddToList(search) then
            _addon:PrintError(L["UI_ADDFORM_ERR_EXISTS"]);
            return;
        end
        addForm.edit:SetText("");
        ShowContent("LIST");
    end);

    addForm.back = W.Button(addForm, L["UI_BACK"], 80);
    addForm.back:SetPoint("TOPRIGHT", addForm, "TOPRIGHT", -6, -140);
    addForm.back:SetScript("OnClick", function()
        ShowContent("LIST");
    end);

    frame.addForm = addForm;

    -- Delete-all form
    local deleteAllForm = CreateFrame("Frame", nil, frame);
    deleteAllForm:SetPoint("TOPLEFT", frame, "TOPLEFT", 6 + PADDING, -(TITLE_HEIGHT + 4));
    deleteAllForm:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(6 + PADDING), 6 + PADDING);
    deleteAllForm:Hide();

    deleteAllForm.title = W.Text(deleteAllForm, L["UI_RMALL_TITLE"], "GameFontNormal");
    deleteAllForm.title:SetPoint("TOPLEFT", 6, -6);

    deleteAllForm.desc = W.Text(deleteAllForm, L["UI_RMALL_DESC"], "GameFontHighlight");
    deleteAllForm.desc:SetPoint("TOPLEFT", deleteAllForm.title, "BOTTOMLEFT", 0, -12);
    deleteAllForm.desc:SetWidth(230);
    deleteAllForm.desc:SetJustifyH("LEFT");

    deleteAllForm.ok = W.Button(deleteAllForm, L["UI_RMALL_REMOVE"], 120);
    deleteAllForm.ok:SetPoint("TOPLEFT", deleteAllForm.desc, "BOTTOMLEFT", 0, -14);
    deleteAllForm.ok:SetScript("OnClick", function()
        _addon:ClearList();
        ShowContent("LIST");
    end);

    deleteAllForm.back = W.Button(deleteAllForm, L["UI_CANCEL"], 80);
    deleteAllForm.back:SetPoint("LEFT", deleteAllForm.ok, "RIGHT", 10, 0);
    deleteAllForm.back:SetScript("OnClick", function()
        ShowContent("LIST");
    end);

    frame.deleteAllForm = deleteAllForm;

    -- Resize grip
    local grip = CreateFrame("Button", nil, frame);
    grip:SetSize(16, 16);
    grip:SetPoint("BOTTOMRIGHT", -2, 2);
    grip:SetNormalTexture(IMG_GRABBER);
    grip:SetScript("OnMouseDown", function()
        frame:StartSizing("BOTTOMRIGHT");
    end);
    grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing();
        EnsureRows();
        RefreshRows();
    end);

    frame:SetScript("OnSizeChanged", function()
        EnsureRows();
        RefreshRows();
    end);

    EnsureRows();
end

----------------------------------------------------------------------------------------------------------------
-- Public API used by main.lua
----------------------------------------------------------------------------------------------------------------

--- Rebuild the visible list from saved variables.
function _addon:MainUI_UpdateList()
    if not frame then
        return;
    end

    local keys = {};
    for key in pairs(CChatNotifier_data) do
        table.insert(keys, key);
    end
    table.sort(keys);
    sortedKeys = keys;

    -- Keep the scroll position sane when entries disappear.
    ClampOffset();
    EnsureRows();
    RefreshRows();
end

--- Reflect the global on/off state in the window.
function _addon:MainUI_RefreshToggle()
    if not frame then
        return;
    end

    local active = CChatNotifier_settings.isActive;
    frame.toggleButton:SetIcon(active and IMG_ON or IMG_OFF);
    frame.logo:SetTexture(active and IMG_LOGO or IMG_LOGO_OFF);
    if active then
        frame.title:SetTextColor(1, 0.82, 0, 1);
    else
        frame.title:SetTextColor(1, 0, 0, 1);
    end
end

--- Show the add form, optionally prefilled.
function _addon:MainUI_ShowAddForm(search)
    if not frame then
        return;
    end

    frame:Show();
    frame.addForm.edit:SetText(search or "");
    frame.addForm.edit:SetCursorPosition(0);
    ShowContent("ADD");
    if not search then
        frame.addForm.edit:SetFocus();
    end
end

--- Open the list window.
function _addon:MainUI_OpenList()
    if not frame then
        return;
    end

    frame:Show();
    _addon:MainUI_RefreshToggle();
    _addon:MainUI_UpdateList();
    ShowContent("LIST");
end

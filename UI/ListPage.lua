local _addonName, _addon = ...;
local L = _addon:GetLocalization();
local W = _addon.Widgets;

-- The keyword list used to be its own floating window. It is now a canvas page
-- inside the game's Settings frame, one level below the addon category, so there
-- is only ever one place to look for anything this addon offers.

local ROW_HEIGHT = 26;
local ARM_SECONDS = 5;

local IMG_ON = "Interface\\AddOns\\CChatNotifier\\img\\on";
local IMG_OFF = "Interface\\AddOns\\CChatNotifier\\img\\off";
local IMG_CLOSE = "Interface\\AddOns\\CChatNotifier\\img\\iclose";
local IMG_BAR = "Interface\\AddOns\\CChatNotifier\\img\\bar";

local page, scroll, content;
local rows = {};
local sortedKeys = {};
local clearArmed = false;
local armToken = 0;

----------------------------------------------------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------------------------------------------------

local function EnsureRow(index)
    local row = rows[index];
    if row then
        return row;
    end

    row = CreateFrame("Frame", nil, content, "BackdropTemplate");
    row:SetHeight(ROW_HEIGHT - 2);
    row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(index - 1) * ROW_HEIGHT);
    row:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -(index - 1) * ROW_HEIGHT);
    row:SetBackdrop({ bgFile = IMG_BAR });
    row:SetBackdropColor(0.2, 0.2, 0.2, 0.8);

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
    row.text:SetPoint("LEFT", 10, 0);
    row.text:SetPoint("RIGHT", -66, 0);
    row.text:SetJustifyH("LEFT");

    row.del = W.IconButton(row, IMG_CLOSE, 14);
    row.del:SetPoint("RIGHT", -10, 0);
    W.SetTooltip(row.del, L["UI_TOOLTIP_REMOVE"]);
    row.del:SetScript("OnClick", function(self)
        local parent = self:GetParent();
        if parent.key then
            _addon:RemoveFromList(parent.key);
        end
    end);

    row.toggle = W.IconButton(row, IMG_ON, 14);
    row.toggle:SetPoint("RIGHT", row.del, "LEFT", -14, 0);
    W.SetTooltip(row.toggle, L["UI_TOOLTIP_ROW_TOGGLE"]);
    row.toggle:SetScript("OnClick", function(self)
        local parent = self:GetParent();
        if parent.key then
            _addon:ToggleEntry(parent.key);
            _addon:RefreshListPage();
        end
    end);

    rows[index] = row;
    return row;
end

--- Rebuild the visible list from the saved variables.
function _addon:RefreshListPage()
    if not page then
        return;
    end

    local keys = {};
    for key in pairs(CChatNotifier_data or {}) do
        table.insert(keys, key);
    end
    table.sort(keys);
    sortedKeys = keys;

    local total = #sortedKeys;
    content:SetHeight(math.max(total * ROW_HEIGHT, 40));

    for index = total + 1, #rows do
        rows[index].key = nil;
        rows[index]:Hide();
    end

    for index = 1, total do
        local key = sortedKeys[index];
        local row = EnsureRow(index);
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
    end

    if total == 0 then
        page.emptyText:Show();
    else
        page.emptyText:Hide();
    end
    page.countText:SetText(string.format(L["LIST_COUNT"], total));
end

----------------------------------------------------------------------------------------------------------------
-- Build
----------------------------------------------------------------------------------------------------------------

--- Build the keyword list page. The returned frame is what gets registered as a
-- Settings subcategory; nothing here creates a window of its own.
function _addon:BuildListPage()
    if page then
        return page;
    end

    page = CreateFrame("Frame", "CChatNotifierListPanel", UIParent);
    page:SetSize(600, 520);
    self.listPanel = page;

    local y = -8;

    local heading = W.Heading(page, L["LIST_HEAD"]);
    heading:SetPoint("TOPLEFT", page, "TOPLEFT", 10, y);
    y = y - 28;

    -- Width before text: a font string only wraps once its width is known.
    local desc = W.Text(page, nil, "GameFontHighlightSmall");
    desc:SetPoint("TOPLEFT", page, "TOPLEFT", 12, y);
    desc:SetWidth(560);
    desc:SetJustifyH("LEFT");
    desc:SetText(L["LIST_DESC"]);
    y = y - math.max(desc:GetStringHeight() or 0, 28) - 10;

    local edit = W.EditBox(page, 300, 24);
    edit:SetPoint("TOPLEFT", page, "TOPLEFT", 12, y);
    page.addEdit = edit;

    local addButton = W.Button(page, L["UI_ADDFORM_ADD_BUTTON"], 70, 24);
    addButton:SetPoint("LEFT", edit, "RIGHT", 8, 0);

    local clearButton = W.Button(page, L["LIST_CLEAR_ALL"], 150, 24);
    clearButton:SetPoint("LEFT", addButton, "RIGHT", 8, 0);

    local function DisarmClear()
        clearArmed = false;
        armToken = armToken + 1;
        clearButton:SetText(L["LIST_CLEAR_ALL"]);
        clearButton.text:SetTextColor(1, 1, 1, 1);
    end

    -- Two-step delete: the first click only arms the button, so a stray click on
    -- a settings page cannot wipe a long list.
    clearButton:SetScript("OnClick", function()
        if not clearArmed then
            clearArmed = true;
            armToken = armToken + 1;
            local token = armToken;
            clearButton:SetText(L["LIST_CLEAR_CONFIRM"]);
            clearButton.text:SetTextColor(1, 0.3, 0.3, 1);
            if C_Timer and C_Timer.After then
                C_Timer.After(ARM_SECONDS, function()
                    if token == armToken then
                        DisarmClear();
                    end
                end);
            end
            return;
        end
        DisarmClear();
        _addon:ClearList();
    end);

    local function AddCurrent()
        local search = edit:GetText();
        if W.Trim(search) == "" then
            _addon:PrintError(L["UI_ADDFORM_ERR_NO_INPUT"]);
            return;
        end
        if not _addon:AddToList(search) then
            _addon:PrintError(L["UI_ADDFORM_ERR_EXISTS"]);
            return;
        end
        edit:SetText("");
        edit:SetFocus();
    end

    addButton:SetScript("OnClick", AddCurrent);
    edit:SetScript("OnEnterPressed", function(self)
        AddCurrent();
        self:SetFocus();
    end);

    y = y - 24 - 12;

    scroll = CreateFrame("ScrollFrame", nil, page);
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", 12, y);
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -14, 24);
    scroll:EnableMouseWheel(true);
    page.scroll = scroll;

    content = CreateFrame("Frame", nil, scroll);
    content:SetWidth(560);
    scroll:SetScrollChild(content);
    page.scrollContent = content;

    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange() or 0;
        local value = (self:GetVerticalScroll() or 0) - delta * (ROW_HEIGHT * 2);
        if value < 0 then
            value = 0;
        elseif value > range then
            value = range;
        end
        self:SetVerticalScroll(value);
    end);

    scroll:SetScript("OnSizeChanged", function(self, width)
        content:SetWidth(math.max(width, 100));
    end);

    -- A font string has no frame level of its own: its position in the draw order
    -- comes from the frame it belongs to plus its draw layer. It is only shown
    -- while the list is empty, and then no row frame exists to cover it.
    page.emptyText = W.Text(page, L["MSG_LIST_EMPTY"], "GameFontDisableSmall");
    page.emptyText:SetPoint("CENTER", scroll, "CENTER", 0, 0);
    page.emptyText:SetWidth(400);
    page.emptyText:SetJustifyH("CENTER");
    page.emptyText:Hide();

    page.countText = W.Text(page, "", "GameFontHighlightSmall");
    page.countText:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 14, 6);

    self:RefreshListPage();
    return page;
end

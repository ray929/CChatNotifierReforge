local _addonName, _addon = ...;

-- Deliberately built from plain frames and textures: no ButtonFrameTemplate,
-- no OptionsButtonTemplate, no UIDropDownMenu, no FauxScrollFrame. Those moved or
-- changed shape between client generations, and both of our targets (retail 12.1.7
-- and Forever 1.60.1) are easier to support with things that never changed:
-- CreateFrame, backdrops, fonts, SetColorTexture.

local W = {};
_addon.Widgets = W;

local WHITE8X8 = "Interface\\Buttons\\WHITE8X8";
local TOOLTIP_BORDER = "Interface\\Tooltips\\UI-Tooltip-Border";

--- Standard dark panel look used by every widget and window in the addon.
function W.ApplyBackdrop(frame, r, g, b, a, br, bg, bb)
    frame:SetBackdrop({
        bgFile = WHITE8X8,
        edgeFile = TOOLTIP_BORDER,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    });
    frame:SetBackdropColor(r or 0.05, g or 0.05, b or 0.06, a or 0.9);
    frame:SetBackdropBorderColor(br or 0.35, bg or 0.35, bb or 0.35, 1);
end

function W.Text(parent, text, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight");
    if text then
        fs:SetText(text);
    end
    return fs;
end

function W.Heading(parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge");
    fs:SetText(text);
    fs:SetTextColor(1, 0.82, 0);
    return fs;
end

function W.SetTooltip(frame, text)
    if not text then
        return;
    end

    -- Chain instead of replace: widgets install their own hover scripts (border
    -- highlight), and dropping those would make a tooltipped widget go dead on
    -- mouse-over.
    local previousEnter = frame:GetScript("OnEnter");
    local previousLeave = frame:GetScript("OnLeave");

    frame:SetScript("OnEnter", function(self)
        if previousEnter then
            previousEnter(self);
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
        GameTooltip:SetText(text, 1, 1, 1, 1, true);
        GameTooltip:Show();
    end);
    frame:SetScript("OnLeave", function(self)
        if previousLeave then
            previousLeave(self);
        end
        GameTooltip:Hide();
    end);
end

function W.Button(parent, text, width, height)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate");
    button:SetSize(width or 90, height or 22);
    W.ApplyBackdrop(button, 0.1, 0.1, 0.1, 0.9, 0.35, 0.35, 0.35);

    button.text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    button.text:SetPoint("CENTER", 0, 0);
    button.text:SetText(text or "");

    -- Border highlight only: tooltips are attached from outside with W.SetTooltip,
    -- which installs its own OnEnter.
    button:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(1, 0.82, 0, 1);
    end);
    button:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.35, 0.35, 0.35, 1);
    end);
    button:SetScript("OnMouseDown", function(self)
        self.text:SetPoint("CENTER", 1, -1);
    end);
    button:SetScript("OnMouseUp", function(self)
        self.text:SetPoint("CENTER", 0, 0);
    end);

    function button:SetText(value)
        self.text:SetText(value or "");
    end

    return button;
end

--- Small icon button using one of the addon's own textures.
function W.IconButton(parent, texture, size)
    local button = CreateFrame("Button", nil, parent);
    button:SetSize(size or 18, size or 18);

    button.icon = button:CreateTexture(nil, "ARTWORK");
    button.icon:SetAllPoints();
    button.icon:SetTexture(texture);

    button.highlight = button:CreateTexture(nil, "HIGHLIGHT");
    button.highlight:SetAllPoints();
    button.highlight:SetColorTexture(1, 1, 1, 0.15);

    function button:SetIcon(value)
        self.icon:SetTexture(value);
    end

    return button;
end

--- Checkbox built on the client's own check button art.
--
-- The hand drawn square was 16 px of clickable area with the label outside the
-- hit rect, so it was easy to miss. UICheckButtonTemplate brings the texture,
-- the pushed/checked states and the hover highlight from the client (the same
-- one Syndicator, Auctionator and BugSack use), and the hit rect is widened over
-- the label so clicking the text toggles the box as well.
function W.Checkbox(parent, label)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate");
    box:SetSize(26, 26);

    -- The template ships its label as $parentText, reachable as .Text. Fall back
    -- to our own FontString if a client ever drops it, so a missing template
    -- field degrades to a plain label instead of an error.
    box.label = box.Text;
    if not box.label then
        box.label = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
        box.label:SetPoint("LEFT", box, "RIGHT", 4, 0);
    end
    box.label:SetFontObject("GameFontHighlight");
    box.label:SetTextColor(1, 1, 1, 1);
    box.label:SetText(label or "");

    -- Negative right inset grows the clickable rect outwards over the label.
    box:SetHitRectInsets(0, -math.ceil(box.label:GetStringWidth()) - 10, 0, 0);

    -- A CheckButton flips its own state on click and the template redraws its
    -- textures, so this only exists to keep the call sites unchanged.
    function box:Refresh()
    end

    return box;
end

function W.EditBox(parent, width, height, multiline)
    local edit = CreateFrame("EditBox", nil, parent, "BackdropTemplate");
    edit:SetSize(width or 120, height or 22);
    edit:SetAutoFocus(false);
    edit:SetFontObject("ChatFontNormal");
    edit:SetTextColor(1, 1, 1, 1);
    edit:SetTextInsets(6, 6, 3, 3);
    edit:SetJustifyH("LEFT");
    edit:SetJustifyV("MIDDLE");
    W.ApplyBackdrop(edit, 0, 0, 0, 0.85, 0.3, 0.3, 0.3);

    if multiline then
        edit:SetMultiLine(true);
        edit:SetMaxLetters(1024);
        edit:SetScript("OnEscapePressed", function(self)
            self:ClearFocus();
        end);
    else
        edit:SetMaxLetters(200);
        edit:SetScript("OnEnterPressed", function(self)
            self:ClearFocus();
        end);
        edit:SetScript("OnEscapePressed", function(self)
            self:ClearFocus();
        end);
    end

    edit:SetScript("OnEditFocusGained", function(self)
        self:SetBackdropBorderColor(1, 0.82, 0, 1);
        self:HighlightText();
    end);
    edit:SetScript("OnEditFocusLost", function(self)
        self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1);
        self:HighlightText(0, 0);
    end);

    return edit;
end

----------------------------------------------------------------------------------------------------------------
-- Picker: a button that opens a small list. Replaces every dropdown the old
-- settings panel used, because UIDropDownMenu is not something we can rely on.
----------------------------------------------------------------------------------------------------------------

local popup;
local POPUP_ROW_HEIGHT = 20;

local function HidePopup()
    if popup then
        popup:Hide();
    end
end

local function EnsurePopup()
    if popup then
        return popup;
    end

    popup = CreateFrame("Frame", "CChatNotifierPickerPopup", UIParent, "BackdropTemplate");
    popup:SetFrameStrata("FULLSCREEN_DIALOG");
    popup:SetClampedToScreen(true);
    popup:EnableMouse(true);
    W.ApplyBackdrop(popup, 0.02, 0.02, 0.03, 0.98, 0.6, 0.5, 0.2);
    popup.rows = {};
    popup:Hide();

    popup.catcher = CreateFrame("Frame", nil, UIParent);
    popup.catcher:SetAllPoints(UIParent);
    popup.catcher:SetFrameStrata("FULLSCREEN");
    popup.catcher:EnableMouse(true);
    popup.catcher:Hide();
    popup.catcher:SetScript("OnMouseDown", HidePopup);

    popup:SetScript("OnHide", function(self)
        if self.catcher then
            self.catcher:Hide();
        end
    end);

    return popup;
end

local function GetPopupRow(menu, index)
    local row = menu.rows[index];
    if row then
        return row;
    end

    row = CreateFrame("Button", nil, menu);
    row:SetHeight(POPUP_ROW_HEIGHT);
    row:SetPoint("TOPLEFT", 4, -4 - (index - 1) * POPUP_ROW_HEIGHT);
    row:SetPoint("TOPRIGHT", -4, -4 - (index - 1) * POPUP_ROW_HEIGHT);

    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    row.text:SetPoint("LEFT", 6, 0);
    row.text:SetPoint("RIGHT", -6, 0);
    row.text:SetJustifyH("LEFT");

    row.highlight = row:CreateTexture(nil, "HIGHLIGHT");
    row.highlight:SetAllPoints();
    row.highlight:SetColorTexture(1, 1, 1, 0.12);

    menu.rows[index] = row;
    return row;
end

local function OpenPopup(picker)
    local menu = EnsurePopup();
    local options = picker.getOptions and picker.getOptions() or {};
    local current = picker:GetValue();

    local count = 0;
    for _, option in ipairs(options) do
        count = count + 1;
        local row = GetPopupRow(menu, count);
        row.text:SetText(option.text or tostring(option.value));
        if option.value == current then
            row.text:SetTextColor(1, 0.82, 0);
        else
            row.text:SetTextColor(1, 1, 1);
        end
        row:SetScript("OnClick", function()
            picker:SetValue(option.value);
            HidePopup();
            if picker.onSelect then
                picker.onSelect(option.value);
            end
        end);
        row:Show();
    end

    for i = count + 1, #menu.rows do
        menu.rows[i]:Hide();
    end

    menu:SetSize(picker:GetWidth(), math.max(count, 1) * POPUP_ROW_HEIGHT + 8);
    menu:ClearAllPoints();
    menu:SetPoint("TOPLEFT", picker, "BOTTOMLEFT", 0, -2);
    menu:Show();
    menu.catcher:Show();
end

--- Create a labelled picker.
-- @param parent Parent frame
-- @param labelText Text shown left of the button
-- @param width Width of the button part
-- @param labelWidth When given, the label occupies a fixed column of that width
--        and is left aligned, so a stack of pickers lines up into a table instead
--        of a ragged right-aligned edge. Without it the label hugs the button.
function W.Picker(parent, labelText, width, labelWidth)
    local picker = CreateFrame("Button", nil, parent, "BackdropTemplate");
    picker:SetSize(width or 140, 22);

    picker.label = picker:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
    picker.label:SetText(labelText or "");
    if labelWidth and labelWidth > 0 then
        picker.label:SetPoint("LEFT", picker, "LEFT", -labelWidth, 0);
        picker.label:SetWidth(labelWidth - 6);
        picker.label:SetJustifyH("LEFT");
    else
        picker.label:SetPoint("RIGHT", picker, "LEFT", -6, 0);
        picker.label:SetJustifyH("RIGHT");
    end

    picker.valueText = picker:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    picker.valueText:SetPoint("LEFT", 8, 0);
    picker.valueText:SetPoint("RIGHT", -18, 0);
    picker.valueText:SetJustifyH("LEFT");

    picker.arrow = picker:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    picker.arrow:SetPoint("RIGHT", -6, 0);
    picker.arrow:SetText("v");

    W.ApplyBackdrop(picker, 0.1, 0.1, 0.1, 0.9, 0.35, 0.35, 0.35);

    local function UpdateText()
        local options = picker.getOptions and picker.getOptions() or {};
        local current = picker.value;
        for _, option in ipairs(options) do
            if option.value == current then
                picker.valueText:SetText(option.text or tostring(option.value));
                return;
            end
        end
        picker.valueText:SetText(tostring(current or ""));
    end

    function picker:SetOptions(fn)
        self.getOptions = fn;
        UpdateText();
    end

    function picker:SetValue(value)
        self.value = value;
        UpdateText();
    end

    function picker:GetValue()
        return self.value;
    end

    function picker:SetOnSelect(fn)
        self.onSelect = fn;
    end

    --- Redraw the current value from the current option list. Needed where the
    -- list depends on client state that is not ready while addons load.
    function picker:Refresh()
        UpdateText();
    end

    picker:SetScript("OnClick", function(self)
        if popup and popup:IsShown() and popup.owner == self then
            HidePopup();
            return;
        end
        EnsurePopup().owner = self;
        OpenPopup(self);
    end);
    picker:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(1, 0.82, 0, 1);
    end);
    picker:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.35, 0.35, 0.35, 1);
    end);

    return picker;
end

----------------------------------------------------------------------------------------------------------------
-- Small helpers
----------------------------------------------------------------------------------------------------------------

function W.Trim(value)
    return (tostring(value or ""):gsub("^%s*(.-)%s*$", "%1"));
end

local _addonName, _addon = ...;
local L = _addon:GetLocalization();

local IMG_ON = "Interface\\AddOns\\CChatNotifier\\img\\logo";
local IMG_OFF = "Interface\\AddOns\\CChatNotifier\\img\\logoo";

local minimapButton;

local atan2 = math.atan2 or function(y, x)
    return math.atan(y, x);
end

local function SnapToMinimap(x, y)
    local distance = (Minimap:GetWidth() / 2) + (minimapButton:GetWidth() / 2) - 5;
    local centerX, centerY = Minimap:GetCenter();
    local angle = atan2(y - centerY, x - centerX);

    minimapButton:ClearAllPoints();
    minimapButton:SetPoint("CENTER", Minimap, "CENTER",
        math.cos(angle) * distance, math.sin(angle) * distance);
end

local function FollowCursor()
    local scale = UIParent:GetEffectiveScale();
    local cursorX, cursorY = GetCursorPosition();
    SnapToMinimap(cursorX / scale, cursorY / scale);
end

--- Snap the button onto the minimap border from its current position.
function _addon:MinimapButtonSnap()
    if not minimapButton then
        return;
    end
    local x, y = minimapButton:GetCenter();
    if x and y then
        SnapToMinimap(x, y);
    end
end

--- Sync the button with the current settings.
function _addon:MinimapButtonUpdate()
    if not minimapButton then
        return;
    end

    local active = CChatNotifier_settings.isActive;
    minimapButton.icon:SetTexture(active and IMG_ON or IMG_OFF);

    if CChatNotifier_settings.showMinimapButton then
        minimapButton:Show();
    else
        minimapButton:Hide();
    end
end

function _addon:InitMinimapButton()
    if minimapButton then
        return;
    end

    local button = CreateFrame("Button", "CChatNotifierMinimapButton", Minimap);
    minimapButton = button;

    button:SetSize(31, 31);
    button:SetFrameStrata("MEDIUM");
    button:SetFrameLevel(8);
    button:SetClampedToScreen(true);
    button:SetMovable(true);
    button:EnableMouse(true);
    button:RegisterForDrag("LeftButton");
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp");
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight");

    button.background = button:CreateTexture(nil, "BACKGROUND");
    button.background:SetSize(53, 53);
    button.background:SetPoint("TOPLEFT");
    button.background:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder");

    button.icon = button:CreateTexture(nil, "BACKGROUND");
    button.icon:SetSize(20, 20);
    button.icon:SetPoint("CENTER", 0, 1);
    button.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95);
    button.icon:SetTexture(IMG_ON);

    button:SetScript("OnClick", function()
        _addon:OpenSettings("list");
    end);

    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT");
        GameTooltip:SetText(L["UI_MMB_OPEN"]);
        GameTooltip:Show();
    end);
    button:SetScript("OnLeave", function()
        GameTooltip:Hide();
    end);

    button:SetScript("OnDragStart", function(self)
        if CChatNotifier_settings.snapToMinimap then
            self:SetScript("OnUpdate", FollowCursor);
        end
        self:StartMoving();
    end);

    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil);
        self:StopMovingOrSizing();
        if CChatNotifier_settings.snapToMinimap then
            _addon:MinimapButtonSnap();
        end
    end);

    -- Park it near the minimap; snapping happens once the frame has a real center
    -- (dragging, or the first /ccn).
    button:SetPoint("CENTER", Minimap, "CENTER", -80, 60);
    _addon:MinimapButtonUpdate();
end

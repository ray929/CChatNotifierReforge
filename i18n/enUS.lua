local _addonName, _addon = ...;
local L = _addon:AddLocalization("enUS");

L["FIRST_START_MSG"] = "|cFF00FF00" .. _addonName .. "|r|cFFffb178: use /ccn or the minimap button to open the list. Settings live under Interface > AddOns.";

L["CHAT_NOTIFY_FORMAT"] = "<<ccaaaa>>[{T}] Found <00ff00>{K}<>! [{S}]<ff66ff>[{P}]<>: <ffffaa>{MS}<00ff00>{MF}<ffffaa>{ME}";
L["ERR_NOTIFY_FORMAT_MISSING"] = "No notification format set. Open the settings and reset it to default.";

L["SOUND_NO_SOUND"] = "- No sound -";
L["SOUND_TELL"] = "Whisper";
L["SOUND_FOGHORN"] = "Fog horn";
L["SOUND_DWARF"] = "Dwarf scream";
L["SOUND_ARROW_HIT"] = "Arrow hit";
L["SOUND_ARROW_HIT2"] = "Arrow hit 2";
L["SOUND_AXE_CRIT"] = "Axe crit";

L["SETTINGS_HEAD_GENERAL"] = "General";
L["SETTINGS_LANGUAGE"] = "Language:";
L["SETTINGS_LANGUAGE_TT"] = "Language of the addon interface. Changing it needs a UI reload.";
L["LANG_AUTO"] = "Follow game (%s)";
L["SETTINGS_ACTIVE"] = "Monitoring enabled";
L["SETTINGS_ACTIVE_TT"] = "Turn keyword monitoring on or off.";
L["SETTINGS_CHATFRAME"] = "Notification chat frame:";
L["SETTINGS_CHATFRAME_TT"] = "Chat frame (tab) the notifications are printed into.";
L["SETTINGS_SOUNDID"] = "Notification sound:";
L["SETTINGS_SOUNDID_TT"] = "Sound played when a keyword was found.";
L["SETTINGS_ANTISPAM"] = "Anti-spam window (seconds):";
L["SETTINGS_ANTISPAM_TT"] = "The same player triggers at most one notification within this window. 0 disables it.";
L["SETTINGS_MINIMAP"] = "Show minimap button";
L["SETTINGS_MINIMAP_TT"] = "Show the button that opens the list. /ccn does the same.";
L["SETTINGS_SNAP_MINIMAP"] = "Snap button to minimap";
L["SETTINGS_SNAP_MINIMAP_TT"] = "Keep the minimap button on the minimap border while dragging.";

L["SETTINGS_HEAD_SEARCH"] = "Search syntax";
L["SETTINGS_SEARCH_DESC"] =
[[One line is one search. Inside a line:

|cFF00FFFFaaa|r           notify when the message contains "aaa"
|cFF00FFFFaaa&bbb|r       notify when it contains both
|cFF00FFFFaaa+bbb|r       same as above
|cFF00FFFFaaa-bbb|r       contains "aaa" but not "bbb"
|cFF00FFFF-aaa|r          a line with only exclusions blocks "aaa" for the whole addon
|cFF00FFFFaaa,bbb|r       two alternatives, either one triggers

Matching ignores case and is a plain text match, not a pattern.]];

L["SETTINGS_HEAD_FORMAT"] = "Notification format";
L["SETTINGS_FORMAT_DESC"] =
[[The notification line is built from a custom format.

|cFFFFFF00Colors:
|cFF00FFFF<RRGGBB>|r color the following text, RRGGBB is a hex color
|cFF00FFFF<<RRGGBB>>|r set the default color, white when absent
|cFF00FFFF<>|r return to the default color

|cFFFFFF00Placeholders:
|cFF00FFFF{K}|r the keyword that matched
|cFF00FFFF{S}|r the source, a channel name or "vicinity"
|cFF00FFFF{P}|r clickable player link of the sender
|cFF00FFFF{MS}|r everything before the match
|cFF00FFFF{MF}|r the matched part
|cFF00FFFF{ME}|r everything after the match
|cFF00FFFF{T}|r server time as hh:mm]];
L["SETTINGS_FORMAT_RESET"] = "Reset format to default";
L["SETTINGS_TEST_CHAT"] = "Test notification";

L["VICINITY"] = "vicinity";

L["UI_ADDFORM_TITLE"] = "New search";
L["UI_ADDFORM_NAME"] = "Enter keyword(s). Comma separates alternatives, & requires all, - excludes:";
L["UI_ADDFORM_ADD_BUTTON"] = "Add";
L["UI_BACK"] = "Back";
L["UI_ADDFORM_ERR_NO_INPUT"] = "The keyword field is empty.";
L["UI_ADDFORM_ERR_EXISTS"] = "This search already exists.";

L["UI_RMALL_TITLE"] = "Delete everything";
L["UI_RMALL_DESC"] = "Delete all entries from the list?";
L["UI_RMALL_REMOVE"] = "Delete";
L["UI_CANCEL"] = "Cancel";

L["UI_MMB_OPEN"] = "Open " .. _addonName;
L["UI_TOOLTIP_ADD"] = "Add a search";
L["UI_TOOLTIP_DELETE_ALL"] = "Delete all searches";
L["UI_TOOLTIP_TOGGLE"] = "Enable or disable monitoring";
L["UI_TOOLTIP_SETTINGS"] = "Open settings";
L["UI_BTN_SETTINGS"] = "Setup";
L["UI_TOOLTIP_REMOVE"] = "Remove this search";
L["UI_TOOLTIP_ROW_TOGGLE"] = "Enable or disable this search";

L["MSG_ENTRY_ADDED"] = "Added: %s";
L["MSG_RELOAD_REQUIRED"] = "Language changed. Type /reload to apply it.";
L["MSG_LIST_EMPTY"] = "No searches yet, use the plus button.";
L["MSG_HELP"] = "/ccn opens the list, /ccn config opens the settings.";
L["MSG_HEADER"] = "|cFF00FF00" .. _addonName .. "|r";

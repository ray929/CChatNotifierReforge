local _addonName, _addon = ...;
local L = _addon:AddLocalization("enUS");

L["FIRST_START_MSG"] = "|cFF00FF00" .. _addonName .. "|r|cFFffb178: use /ccn or the minimap button to open the list. Settings live under Interface > AddOns.";

L["CHAT_NOTIFY_FORMAT"] = "<<ccaaaa>>[{T}] Found <00ff00>{K}<>! [{S}]<ff66ff>[{P}]<>: <ffffaa>{MS}<00ff00>{MF}<ffffaa>{ME}";
L["ERR_NOTIFY_FORMAT_MISSING"] = "No notification format set. Open the settings and reset it to default.";

L["SOUND_NO_SOUND"] = "- No sound -";
L["SOUND_TELL"] = "Whisper";
L["SOUND_INVITE"] = "Group invite";
L["SOUND_RAID"] = "Raid warning";
L["SOUND_READY"] = "Ready check";
L["SOUND_QUEST"] = "Quest complete";

L["SETTINGS_HEAD_GENERAL"] = "General";
L["SETTINGS_LANGUAGE"] = "Language:";
L["SETTINGS_LANGUAGE_TT"] = "Language of the addon interface. Changing it needs a UI reload.";
L["LANG_AUTO"] = "Follow game (%s)";
L["SETTINGS_ACTIVE"] = "Monitoring enabled";
L["SETTINGS_ACTIVE_TT"] = "Turn keyword monitoring on or off.";
L["SETTINGS_CHATFRAME"] = "Notification chat frame:";
L["SETTINGS_CHATFRAME_TT"] = "Chat frame (tab) the notifications are printed into.";
L["CHATFRAME_FMT"] = "Chat %d";
L["SETTINGS_SOUNDID"] = "Notification sound:";
L["SETTINGS_SOUNDID_TT"] = "Sound played when a keyword was found.";
L["SETTINGS_ANTISPAM"] = "Anti-spam window:";
L["SETTINGS_ANTISPAM_TT"] = "The same player triggers at most one notification within this window. Pick \"Off\" to disable it.";
L["ANTISPAM_OFF"] = "Off";
L["ANTISPAM_SECONDS"] = "%d sec";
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

L["SUB_LIST"] = "Keyword list";
L["SUB_OPTIONS"] = "Options";

L["OVERVIEW_VERSION"] = "Version %s";
L["OVERVIEW_DESC"] = "Watches say, yell and the custom channels you joined. When a message matches one of your searches it is printed into the chat frame you picked, optionally with a sound.";
L["OVERVIEW_STATUS_ON"] = "Monitoring: enabled";
L["OVERVIEW_STATUS_OFF"] = "Monitoring: disabled";
L["OVERVIEW_HINT"] = "This category has two pages below it in the left column: one holds the searches, the other the options. /ccn opens the searches, /ccn config opens the options.";

L["LIST_HEAD"] = "Keyword list";
L["LIST_DESC"] = "One line is one search. A comma separates alternatives, & requires every term, - excludes a term. The full syntax is on the Options page.";
L["LIST_CLEAR_ALL"] = "Delete all";
L["LIST_CLEAR_CONFIRM"] = "Click again to confirm";
L["LIST_COUNT"] = "%d search(es)";

L["UI_ADDFORM_ADD_BUTTON"] = "Add";
L["UI_ADDFORM_ERR_NO_INPUT"] = "The keyword field is empty.";
L["UI_ADDFORM_ERR_EXISTS"] = "This search already exists.";
L["UI_TOOLTIP_REMOVE"] = "Remove this search";
L["UI_TOOLTIP_ROW_TOGGLE"] = "Enable or disable this search";

L["UI_MMB_OPEN"] = "Open " .. _addonName;

L["MSG_ENTRY_ADDED"] = "Added: %s";
L["MSG_RELOAD_REQUIRED"] = "Language changed. Type /reload to apply it.";
L["MSG_RELOAD_PROMPT"] = "The addon language was changed. Reload the UI now to apply it?|n|nChoose \"Later\" to keep playing; the new language is used from the next login.";
L["BTN_RELOAD"] = "Reload UI";
L["BTN_LATER"] = "Later";
L["MSG_LIST_EMPTY"] = "No searches yet. Type one above and press Add.";
L["MSG_HELP"] = "/ccn opens the keyword list, /ccn config opens the options.";
L["MSG_SETTINGS_UNAVAILABLE"] = "The game settings panel is not ready yet. Try again once the UI has loaded.";
L["MSG_HEADER"] = "|cFF00FF00" .. _addonName .. "|r";

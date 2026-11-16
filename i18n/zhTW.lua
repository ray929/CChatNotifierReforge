local _addonName, _addon = ...;
local L = _addon:AddLocalization("zhTW");

L["FIRST_START_MSG"] = "|cFF00FF00" .. _addonName .. "|r|cFFffb178：用 /ccn 或小地圖按鈕開啟清單，設定位於「介面 → 插件」。";

L["CHAT_NOTIFY_FORMAT"] = "<<ccaaaa>>[{T}] 找到 <00ff00>{K}<>！[{S}]<ff66ff>[{P}]<>：<ffffaa>{MS}<00ff00>{MF}<ffffaa>{ME}";
L["ERR_NOTIFY_FORMAT_MISSING"] = "通知格式是空的。請到設定裡還原預設格式。";

L["SOUND_NO_SOUND"] = "- 無音效 -";
L["SOUND_TELL"] = "密語提示音";
L["SOUND_INVITE"] = "組隊邀請";
L["SOUND_RAID"] = "團隊警告";
L["SOUND_READY"] = "準備確認";
L["SOUND_QUEST"] = "任務完成";

L["SETTINGS_HEAD_GENERAL"] = "一般";
L["SETTINGS_LANGUAGE"] = "語言：";
L["SETTINGS_LANGUAGE_TT"] = "插件介面語言，變更後需要重新載入介面才會生效。";
L["LANG_AUTO"] = "跟隨客戶端（%s）";
L["SETTINGS_ACTIVE"] = "開啟監視";
L["SETTINGS_ACTIVE_TT"] = "總開關，關閉後不再監視聊天。";
L["SETTINGS_CHATFRAME"] = "通知聊天視窗：";
L["SETTINGS_CHATFRAME_TT"] = "通知要輸出到哪個聊天分頁。";
L["CHATFRAME_FMT"] = "視窗 %d";
L["SETTINGS_SOUNDID"] = "通知音效：";
L["SETTINGS_SOUNDID_TT"] = "比對到關鍵字時播放的音效。";
L["SETTINGS_ANTISPAM"] = "防洗頻間隔：";
L["SETTINGS_ANTISPAM_TT"] = "同一名玩家在這個時間內只提醒一次，選「關閉」表示不限制。";
L["ANTISPAM_OFF"] = "關閉";
L["ANTISPAM_SECONDS"] = "%d 秒";
L["SETTINGS_MINIMAP"] = "顯示小地圖按鈕";
L["SETTINGS_MINIMAP_TT"] = "顯示用來開啟清單的按鈕，也可以直接用 /ccn。";
L["SETTINGS_SNAP_MINIMAP"] = "按鈕吸附小地圖";
L["SETTINGS_SNAP_MINIMAP_TT"] = "拖曳時把小地圖按鈕固定在小地圖邊緣。";

L["SETTINGS_HEAD_SEARCH"] = "搜尋語法";
L["SETTINGS_SEARCH_DESC"] =
[[一行就是一條搜尋。行內規則：

|cFF00FFFFaaa|r           訊息包含 aaa 就提醒
|cFF00FFFFaaa&bbb|r       同時包含 aaa 和 bbb 才提醒
|cFF00FFFFaaa+bbb|r       同上
|cFF00FFFFaaa-bbb|r       包含 aaa 但不含 bbb
|cFF00FFFF-aaa|r          只寫排除項，則對整個插件封鎖 aaa
|cFF00FFFFaaa,bbb|r       兩個詞任一中就提醒

比對忽略大小寫，採純文字比對，不是萬用字元。]];

L["SETTINGS_HEAD_FORMAT"] = "通知格式";
L["SETTINGS_FORMAT_DESC"] =
[[通知內容由自訂格式組成。

|cFFFFFF00顏色：
|cFF00FFFF<RRGGBB>|r 讓後面的文字變色，RRGGBB 是十六進位色碼
|cFF00FFFF<<RRGGBB>>|r 設定預設顏色，沒寫就是白色
|cFF00FFFF<>|r 回到預設顏色

|cFFFFFF00代用符：
|cFF00FFFF{K}|r 比對到的關鍵字
|cFF00FFFF{S}|r 訊息來源，頻道名稱或「附近」
|cFF00FFFF{P}|r 發話者，可點擊
|cFF00FFFF{MS}|r 比對位置之前的文字
|cFF00FFFF{MF}|r 比對到的那段文字
|cFF00FFFF{ME}|r 比對位置之後的文字
|cFF00FFFF{T}|r 伺服器時間 hh:mm]];
L["SETTINGS_FORMAT_RESET"] = "還原預設格式";
L["SETTINGS_TEST_CHAT"] = "傳送測試通知";

L["VICINITY"] = "附近";

L["SUB_LIST"] = "關鍵字清單";
L["SUB_OPTIONS"] = "選項";

L["OVERVIEW_VERSION"] = "版本 %s";
L["OVERVIEW_DESC"] = "監看說話、呼喊與你加入的自訂頻道。訊息命中某筆搜尋時，把結果輸出到指定的聊天視窗，並可另外設定提示音。";
L["OVERVIEW_STATUS_ON"] = "監看狀態：已開啟";
L["OVERVIEW_STATUS_OFF"] = "監看狀態：已關閉";
L["OVERVIEW_HINT"] = "左欄這個分類下面還有兩頁：一頁管理搜尋項目，一頁管理選項。/ccn 直接開啟清單，/ccn config 直接開啟選項。";

L["LIST_HEAD"] = "關鍵字清單";
L["LIST_DESC"] = "一行一筆搜尋。逗號分隔候選，& 表示必須同時包含，- 表示排除。完整語法在「選項」頁。";
L["LIST_CLEAR_ALL"] = "全部清除";
L["LIST_CLEAR_CONFIRM"] = "再點一次確認";
L["LIST_COUNT"] = "共 %d 筆搜尋";

L["UI_ADDFORM_ADD_BUTTON"] = "新增";
L["UI_ADDFORM_ERR_NO_INPUT"] = "關鍵字不能是空的。";
L["UI_ADDFORM_ERR_EXISTS"] = "這條搜尋已經存在。";
L["UI_TOOLTIP_REMOVE"] = "刪除這條搜尋";
L["UI_TOOLTIP_ROW_TOGGLE"] = "啟用或停用這條搜尋";

L["UI_MMB_OPEN"] = "開啟 " .. _addonName;

L["MSG_ENTRY_ADDED"] = "已新增：%s";
L["MSG_RELOAD_REQUIRED"] = "語言已變更，輸入 /reload 重新載入介面後生效。";
L["MSG_RELOAD_PROMPT"] = "插件語言已改成其他語言。現在重新載入介面套用嗎？|n|n選「稍後」可以繼續遊戲，新語言會在下次登入時生效。";
L["BTN_RELOAD"] = "重新載入";
L["BTN_LATER"] = "稍後";
L["MSG_LIST_EMPTY"] = "還沒有搜尋，在上面的輸入框輸入後點「新增」。";
L["MSG_HELP"] = "/ccn 開啟關鍵字清單，/ccn config 開啟選項。";
L["MSG_SETTINGS_UNAVAILABLE"] = "遊戲設定面板還沒就緒，等介面載入完成後再試。";
L["MSG_HEADER"] = "|cFF00FF00" .. _addonName .. "|r";

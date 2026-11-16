local _addonName, _addon = ...;
local L = _addon:AddLocalization("zhCN");

L["FIRST_START_MSG"] = "|cFF00FF00" .. _addonName .. "|r|cFFffb178：用 /ccn 或小地图按钮打开列表，设置位于「界面 → 插件」。";

L["CHAT_NOTIFY_FORMAT"] = "<<ccaaaa>>[{T}] 找到 <00ff00>{K}<>！[{S}]<ff66ff>[{P}]<>：<ffffaa>{MS}<00ff00>{MF}<ffffaa>{ME}";
L["ERR_NOTIFY_FORMAT_MISSING"] = "通知格式为空。请到设置里恢复默认格式。";

L["SOUND_NO_SOUND"] = "- 无声音 -";
L["SOUND_TELL"] = "密语提示音";
L["SOUND_INVITE"] = "组队邀请";
L["SOUND_RAID"] = "团队警告";
L["SOUND_READY"] = "准备确认";
L["SOUND_QUEST"] = "任务完成";

L["SETTINGS_HEAD_GENERAL"] = "常规";
L["SETTINGS_LANGUAGE"] = "语言：";
L["SETTINGS_LANGUAGE_TT"] = "插件界面语言，修改后需要重载界面才生效。";
L["LANG_AUTO"] = "跟随客户端（%s）";
L["SETTINGS_ACTIVE"] = "开启监视";
L["SETTINGS_ACTIVE_TT"] = "总开关，关闭后不再监视聊天。";
L["SETTINGS_CHATFRAME"] = "通知聊天窗口：";
L["SETTINGS_CHATFRAME_TT"] = "通知输出到哪个聊天标签页。";
L["CHATFRAME_FMT"] = "窗口 %d";
L["SETTINGS_SOUNDID"] = "通知音效：";
L["SETTINGS_SOUNDID_TT"] = "命中关键字时播放的音效。";
L["SETTINGS_ANTISPAM"] = "防刷屏间隔：";
L["SETTINGS_ANTISPAM_TT"] = "同一玩家在该时间窗口内只提醒一次，选「关闭」表示不限制。";
L["ANTISPAM_OFF"] = "关闭";
L["ANTISPAM_SECONDS"] = "%d 秒";
L["SETTINGS_MINIMAP"] = "显示小地图按钮";
L["SETTINGS_MINIMAP_TT"] = "显示打开列表的按钮，也可以直接用 /ccn。";
L["SETTINGS_SNAP_MINIMAP"] = "按钮吸附小地图";
L["SETTINGS_SNAP_MINIMAP_TT"] = "拖动时把小地图按钮固定在小地图边缘上。";

L["SETTINGS_HEAD_SEARCH"] = "搜索语法";
L["SETTINGS_SEARCH_DESC"] =
[[一行就是一条搜索。行内规则：

|cFF00FFFFaaa|r           消息包含 aaa 就提醒
|cFF00FFFFaaa&bbb|r       同时包含 aaa 和 bbb 才提醒
|cFF00FFFFaaa+bbb|r       同上
|cFF00FFFFaaa-bbb|r       包含 aaa 但不含 bbb
|cFF00FFFF-aaa|r          只写排除项，则对整个插件屏蔽 aaa
|cFF00FFFFaaa,bbb|r       两个词任一命中即可

匹配忽略大小写，按纯文本匹配，不是通配符。]];

L["SETTINGS_HEAD_FORMAT"] = "通知格式";
L["SETTINGS_FORMAT_DESC"] =
[[通知内容由自定义格式拼出。

|cFFFFFF00颜色：
|cFF00FFFF<RRGGBB>|r 给后续文字上色，RRGGBB 是十六进制颜色
|cFF00FFFF<<RRGGBB>>|r 设定默认颜色，不写则为白色
|cFF00FFFF<>|r 恢复默认颜色

|cFFFFFF00占位符：
|cFF00FFFF{K}|r 命中的关键字
|cFF00FFFF{S}|r 消息来源，频道名或"附近"
|cFF00FFFF{P}|r 发送者，可点击
|cFF00FFFF{MS}|r 命中位置之前的文字
|cFF00FFFF{MF}|r 命中的那段文字
|cFF00FFFF{ME}|r 命中位置之后的文字
|cFF00FFFF{T}|r 服务器时间 hh:mm]];
L["SETTINGS_FORMAT_RESET"] = "恢复默认格式";
L["SETTINGS_TEST_CHAT"] = "发送测试通知";

L["VICINITY"] = "附近";

L["SUB_LIST"] = "关键字列表";
L["SUB_OPTIONS"] = "选项";

L["OVERVIEW_VERSION"] = "版本 %s";
L["OVERVIEW_DESC"] = "监视说话、呼喊与你加入的自建频道。消息命中某条搜索时，把结果输出到指定的聊天窗口，并可另配提示音。";
L["OVERVIEW_STATUS_ON"] = "监视状态：已开启";
L["OVERVIEW_STATUS_OFF"] = "监视状态：已关闭";
L["OVERVIEW_HINT"] = "左栏这个分类下面还有两页：一页管搜索条目，一页管选项。/ccn 直接打开列表，/ccn config 直接打开选项。";

L["LIST_HEAD"] = "关键字列表";
L["LIST_DESC"] = "一行一条搜索。逗号分隔备选，& 表示必须同时包含，- 表示排除。完整语法在「选项」页。";
L["LIST_CLEAR_ALL"] = "清空全部";
L["LIST_CLEAR_CONFIRM"] = "再点一次确认";
L["LIST_COUNT"] = "共 %d 条搜索";

L["UI_ADDFORM_ADD_BUTTON"] = "添加";
L["UI_ADDFORM_ERR_NO_INPUT"] = "关键字不能为空。";
L["UI_ADDFORM_ERR_EXISTS"] = "这条搜索已经存在。";
L["UI_TOOLTIP_REMOVE"] = "删除这条搜索";
L["UI_TOOLTIP_ROW_TOGGLE"] = "启用或停用这条搜索";

L["UI_MMB_OPEN"] = "打开 " .. _addonName;

L["MSG_ENTRY_ADDED"] = "已添加：%s";
L["MSG_RELOAD_REQUIRED"] = "语言已修改，输入 /reload 重载界面后生效。";
L["MSG_RELOAD_PROMPT"] = "插件语言已改成别的语言。现在重载界面应用吗？|n|n选「稍后」可以继续游戏，新语言会在下次登录时生效。";
L["BTN_RELOAD"] = "重载界面";
L["BTN_LATER"] = "稍后";
L["MSG_LIST_EMPTY"] = "还没有搜索，在上面的输入框里输入后点「添加」。";
L["MSG_HELP"] = "/ccn 打开关键字列表，/ccn config 打开选项。";
L["MSG_SETTINGS_UNAVAILABLE"] = "游戏设置面板还没准备好，等界面载入完成后再试。";
L["MSG_HEADER"] = "|cFF00FF00" .. _addonName .. "|r";

# CChatNotifier

## English

A chat watcher for Retail and WoW: Forever that tells you when a message matches a keyword you set, so you can stop staring at the channel you are looking for a group in.

**Features**

- One line is one search; comma gives alternatives, `&` or `+` requires every term, `-` excludes a term, and a line holding only exclusions blocks that term addon-wide.
- Every search can be paused or resumed on its own, and the list of searches is shared by all characters on the account.
- Matching ignores case and is plain text, never a Lua pattern.
- Notification line is fully customizable: colors, keyword, source channel, clickable sender name, the text around the match and the server time.
- Output goes to the chat frame you pick, the tab flashes, and an optional sound plays.
- Anti-spam window: the same player triggers at most one notification per configured number of seconds.
- Interface and notifications in English, Simplified Chinese and Traditional Chinese.
- Everything lives in the game's Settings under AddOns, as one category with two pages: the keyword list and the options. The minimap button and `/ccn` jump straight to it.

**Credits**

Built on [CChatNotifier](https://github.com/coolmodi/CChatNotifier) by coolmodi, which is the design this reforge follows. The combined-search and anti-spam ideas come from the community Chinese build [CChatNotifier_zhCN](https://gitee.com/kiskadon/CChatNotifier_zhCN).

## 简体中文

监视聊天，发现你设定的关键字时提醒你，不用一直盯着找队伍的那个频道。

**功能**

- 一行就是一条搜索：逗号表示备选，`&` 或 `+` 表示必须同时包含，`-` 表示排除；只写排除项的行会对整个插件屏蔽该词。
- 每条搜索可单独停用或启用，列表按账号保存，所有角色共用。
- 匹配忽略大小写，按纯文本比对，不使用 Lua 模式匹配。
- 通知内容可自定义：颜色、关键字、来源频道、可点击的发送者、命中位置前后的原文以及服务器时间。
- 通知输出到指定聊天窗口，标签闪烁，可选播放提示音。
- 防刷屏：同一玩家在设定秒数内只提醒一次。
- 界面与通知支持英文、简体中文、繁体中文三种语言。
- 界面全部收进「界面 → 插件 → CChatNotifier」，关键字列表与选项是同一分类下的两个子页；小地图按钮与 `/ccn` 直接跳到对应页。

**致谢**

基于 coolmodi 的 [CChatNotifier](https://github.com/coolmodi/CChatNotifier) 重铸，设计与交互沿用原版。组合搜索与防刷屏的思路来自社区汉化版 [CChatNotifier_zhCN](https://gitee.com/kiskadon/CChatNotifier_zhCN)。

## 正體中文

監視聊天，發現你設定的關鍵字時提醒你，不用一直盯著找隊伍的那個頻道。

**功能**

- 一行就是一條搜尋：逗號代表候選，`&` 或 `+` 代表必須同時包含，`-` 代表排除；只寫排除項的行會對整個插件封鎖該詞。
- 每條搜尋可單獨停用或啟用，清單依帳號儲存，所有角色共用。
- 比對忽略大小寫，採純文字比對，不使用 Lua 樣式比對。
- 通知內容可自訂：顏色、關鍵字、來源頻道、可點擊的發送者、比對位置前後的原文以及伺服器時間。
- 通知輸出到指定聊天視窗，分頁閃爍，可選擇播放提示音。
- 防洗頻：同一名玩家在設定秒數內只提醒一次。
- 介面與通知支援英文、簡體中文、正體中文三種語言。
- 介面全部收進「介面 → 插件 → CChatNotifier」，關鍵字清單與選項是同一個分類下的兩個子頁；小地圖按鈕與 `/ccn` 直接跳到對應頁。

**致謝**

基於 coolmodi 的 [CChatNotifier](https://github.com/coolmodi/CChatNotifier) 重鑄，設計與互動沿用原版。組合搜尋與防洗頻的思路來自社群漢化版 [CChatNotifier_zhCN](https://gitee.com/kiskadon/CChatNotifier_zhCN)。

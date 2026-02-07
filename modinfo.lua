name = "Attacked Alarm Triggered"
description = [[

玩家被攻击时自动在聊天中提示求援

HELP! I need help!

哈咯大家好，时隔多日我又回来玩饥荒了。
这个模组的灵感来源于深岩银河的一款Mod，当玩家被攻击时，会在聊天中提示求援，感觉好有乐子。
XXX正在被水蛭吸入！需要支援！-深岩银河梗
啊，我需要帮助！-CS梗
有人 Gank 我！-Moba游戏梗
已支持：报警冷却时间、发送遍数、仅队友附近开启、头顶预警、求援消息文本预设。
Q群:1042944194 里面有自定义diy文本教程。
]]
-- 已支持：报警冷却时间、发送遍数、仅队友附近开启、头顶预警、求援消息文本预设。
author = "橙小幸"
version = "1.3"
forumthread = ""
api_version = 10
dst_compatible = true
all_clients_require_mod = false   
client_only_mod = false
server_filter_tags = { "防御警报", "Attacked Alarm",}

icon_atlas = "modicon.xml"
icon = "modicon.tex"

configuration_options =
{
    {
        name = "cooldown",
        label = "报警冷却时间（秒）",
        options =
        {
            { description = "0 秒", data = 0 },
            { description = "1 秒", data = 1 },
            { description = "3 秒", data = 3 },
            { description = "5 秒", data = 5 },
            { description = "10 秒", data = 10 },
            { description = "15 秒", data = 15 },
            { description = "30 秒", data = 30 },
            { description = "60 秒", data = 60 },
        },
        default = 1,
    },
    {
        name = "repeat_times",
        label = "每次发送遍数",
        options =
        {
            { description = "1 遍", data = 1 },
            { description = "2 遍", data = 2 },
            { description = "3 遍", data = 3 },
            { description = "5 遍", data = 5 },
        },
        default = 1,
    },
    {
        name = "near_teammates_only",
        label = "只在队友附近开启",
        options =
        {
            { description = "否", data = false },
            { description = "是", data = true },
        },
        default = false,
    },
    {
        name = "head_warning",
        label = "头顶预警",
        options =
        {
            { description = "关闭", data = false },
            { description = "开启", data = true },
        },
        default = false,
    },
    {
        name = "message_preset",
        label = "求援消息文本",
        options =
        {
            { description = "默认（XXX正在被YYY攻击！需要支援！）", data = "default" },
            { description = "简短（XXX被攻击！）", data = "short" },
            { description = "英文（XXX is under attack! Help!）", data = "english" },
            { description = "搞笑（救！有人打我了！）", data = "funny" },
            { description = "我需要支援（CS梗）", data = "need_backup" },
            { description = "救救救", data = "save_me" },
            { description = "别打了别打了", data = "stop_hitting" },
            { description = "顶不住了！", data = "cant_hold" },
            { description = "有人 Gank 我！", data = "ganked" },
        },
        default = "default",
    },
}

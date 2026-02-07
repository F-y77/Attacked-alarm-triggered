name = "Attacked Alarm Triggered"
description = [[

玩家被攻击时自动在聊天中提示求援

HELP! I need help!

哈咯大家好，时隔多日我又回来玩饥荒了。
这个模组的灵感来源于深岩银河的一款Mod，当玩家被攻击时，会在聊天中提示求援，感觉好有乐子。
XXX正在被水蛭吸入！需要支援！
啊，我需要帮助！

]]
--先画个饼，以后可能会添加报警冷却时间，发送次数，只在队友附近开启，头顶预警和文本的自定义选项，敬请期待。
author = "橙小幸"
version = "1.0"
forumthread = ""
api_version = 10
dst_compatible = true
all_clients_require_mod = false   
client_only_mod = false
server_filter_tags = { "防御警报", "Attacked Alarm",}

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
}

return gluapack()()

local cfg = Crash:CreateConfig()

cfg:SetHouseEdge(0.05)

cfg:SetMinMultiplier(1.00)

cfg:SetMaxMultiplier(40)

cfg:SetCountdownTime(15)

cfg:SetMinBet(100)

cfg:SetMaxBet(100000000)

cfg:SetServerTax(0.00)

cfg:SetChatPrefixColor(Color(255, 165, 0))

cfg:SetChatPrefix("MUTINY Crash | ")

cfg:SetMenuTitle("Crash")

cfg:SetNPCTitle("Crash NPC")

cfg:SetNPCModel("models/Barney.mdl")

cfg:SetNPCIcon(nil)

cfg:SetNPCOutlineColor(Color(255, 165, 0))

cfg:SetAnnouncementsDisabled(false)

cfg:SetCurrency("DarkRP")

cfg:SetLanguage("english")

cfg:AddChatCommand("!crash")
cfg:AddChatCommand("/crash")
cfg:AddChatCommand("!crashgame")
cfg:AddChatCommand("/crashgame")
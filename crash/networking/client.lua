Crash.GameState = "waiting"
Crash.CurrentMultiplier = 1.00
Crash.CrashPoint = 0
Crash.RoundID = 0
Crash.CountdownTime = 0
Crash.Players = {}
Crash.TotalPot = 0
Crash.StartTime = 0

net.Receive("Crash.UpdateState", function()
    local oldState = Crash.GameState
    local oldPlayers = table.Copy(Crash.Players)
    
    Crash.GameState = net.ReadString()
    Crash.CurrentMultiplier = net.ReadFloat()
    local receivedCrashPoint = net.ReadFloat()
    if Crash.GameState == "crashed" then
        Crash.CrashPoint = receivedCrashPoint
    else
        Crash.CrashPoint = 0
    end
    Crash.RoundID = net.ReadUInt(16)
    Crash.CountdownTime = net.ReadUInt(8)
    Crash.StartTime = net.ReadFloat()
    
    local playerCount = net.ReadUInt(8)
    Crash.Players = {}
    for i = 1, playerCount do
        local sid64 = net.ReadString()
        Crash.Players[sid64] = {
            nick = net.ReadString(),
            bet = net.ReadUInt(32),
            cashedOut = net.ReadBool(),
            cashoutMultiplier = net.ReadFloat(),
            currency = net.ReadString()
        }
        
        if oldPlayers[sid64] and !oldPlayers[sid64].cashedOut and Crash.Players[sid64].cashedOut then
            hook.Run("Crash.PlayerCashedOut", sid64, Crash.Players[sid64].cashoutMultiplier)
        end
    end
    
    Crash.TotalPot = net.ReadUInt(32)
    
    if oldState != "crashed" and Crash.GameState == "crashed" then
        local sid64 = LocalPlayer():SteamID64()
    end
    
    if oldState != "active" and Crash.GameState == "active" then
    end
    
    hook.Run("Crash.StateUpdated")
end)

hook.Add("Think", "Crash.UpdateMultiplier", function()
    if Crash.GameState == "active" and Crash.StartTime > 0 then
        local elapsed = CurTime() - Crash.StartTime
        local growthRate = 0.06
        Crash.CurrentMultiplier = math.pow(math.exp(1), growthRate * elapsed)
        
        if Crash.CurrentMultiplier > (Crash.Config and Crash.Config.MaxMultiplier or 10000) then
            Crash.CurrentMultiplier = Crash.Config.MaxMultiplier or 10000
        end
    end
end)

net.Receive("Crash.RequestHistory", function()
    local count = net.ReadUInt(16)
    local history = {}
    
    for i = 1, count do
        table.insert(history, {
            round_id = net.ReadUInt(16),
            crash_point = net.ReadFloat(),
            bet_amount = net.ReadUInt(32),
            cashout_multiplier = net.ReadFloat(),
            won_amount = net.ReadUInt(32),
            currency = net.ReadString()
        })
    end
    
    hook.Run("Crash.HistoryReceived", history)
end)

net.Receive("Crash.RequestLeaderboard", function()
    local count = net.ReadUInt(8)
    local leaderboard = {}
    
    for i = 1, count do
        table.insert(leaderboard, {
            sid64 = net.ReadString(),
            profit = net.ReadInt(32),
            games_played = net.ReadUInt(16),
            games_won = net.ReadUInt(16),
            highest_multiplier = net.ReadFloat()
        })
    end
    
    hook.Run("Crash.LeaderboardReceived", leaderboard)
end)

net.Receive("Crash.PlayerCashOut", function()
    local sid64 = net.ReadString()
    local cashoutMultiplier = net.ReadFloat()
    local success = net.ReadBool()
    
    if success and Crash.Players[sid64] then
        local oldCashedOut = Crash.Players[sid64].cashedOut
        
        Crash.Players[sid64].cashedOut = true
        Crash.Players[sid64].cashoutMultiplier = cashoutMultiplier
        
        hook.Run("Crash.PlayerCashedOut", sid64, cashoutMultiplier)
        hook.Run("Crash.StateUpdated")
    end
end)

local function Menu()
    if IsValid(Crash.Frame) then return end
    
    local frame = vgui.Create("Crash.Frame")
    local width = math.min(ScrW() * 0.7, 1100)
    local height = math.min(ScrH() * 0.8, 700)
    frame:SetSize(width, height)
    frame:Center()
    frame:MakePopup()
    frame:SetTitle(Crash.Config.MenuTitle)
    
    net.Start("Crash.Menu")
    net.SendToServer()
end

net.Receive("Crash.Menu", Menu)
concommand.Add("xenin_crash", Menu)
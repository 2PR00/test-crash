return gluapack()()

local PANEL = {}

XeninUI:CreateFont("Crash.Game.Title", 24)
XeninUI:CreateFont("Crash.Game.Subtitle", 18)
XeninUI:CreateFont("Crash.Game.Multiplier", 64)
XeninUI:CreateFont("Crash.Game.Status", 20)
XeninUI:CreateFont("Crash.Game.Button", 18)
XeninUI:CreateFont("Crash.Game.Info", 14)

function PANEL:Init()
    self.GraphPanel = self:Add("Crash.GameGraph")
    self.GraphPanel:Dock(TOP)
    self.GraphPanel:SetTall(350)
    self.GraphPanel:DockMargin(8, 8, 8, 8)
    
    self.BottomContainer = self:Add("Panel")
    self.BottomContainer:Dock(FILL)
    self.BottomContainer:DockMargin(8, 0, 8, 8)
    
    self.ControlsPanel = self.BottomContainer:Add("Panel")
    self.ControlsPanel:Dock(LEFT)
    self.ControlsPanel:SetWide(300)
    self.ControlsPanel:DockMargin(0, 0, 8, 0)
    self.ControlsPanel.Paint = function(pnl, w, h)
        XeninUI:DrawRoundedBox(8, 0, 0, w, h, XeninUI.Theme.Navbar)
    end
    
    self:CreateBettingControls()
    
    self.PlayersPanel = self.BottomContainer:Add("Panel")
    self.PlayersPanel:Dock(FILL)
    self.PlayersPanel.Paint = function(pnl, w, h)
        XeninUI:DrawRoundedBox(8, 0, 0, w, h, XeninUI.Theme.Navbar)
    end
    
    self:CreatePlayersPanel()
    
    self:UpdateState()
    
    hook.Add("Crash.StateUpdated", self, self.UpdateState)
    hook.Add("Crash.PlayerCashedOut", self, function(self, sid64, multiplier)
        self:UpdateState()
        self:UpdatePlayers()
    end)
end

function PANEL:CreateBettingControls()
    local betLabel = self.ControlsPanel:Add("DLabel")
    betLabel:SetText("Bet Amount")
    betLabel:SetFont("Crash.Game.Subtitle")
    betLabel:SetTextColor(Color(220, 220, 220))
    betLabel:Dock(TOP)
    betLabel:DockMargin(12, 12, 12, 8)
    betLabel:SetTall(24)
    
    self.BetInput = self.ControlsPanel:Add("XeninUI.TextEntry")
    self.BetInput:Dock(TOP)
    self.BetInput:DockMargin(12, 0, 12, 12)
    self.BetInput:SetTall(40)
    self.BetInput:SetFont("Crash.Game.Button")
    self.BetInput:SetPlaceholder(Crash:GetCurrency():Format(10000))
    self.BetInput.textentry:SetNumeric(true)
    self.CanEditBet = true
    
    self.BetInput.textentry.AllowInput = function(pnl, str)
        if !self.CanEditBet then
            return true
        end
        return false
    end
    
    self.BetButton = self.ControlsPanel:Add("XeninUI.ButtonV2")
    self.BetButton:Dock(TOP)
    self.BetButton:DockMargin(12, 0, 12, 8)
    self.BetButton:SetTall(45)
    self.BetButton:SetText("Place Bet")
    self.BetButton:SetFont("Crash.Game.Button")
    self.BetButton:SetRoundness(6)
    self.BetButton:SetSolidColor(XeninUI.Theme.Green)
    self.BetButton:SetHoverColor(Color(39, 174, 96))
    self.BetButton.DoClick = function(btn)
        if !btn:IsVisible() then return end
        self:PlaceBet()
    end
    
    self.CashoutButton = self.ControlsPanel:Add("XeninUI.ButtonV2")
    self.CashoutButton:Dock(TOP)
    self.CashoutButton:DockMargin(12, 0, 12, 12)
    self.CashoutButton:SetTall(45)
    self.CashoutButton:SetText("CASH OUT")
    self.CashoutButton:SetFont("Crash.Game.Button")
    self.CashoutButton:SetRoundness(6)
    self.CashoutButton:SetSolidColor(Color(255, 165, 0))
    self.CashoutButton:SetHoverColor(Color(255, 140, 0))
    self.CashoutButton:SetVisible(false)
    self.CashoutButton.DoClick = function(btn)
        if !btn:IsVisible() then return end
        self:CashOut()
    end
    
    local infoPanel = self.ControlsPanel:Add("Panel")
    infoPanel:Dock(TOP)
    infoPanel:SetTall(50)
    infoPanel:DockMargin(12, 0, 12, 12)
    infoPanel.Paint = function(pnl, w, h)
        XeninUI:DrawRoundedBox(6, 0, 0, w, h, XeninUI.Theme.Background)
        
        local myBet = 0
        local myCurrency = Crash:GetCurrencyIfNil()
        local sid64 = LocalPlayer():SteamID64()
        if Crash.Players[sid64] then
            myBet = Crash.Players[sid64].bet
            myCurrency = Crash.Players[sid64].currency
        end
        
        local curr = Crash:GetCurrency(myCurrency)
        
        draw.SimpleText("Your Bet: " .. curr:Format(myBet), 
            "Crash.Game.Info", w/2, 17, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        if myBet > 0 and Crash.GameState == "active" and !Crash.Players[sid64].cashedOut then
            local potential = math.floor(myBet * Crash.CurrentMultiplier)
            draw.SimpleText("Potential: " .. curr:Format(potential), 
                "Crash.Game.Info", w/2, 33, Color(100, 255, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif myBet > 0 and Crash.Players[sid64].cashedOut then
            local winnings = math.floor(myBet * Crash.Players[sid64].cashoutMultiplier)
            draw.SimpleText("Won: " .. curr:Format(winnings), 
                "Crash.Game.Info", w/2, 33, Color(100, 255, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

function PANEL:CreatePlayersPanel()
    local header = self.PlayersPanel:Add("Panel")
    header:Dock(TOP)
    header:SetTall(40)
    header:DockMargin(0, 0, 0, 0)
    header.Paint = function(pnl, w, h)
        draw.SimpleText("Active Bets", "Crash.Game.Subtitle", 
            12, h/2, Color(220, 220, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        draw.SimpleText("Players: " .. table.Count(Crash.Players), 
            "Crash.Game.Info", w - 12, h/2, Color(180, 180, 180), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    self.BetsScroll = self.PlayersPanel:Add("XeninUI.Scrollpanel.Wyvern")
    self.BetsScroll:Dock(FILL)
    self.BetsScroll:DockMargin(8, 0, 8, 8)
    
    self:UpdatePlayers()
end

function PANEL:UpdateState()
    local sid64 = LocalPlayer():SteamID64()
    local hasActiveBet = Crash.Players[sid64] and !Crash.Players[sid64].cashedOut
    local hasBet = Crash.Players[sid64] != nil
    
    if Crash.GameState == "waiting" or Crash.GameState == "countdown" then
        self.BetButton:SetVisible(!hasBet)
        self.CashoutButton:SetVisible(false)
        self.CanEditBet = !hasBet
        
        if hasBet then
            self.BetButton:SetText("Already Bet")
            self.BetButton:SetSolidColor(Color(100, 100, 100))
        else
            self.BetButton:SetText("Place Bet")
            self.BetButton:SetSolidColor(XeninUI.Theme.Green)
        end
    elseif Crash.GameState == "active" then
        self.BetButton:SetVisible(!hasActiveBet)
        self.CashoutButton:SetVisible(hasActiveBet)
        self.CanEditBet = false
    else
        self.BetButton:SetVisible(false)
        self.CashoutButton:SetVisible(false)
        self.CanEditBet = false
    end
    
    self:UpdatePlayers()
end

function PANEL:UpdatePlayers()
    if !IsValid(self.BetsScroll) then return end
    
    self.BetsScroll:Clear()
    
    local sorted = {}
    for sid64, data in pairs(Crash.Players) do
        table.insert(sorted, {sid64 = sid64, data = data})
    end
    table.sort(sorted, function(a, b) 
        if a.data.cashedOut != b.data.cashedOut then
            return a.data.cashedOut
        end
        return a.data.bet > b.data.bet 
    end)
    
    for i, entry in ipairs(sorted) do
        local row = self.BetsScroll:Add("Crash.BetRow")
        row:Dock(TOP)
        row:DockMargin(0, i == 1 and 4 or 0, 8, 4)
        row:SetTall(56)
        row:SetBet(entry.sid64, entry.data)
    end
end

function PANEL:PlaceBet()
    local amount = tonumber(self.BetInput:GetText())
    if !amount or amount <= 0 then
        XeninUI:Notify("Please enter a valid amount!", NOTIFY_ERROR, 4, XeninUI.Theme.Red)
        return
    end
    
    local currency = Crash:GetCurrencyIfNil()
    
    net.Start("Crash.PlaceBet")
        net.WriteUInt(amount, 32)
        net.WriteString(currency)
    net.SendToServer()
    
    self.BetInput:SetText("")
end

function PANEL:CashOut()
    net.Start("Crash.CashOut")
    net.SendToServer()
end

function PANEL:OnSwitchedTo()
    net.Start("Crash.Menu")
    net.SendToServer()
end

vgui.Register("Crash.Game", PANEL, "XeninUI.Panel")
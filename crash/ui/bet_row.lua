return gluapack()()

XeninUI:CreateFont("Crash.BetRow.Name", 18)
XeninUI:CreateFont("Crash.BetRow.Bet", 14)
XeninUI:CreateFont("Crash.BetRow.Status", 16)

local PANEL = {}

function PANEL:Init()
    self.background = XeninUI.Theme.Background
    
    self.Avatar = self:Add("XeninUI.Avatar")
    self.Avatar:SetVertices(90)
    
    self.Name = self:Add("DLabel")
    self.Name:SetFont("Crash.BetRow.Name")
    self.Name:SetTextColor(Color(220, 220, 220))
    
    self.Bet = self:Add("DLabel")
    self.Bet:SetFont("Crash.BetRow.Bet")
    self.Bet:SetTextColor(Color(175, 175, 175))
    
    self.Status = self:Add("DLabel")
    self.Status:SetFont("Crash.BetRow.Status")
    self.Status:SetContentAlignment(6)
end

function PANEL:SetBet(sid64, data)
    self.SteamID64 = sid64
    self.BetData = data
    
    local ply = player.GetBySteamID64(sid64)
    if IsValid(ply) then
        self.Avatar:SetPlayer(ply, 64)
    else
        self.Avatar.avatar:SetSteamID(sid64, 64)
    end
    
    self.Name:SetText(data.nick)
    self.Name:SizeToContents()
    
    local curr = Crash:GetCurrency(data.currency)
    self.Bet:SetText(curr:Format(data.bet))
    self.Bet:SizeToContents()
    
    self:UpdateStatus()
end

function PANEL:UpdateStatus()
    if !self.BetData then return end
    
    if self.BetData.cashedOut then
        local curr = Crash:GetCurrency(self.BetData.currency)
        local winnings = math.floor(self.BetData.bet * self.BetData.cashoutMultiplier)
        local profit = winnings - self.BetData.bet
        self.Status:SetText(string.format("x%.2f • %s", self.BetData.cashoutMultiplier, curr:Format(winnings)))
        self.Status:SetTextColor(Color(100, 255, 100))
        self.background = Color(30, 60, 30)
    elseif Crash.GameState == "crashed" then
        self.Status:SetText("LOST")
        self.Status:SetTextColor(Color(255, 100, 100))
        self.background = Color(60, 30, 30)
    elseif Crash.GameState == "active" then
        local curr = Crash:GetCurrency(self.BetData.currency)
        local potential = math.floor(self.BetData.bet * Crash.CurrentMultiplier)
        self.Status:SetText(curr:Format(potential))
        self.Status:SetTextColor(Color(255, 165, 0))
        self.background = XeninUI.Theme.Background
    else
        self.Status:SetText("WAITING")
        self.Status:SetTextColor(Color(150, 150, 150))
        self.background = XeninUI.Theme.Background
    end
    
    self.Status:SizeToContents()
end

function PANEL:Think()
    self:UpdateStatus()
end

function PANEL:Paint(w, h)
    draw.RoundedBox(6, 0, 0, w, h, self.background)
    
    if self.SteamID64 == LocalPlayer():SteamID64() then
        surface.SetDrawColor(255, 165, 0, 50)
        surface.DrawOutlinedRect(0, 0, w, h)
        surface.DrawOutlinedRect(1, 1, w - 2, h - 2)
    end
end

function PANEL:PerformLayout(w, h)
    self.Avatar:SetPos(8, 8)
    self.Avatar:SetSize(h - 16, h - 16)
    
    self.Name:SetPos(self.Avatar.x + self.Avatar:GetWide() + 10, 8)
    self.Bet:SetPos(self.Name.x, self.Name.y + self.Name:GetTall() + 2)
    
    self.Status:SetTall(h)
    self.Status:AlignRight(12)
end

vgui.Register("Crash.BetRow", PANEL)
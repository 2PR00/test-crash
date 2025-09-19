return gluapack()()

XeninUI:CreateFont("Crash.HistoryRow.Round", 20)
XeninUI:CreateFont("Crash.HistoryRow.Info", 16)
XeninUI:CreateFont("Crash.HistoryRow.Result", 24)

local PANEL = {}

function PANEL:Init()
    self.background = XeninUI.Theme.Navbar
end

function PANEL:SetRound(data)
    self.RoundData = data
end

function PANEL:Paint(w, h)
    draw.RoundedBox(6, 0, 0, w, h, self.background)
    
    if !self.RoundData then return end
    
    local x = 16
    local y = 16
    
    draw.SimpleText("Round #" .. self.RoundData.round_id, 
        "Crash.HistoryRow.Round", x, y, Color(220, 220, 220))
    
    draw.SimpleText("Crashed at x" .. string.format("%.2f", self.RoundData.crash_point), 
        "Crash.HistoryRow.Info", x, y + 25, Color(175, 175, 175))
    
    local result = ""
    local resultColor = Color(150, 150, 150)
    
    if self.RoundData.bet_amount > 0 then
        local curr = Crash:GetCurrency(self.RoundData.currency)
        
        if self.RoundData.cashout_multiplier > 0 then
            result = "WON " .. curr:Format(self.RoundData.won_amount) .. 
                     " @ x" .. string.format("%.2f", self.RoundData.cashout_multiplier)
            resultColor = Color(100, 255, 100)
        else
            result = "LOST " .. curr:Format(self.RoundData.bet_amount)
            resultColor = Color(255, 100, 100)
        end
    else
        result = "DID NOT PLAY"
    end
    
    draw.SimpleText(result, "Crash.HistoryRow.Result", w - 16, h / 2, resultColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    
    if self.RoundData.crash_point <= 1.2 then
        surface.SetDrawColor(255, 100, 100, 50)
    elseif self.RoundData.crash_point >= 10 then
        surface.SetDrawColor(100, 255, 100, 50)
    else
        surface.SetDrawColor(255, 165, 0, 30)
    end
    surface.DrawRect(0, 0, 8, h)
end

vgui.Register("Crash.HistoryRow", PANEL)
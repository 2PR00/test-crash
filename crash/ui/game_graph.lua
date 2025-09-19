return gluapack()()

local PANEL = {}

XeninUI:CreateFont("Crash.Graph.Multiplier", 48)
XeninUI:CreateFont("Crash.Graph.Status", 22)
XeninUI:CreateFont("Crash.Graph.Info", 14)
XeninUI:CreateFont("Crash.Graph.Axis", 12)

Crash.GraphState = Crash.GraphState or {
    Points = {},
    StartTime = 0,
    AnimatedMultiplier = 1.00,
    CrashAnimation = 0,
    CurrentMaxMult = 3,
    TargetMaxMult = 3
}

function PANEL:Init()
    self.GraphPoints = Crash.GraphState.Points or {}
    self.MaxPoints = 500
    self.StartTime = Crash.GraphState.StartTime or 0
    self.AnimatedMultiplier = Crash.GraphState.AnimatedMultiplier or 1.00
    self.CrashAnimation = Crash.GraphState.CrashAnimation or 0
    self.LastMultiplier = 1.00
    self.LastCountdown = 0
    self.CurrentMaxMult = Crash.GraphState.CurrentMaxMult or 3
    self.TargetMaxMult = Crash.GraphState.TargetMaxMult or 3
    self.MaxMultSpeed = 0
    self.LastPointTime = 0
    
    if Crash.GameState == "active" and Crash.StartTime > 0 then
        self.StartTime = Crash.StartTime
        if self.StartTime != Crash.GraphState.StartTime then
            self.GraphPoints = {}
            self.AnimatedMultiplier = 1.00
            self.CurrentMaxMult = 3
            self.TargetMaxMult = 3
            Crash.GraphState.StartTime = self.StartTime
        else
            self.AnimatedMultiplier = Crash.CurrentMultiplier
        end
    end
end

function PANEL:Paint(w, h)
    XeninUI:DrawRoundedBox(8, 0, 0, w, h, Color(25, 25, 25, 255))
    
    if Crash.GameState == "waiting" then
        draw.SimpleText("Waiting for players...", 
            "Crash.Graph.Status", w/2, h/2, Color(150, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif Crash.GameState == "countdown" then
        local color = Color(255, 165, 0)
        if Crash.CountdownTime <= 3 then
            color = Color(255, 100, 100)
        elseif Crash.CountdownTime <= 10 then
            color = Color(255, 200, 0)
        end
        
        draw.SimpleText("Starting in " .. Crash.CountdownTime .. "...", 
            "Crash.Graph.Status", w/2, h/2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif Crash.GameState == "active" then
        self:DrawGraph(w, h)
        self:DrawMultiplier(w, h)
    elseif Crash.GameState == "crashed" then
        self:DrawGraph(w, h)
        self:DrawCrashed(w, h)
    end
    
    self:DrawRoundInfo(w, h)
end

function PANEL:DrawGraph(w, h)
    local graphX = 55
    local graphY = 45
    local graphW = w - 70
    local graphH = h - 90
    
    surface.SetDrawColor(35, 35, 35, 255)
    surface.DrawRect(graphX, graphY, graphW, graphH)
    
    local maxMult = self.CurrentMaxMult
    
    surface.SetDrawColor(50, 50, 50, 255)
    local gridLines = 5
    for i = 1, gridLines do
        local y = graphY + graphH - (graphH / gridLines) * i
        surface.DrawLine(graphX, y, graphX + graphW, y)
        
        local mult = 1 + ((maxMult - 1) / gridLines) * i
        draw.SimpleText(string.format("%.1fx", mult), "Crash.Graph.Axis", 
            graphX - 6, y, Color(150, 150, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    draw.SimpleText("1.0x", "Crash.Graph.Axis", 
        graphX - 6, graphY + graphH, Color(150, 150, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    
    if #self.GraphPoints > 1 then
        local targetWidth = graphW * 0.75
        local pointsPerSecond = 20
        local secondsToFill = 7.5
        local fillPoints = pointsPerSecond * secondsToFill
        
        local compressionRatio = 1
        if #self.GraphPoints > fillPoints then
            compressionRatio = fillPoints / #self.GraphPoints
        end
        
        for i = 2, #self.GraphPoints do
            local p1 = self.GraphPoints[i-1]
            local p2 = self.GraphPoints[i]
            
            local x1 = graphX + ((i - 2) * compressionRatio * targetWidth / fillPoints)
            local x2 = graphX + ((i - 1) * compressionRatio * targetWidth / fillPoints)
            
            local y1 = graphY + graphH - ((p1 - 1) / (maxMult - 1)) * graphH
            local y2 = graphY + graphH - ((p2 - 1) / (maxMult - 1)) * graphH
            
            y1 = math.max(graphY, math.min(graphY + graphH, y1))
            y2 = math.max(graphY, math.min(graphY + graphH, y2))
            
            local color
            if Crash.GameState == "crashed" then
                color = Color(255, 100, 100)
            else
                local gradient = math.min(255, 100 + (p2 - 1) * 50)
                color = Color(gradient, 255 - gradient/2, 0)
            end
            
            surface.SetDrawColor(color)
            surface.DrawLine(x1, y1, x2, y2)
            surface.DrawLine(x1, y1 + 1, x2, y2 + 1)
            surface.DrawLine(x1, y1 - 1, x2, y2 - 1)
            
            if i == #self.GraphPoints then
                surface.SetDrawColor(color)
                for j = 1, 4 do
                    surface.DrawCircle(x2, y2, j)
                end
            end
        end
    elseif #self.GraphPoints == 1 then
        local x = graphX
        local y = graphY + graphH - ((self.GraphPoints[1] - 1) / (maxMult - 1)) * graphH
        
        surface.SetDrawColor(100, 255, 100)
        for j = 1, 4 do
            surface.DrawCircle(x, y, j)
        end
    end
end

function PANEL:DrawMultiplier(w, h)
    local mult = self.AnimatedMultiplier
    local color = Color(100 + math.min(155, (mult - 1) * 50), 255, 100)
    
    local pulse = math.sin(CurTime() * 3) * 0.05
    local scale = 1 + pulse + math.min(0.2, (mult - 1) * 0.02)
    
    local text = string.format("%.2fx", mult)
    surface.SetFont("Crash.Graph.Multiplier")
    local tw, th = surface.GetTextSize(text)
    
    local matrix = Matrix()
    matrix:Translate(Vector(w/2, h/2, 0))
    matrix:Scale(Vector(scale, scale, 1))
    matrix:Translate(Vector(-w/2, -h/2, 0))
    
    cam.PushModelMatrix(matrix)
    draw.SimpleText(text, "Crash.Graph.Multiplier", w/2, h/2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.PopModelMatrix()
end

function PANEL:DrawCrashed(w, h)
    self.CrashAnimation = math.min(1, self.CrashAnimation + FrameTime() * 3)
    
    local alpha = self.CrashAnimation * 255
    local shake = (1 - self.CrashAnimation) * 10
    local offsetX = math.sin(CurTime() * 50) * shake
    local offsetY = math.cos(CurTime() * 50) * shake
    
    draw.SimpleText("CRASHED @ x" .. string.format("%.2f", Crash.CrashPoint), 
        "Crash.Graph.Status", w/2 + offsetX, h/2 + offsetY, 
        Color(255, 100, 100, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:DrawRoundInfo(w, h)
    draw.SimpleText("Round #" .. Crash.RoundID, 
        "Crash.Graph.Info", 10, 10, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

function PANEL:Think()
    if Crash.GameState == "active" then
        if self.StartTime != Crash.StartTime then
            self.StartTime = Crash.StartTime
            self.GraphPoints = {}
            self.AnimatedMultiplier = 1.00
            self.CrashAnimation = 0
            self.LastPointTime = CurTime()
            Crash.GraphState.StartTime = self.StartTime
        end
        
        if CurTime() - self.LastPointTime >= 0.05 then
            table.insert(self.GraphPoints, Crash.CurrentMultiplier)
            self.LastPointTime = CurTime()
            
            if #self.GraphPoints > self.MaxPoints then
                table.remove(self.GraphPoints, 1)
            end
        end
        
        local diff = Crash.CurrentMultiplier - self.AnimatedMultiplier
        self.AnimatedMultiplier = self.AnimatedMultiplier + diff * FrameTime() * 10
        
        local newTargetMult = 3
        if #self.GraphPoints > 0 then
            local highest = 1
            for _, point in ipairs(self.GraphPoints) do
                highest = math.max(highest, point)
            end
            
            if highest <= 2 then
                newTargetMult = 2.5
            elseif highest <= 3 then
                newTargetMult = 4
            elseif highest <= 5 then
                newTargetMult = 6
            elseif highest <= 10 then
                newTargetMult = 12
            elseif highest <= 20 then
                newTargetMult = 25
            elseif highest <= 50 then
                newTargetMult = 60
            else
                newTargetMult = highest * 1.2
            end
        end
        
        if newTargetMult != self.TargetMaxMult then
            self.TargetMaxMult = newTargetMult
            self.MaxMultSpeed = (self.TargetMaxMult - self.CurrentMaxMult) / 0.5
        end
        
        if self.CurrentMaxMult != self.TargetMaxMult then
            local step = self.MaxMultSpeed * FrameTime()
            if math.abs(self.CurrentMaxMult - self.TargetMaxMult) < math.abs(step) then
                self.CurrentMaxMult = self.TargetMaxMult
            else
                self.CurrentMaxMult = self.CurrentMaxMult + step
            end
        end
        
        Crash.GraphState.Points = self.GraphPoints
        Crash.GraphState.AnimatedMultiplier = self.AnimatedMultiplier
        Crash.GraphState.CurrentMaxMult = self.CurrentMaxMult
        Crash.GraphState.TargetMaxMult = self.TargetMaxMult
    elseif Crash.GameState == "crashed" then
        if self.AnimatedMultiplier != Crash.CrashPoint then
            self.AnimatedMultiplier = Crash.CrashPoint
            Crash.GraphState.AnimatedMultiplier = self.AnimatedMultiplier
        end
        Crash.GraphState.CrashAnimation = self.CrashAnimation
    else
        if self.StartTime != 0 then
            self.StartTime = 0
            self.GraphPoints = {}
            self.AnimatedMultiplier = 1.00
            self.CurrentMaxMult = 3
            self.TargetMaxMult = 3
            
            Crash.GraphState = {
                Points = {},
                StartTime = 0,
                AnimatedMultiplier = 1.00,
                CrashAnimation = 0,
                CurrentMaxMult = 3,
                TargetMaxMult = 3
            }
        end
    end
end

function PANEL:OnRemove()
    Crash.GraphState.Points = self.GraphPoints
    Crash.GraphState.AnimatedMultiplier = self.AnimatedMultiplier
    Crash.GraphState.CurrentMaxMult = self.CurrentMaxMult
    Crash.GraphState.TargetMaxMult = self.TargetMaxMult
    Crash.GraphState.CrashAnimation = self.CrashAnimation
end

vgui.Register("Crash.GameGraph", PANEL)
return gluapack()()

Crash.Currencies = Crash.Currencies or {}

function Crash:CreateCurrency(id, tbl)
    self.Currencies[id] = tbl
end

function Crash:GetCurrency(input)
    if (input == nil) then 
        if (istable(Crash.Config.Currency)) then
            input = Crash.Config.Currency[1]
        else
            input = Crash.Config.Currency 
        end
    end
    
    return self.Currencies[input]
end

function Crash:GetCurrencies()
    if (isstring(Crash.Config.Currency)) then
        return { Crash.Config.Currency }
    end

    return Crash.Config.Currency
end

function Crash:GetCurrencyIfNil()
    if (istable(Crash.Config.Currency)) then
        return Crash.Config.Currency[1]
    end

    return Crash.Config.Currency
end
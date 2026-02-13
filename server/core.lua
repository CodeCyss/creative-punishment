local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

RegisterCommand("punir", function(source,args)
    local Passport = vRP.Passport(source)
    local hasPerm = vRP.HasPermission(Passport, "Admin")
    if hasPerm then 
        local Poops = tonumber(args[2])
        local PassportPlayerToPunish = tonumber(args[1])
        if PassportPlayerToPunish then 
            local isInPunishment = verifyPunishment(PassportPlayerToPunish)
            CreateThread(function()
                if not isInPunishment then 
                    registerPunishment(PassportPlayerToPunish,Poops)   
                else
                    TriggerClientEvent("Notify", source, "vermelho", "Essa pessoa ja possui punicoes.", "Atenção", 5000)
                end
        
            end)
        end
    end
end)

AddEventHandler("Connect", function(Passport, source)
    Wait(5000)
    if verifyPunishment(Passport) then 
        startPunishment(source)
    end
end)
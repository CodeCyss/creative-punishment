vRP.Prepare("punishment/registerPunishment","REPLACE INTO punishment(passport,poops) VALUES (@passport , @poops)")
vRP.Prepare("punishment/setCoordsAndClothes","UPDATE punishment SET playercoords = @coords , clothes = @clothes WHERE passport = @passport")
vRP.Prepare("punishment/updatePoops","UPDATE punishment SET poops = @poops WHERE passport = @passport")
vRP.Prepare("punishment/getPoops","SELECT poops FROM punishment WHERE passport = @passport")
vRP.Prepare("punishment/getCoordsAndClothes","SELECT playercoords,clothes FROM punishment WHERE passport = @passport")
vRP.Prepare("punishment/deletePunishment","DELETE FROM punishment WHERE passport = @passport")

RegisterNetEvent("punicao:saveplayercoordsandclothes",function(playerCoords)
    local Passport = vRP.Passport(source)
    local playerClothes = vRP.UserData(2, "Clothings")
    playerClothes = json.encode(playerClothes)
    vRP.Query("punishment/setCoordsAndClothes", { 
        coords = playerCoords,
        clothes = playerClothes,
        passport = Passport
     })
end)

RegisterNetEvent("punicao:applyPunishmentClothes",function(ped)
    local source = source
    local playerModel = vRP.ModelPlayer(ped)
    TriggerClientEvent("skinshop:Apply", source, Preset[playerModel])
end)

RegisterNetEvent("punicao:updatePunish",function()
    updatePunish(source)
end)

RegisterNetEvent("punicao:increasePunishment",function()
    increasePunishment()
end)

RegisterNetEvent("punicao:reviveplayer",function()
    revivePlayer(source)
end)

function updatePunish(source)
    local Passport = vRP.Passport(source)
    local IsInPunishment,poopsLeft = verifyPunishment(Passport)
    if IsInPunishment and poopsLeft  > 0 then 
        vRP.Query("punishment/updatePoops", { 
            poops = poopsLeft - 1 , 
            passport = Passport
         })
        TriggerClientEvent("Notify", source, "amarelo", "Faltam "..poopsLeft.." cocos para você ser liberado.", "Atenção", 5000)
    else
        finishPunishment(source)
    end
end

function finishPunishment(source)
    local Passport = vRP.Passport(source)
    local playerOriginalData = vRP.Query("punishment/getCoordsAndClothes", { passport = Passport })
    TriggerClientEvent("punicao:finishPunishment",source,playerOriginalData)
    vRP.Query("punishment/deletePunishment", { passport = Passport })
end


function verifyPunishment(PassportPlayerToPunish)
    local Passport = PassportPlayerToPunish
    local source = vRP.Source(Passport)
    local result = vRP.Query("punishment/getPoops", { passport = Passport })
    if #result ~= 0 and result[1].poops > 0 then 
        return true , result[1].poops
    else
        return false
    end
end

function startPunishment(source)
    TriggerClientEvent('punicao:startPunishment', source)
end

function registerPunishment(PassportPlayerToPunish,Poops)
    local Passport = PassportPlayerToPunish
    local source = vRP.Source(Passport)
    local Ped = GetPlayerPed(source) 
    vRP.Query("punishment/registerPunishment", { 
        passport = Passport ,
        poops = Poops  
    })
    startPunishment(source)
end

function increasePunishment()
    local Passport = vRP.Passport(source)
    local result = vRP.Query("punishment/getPoops", { 
        passport = Passport
     })
    
    local poopsIncreased = result[1].poops + 15
    vRP.Query("punishment/updatePoops", { 
        poops = poopsIncreased ,
        passport = Passport
     })

end

function revivePlayer(source)
    vRP.Revive(source, 125)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PRESET DE ROUPAS
-----------------------------------------------------------------------------------------------------------------------------------------
Preset = {
    ["mp_m_freemode_01"] = {
        ["hat"] = { item = 2, texture = 0 }, --chapeu
        ["pants"] = { item = 120, texture = 0 }, --calça
        ["vest"] = { item = 0, texture = 0 }, --colete
        ["bracelet"] = { item = -1, texture = 0 },
        ["backpack"] = { item = 0, texture = 0 },--mochila
        ["decals"] = { item = -1, texture = 0 },
        ["mask"] = { item = 0, texture = 0 },
        ["shoes"] = { item = 71, texture = 0 }, ---sapatos
        ["tshirt"] = { item = 15, texture = 0 }, --camisa
        ["torso"] = { item = 352, texture = 0 }, --jaqueta
        ["accessory"] = { item = 0, texture = 0 },
        ["watch"] = { item = -1, texture = 0 },
        ["arms"] = { item = 4, texture = 0 },
        ["glass"] = { item = 24, texture = 0 },
        ["ear"] = { item = -1, texture = 0 }
    },
    ["mp_f_freemode_01"] = {
        ["hat"] = { item = -1, texture = 0 }, --chapeu
        ["pants"] = { item = 38, texture = 0 }, --calça
        ["vest"] = { item = 14, texture = 0 }, --colete
        ["bracelet"] = { item = -1, texture = 0 },
        ["backpack"] = { item = 0, texture = 0 },--mochila
        ["decals"] = { item = -1, texture = 0 },
        ["mask"] = { item = 0, texture = 0 },
        ["shoes"] = { item = 25, texture = 0 }, ---sapatos
        ["tshirt"] = { item = 15, texture = 0 }, --camisa
        ["torso"] = { item = 59, texture = 0 }, --jaqueta
        ["accessory"] = { item = 1, texture = 0 },
        ["watch"] = { item = -1, texture = 0 },
        ["arms"] = { item = 0, texture = 0 },
        ["glass"] = { item = 0, texture = 0 },
        ["ear"] = { item = -1, texture = 0 }
    }
}
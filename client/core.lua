local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPS = Tunnel.getInterface("vRP")

local punishAreaCoords = vec3(175.28,-968.07,29.62)

RegisterNetEvent("punicao:startPunishment", function()
    startPunishment()
    isCleaning = true
    startVerificationThread()
end)

RegisterNetEvent("punicao:finishPunishment",function(playerOriginalData)
    local playerClothes = json.decode(playerOriginalData[1].clothes)
    local playerCoords = json.decode(playerOriginalData[1].playercoords)
    finishPunishment(playerClothes,playerCoords)

end)

function startPunishment()
    local Ped = PlayerPedId()
    savePlayerCoordsAndClothes(Ped)
    TriggerEvent("Notify", "amarelo", "Você foi punido e será levado para a área de punição.", false, 5000)
    teleportPlayerToPunishArea()
    applyPunishmentClothes()
    activatePoops()
end

function finishPunishment(playerClothes,playerCoords)
    LocalPlayer["state"]["Cleaning"] = false
    TriggerEvent("Notify", "verde", "Você pagou sua punição e agora está liberado.", false, 5000)
    isCleaning = false
    setPlayerOriginalCoordsAndClothes(playerClothes,playerCoords)
    deleteAllProps()
end

function savePlayerCoordsAndClothes(Ped)
    local playerCoords = json.encode(GetEntityCoords(Ped))
    TriggerServerEvent("punicao:saveplayercoordsandclothes", playerCoords)
end

function teleportPlayerToPunishArea()
    local Ped = PlayerPedId()
    Wait(5000)
    DoScreenFadeOut(1000)
    Wait(1000)
    DoScreenFadeIn(1000)
    SetEntityCoords(Ped,punishAreaCoords)
end

function applyPunishmentClothes()
    local ped = PlayerPedId()
    TriggerServerEvent("punicao:applyPunishmentClothes",ped)
end


function updatePunish()
    TriggerServerEvent("punicao:updatePunish")
end

function needToCleanBroom()
    local broomIsNotClean = true
    local boxCoords = GetEntityCoords(boxObject)

    local ped = PlayerPedId()
    
    while broomIsNotClean do 
        local pedCoords = GetEntityCoords(ped)
        local distance = #(pedCoords - boxCoords)
        if distance < 1.5 then 
            DrawText3D(boxCoords,"PRESSIONE ~g~ E ~w~ PARA LIMPAR")
            if IsControlJustPressed(0,38) then 
                playAnimPoopCleaning()
                broomIsNotClean = false
            end
        elseif distance < 20 then 
            DrawText3D(boxCoords,"PRESSIONE ~r~ E ~w~ PARA LIMPAR")
        end
        Wait(0)
    end
    broomCharges = 4
end

function setPlayerOriginalCoordsAndClothes(playerClothes,playerCoords)
    local ped = PlayerPedId()
    DoScreenFadeOut(1000)
    Wait(1000)
    SetEntityCoords(ped,playerCoords.x,playerCoords.y,playerCoords.z)
    DoScreenFadeIn(1000)
    TriggerEvent("skinshop:Apply",playerClothes)
end

function deleteAllProps()
    CreateThread(function()
        if #(poopsCreated) > 0 then 
            for i,poop in ipairs(poopsCreated) do 
                removePoop(i,entity)
            end
        end

        local GamePool = GetGamePool("CObject")
        for _,entity in ipairs(GamePool) do
            local entityName = GetEntityArchetypeName(entity)
            if entityName == "prop_big_shit_02" or entityName == "prop_box_wood05b" then 
                SetEntityAsMissionEntity(entity, true, true)
                DeleteObject(entity)
            end
        end
    end)
end



function startVerificationThread()
    CreateThread(function()
        local triedToScape = 0
        while isCleaning do             
            local Ped = PlayerPedId()
            local PedHealth = GetEntityHealth(Ped)
            local MaxHealth = GetEntityMaxHealth(Ped)
            print(PedHealth)
            if PedHealth <= 100 then 
                Wait(5000)
                TriggerServerEvent("punicao:reviveplayer")
                TriggerEvent("Notify", "verde", "Você sofreu um acidente de trabalho, mas a ambulância lhe socorreu.", false, 7000)
            end

            local PedCoords = GetEntityCoords(Ped)
            local distance = #(PedCoords - punishAreaCoords)

            if distance >= 150 and triedToScape == 0 then 
                TriggerEvent("Notify", "amarelo", "Você tentou escapar da punição. Se tentar mais uma vez, sofrerá mais punição.", false, 7000)
                triedToScape = triedToScape + 1
                teleportPlayerToPunishArea()
            elseif distance >= 150 and triedToScape == 1 then 
                TriggerEvent("Notify", "amarelo", "Você tentou escapar da punição outra vez e, por isso, aumentará sua pena.", false, 7000)
                teleportPlayerToPunishArea()
                TriggerServerEvent("punicao:increasePunishment")
            end
            Wait(3000)
        end
    end)
end
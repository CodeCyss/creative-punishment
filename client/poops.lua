LocalPlayer["state"]:set("Cleaning", false, false)
POOPS_COORDS = {
    vec3(163.14,-987.98,30.09),
    vec3(161.02,-979.66,30.09),
    vec3(155.66,-978.0,30.09),
    vec3(174.78,-979.51,30.03),
    vec3(177.63,-989.11,30.09)
}

poopsCreated ={}

function activatePoops()
    LocalPlayer["state"]["Cleaning"] = true
    boxObject = createBox()
    createPoops()
    startCleaningProcess()
end

function createPoops()
    for _,cds in ipairs(POOPS_COORDS) do
        local poop = CreateObject(GetHashKey("prop_big_shit_02"), cds, false, true)
        if poop then 
            table.insert(poopsCreated,{
                entity = poop ,
                coords = cds
            })
            
            FreezeEntityPosition(poop, true)
            PlaceObjectOnGroundProperly(poop)
            SetModelAsNoLongerNeeded("prop_big_shit_02")
        end
    end
end

function createBox()
    local boxCoords = vec3(171.2,-993.13,30.09)
    local boxModel = GetHashKey("prop_box_wood05b")

    RequestModel(boxModel)
    while not HasModelLoaded(boxModel) do 
        Wait(100)
    end 
    local boxObject = CreateObject(boxModel,boxCoords, false, true) 

    SetEntityHeading(boxObject, 68.0)
    PlaceObjectOnGroundProperly(boxObject)
    FreezeEntityPosition(boxObject, true)
    return (boxObject)
end

function startCleaningProcess()
    CreateThread(function()
        local ped = PlayerPedId()
        broomCharges = 4
        while LocalPlayer["state"]["Cleaning"] do 
            for i,poop in ipairs(poopsCreated) do
                local pedCoords = GetEntityCoords(ped)
                local distance = #(pedCoords - poop.coords) 
                if broomCharges > 0 then 
                    if distance < 10 and distance >= 1.5 then 
                       DrawText3D(poop.coords,"~r~COLETAR")
                    elseif distance < 1.5 then
                        DrawText3D(poop.coords,"PRESSIONE ~g~ E ~w~ PARA COLETAR")
                        if IsControlJustPressed(0,38) then
                            playAnimPoopCleaning()
                            removePoop(i,poop.entity)
                            updatePunish()
                            broomCharges = broomCharges - 1
                            print(broomCharges)
                        end
                    end
                else
                    needToCleanBroom()
                end
            end
            Wait(0)
        end

    end)
end

function playAnimPoopCleaning()
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    local Dict = "amb@world_human_janitor@male@idle_a"
    local Anim = "idle_a"
    local Prop = "prop_tool_broom"
    vRP.CreateObjects(Dict,Anim,Prop,49, 28422)
    
    LocalPlayer["state"]["Commands"] = true
    LocalPlayer["state"]["Cancel"] = true
    
    TriggerEvent("Progress", "Limpando" ,(5000))
    Wait(5000)
    
    LocalPlayer["state"]["Commands"] = false
    LocalPlayer["state"]["Cancel"] = false
    vRP.Destroy()
    FreezeEntityPosition(ped, false)
end

function removePoop(i,entity)
    SetEntityAsMissionEntity(entity, true, true)
    DeleteObject(entity)
    table.remove(poopsCreated,i)

    if LocalPlayer["state"]["Cleaning"] and #poopsCreated <= 0 then 
        createPoops()
    end

end



-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWTEXT3D
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawText3D(Coords,Text)
	local onScreen,x,y = World3dToScreen2d(Coords["x"],Coords["y"],Coords["z"]-0.2)

	if onScreen then
		SetTextFont(4)
		SetTextCentre(true)
		SetTextProportional(1)
		SetTextScale(0.35,0.35)
		SetTextColour(255,255,255,200)

		SetTextEntry("STRING")
		AddTextComponentString(Text)
		EndTextCommandDisplayText(x,y)

	end
end
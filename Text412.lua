getgenv().AUTO_EQUIP = not getgenv().AUTO_EQUIP

if not getgenv().AUTO_EQUIP then
    return
end

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local backpack = player:WaitForChild("Backpack")

local minEnergy = 100
local maxEnergy = 125

--------------------------------------------------
-- FUNCIONES
--------------------------------------------------

local function getEnergy()
    local modelo = workspace:FindFirstChild(player.Name)
    if not modelo then return end

    local charData = modelo:FindFirstChild("CharacterData")
    if not charData then return end

    local energy = charData:FindFirstChild("Energy")
    if energy and energy:IsA("NumberValue") then
        return energy.Value
    end
end

local function isToolValid(tool)
    if not tool:IsA("Tool") then return false end

    local stats = tool:FindFirstChild("ToolStats")
    if not stats then return false end

    local thirst = stats:FindFirstChild("ThirstRestore")
    local hunger = stats:FindFirstChild("HungerRestore")

    if not (thirst or hunger) then return false end

    local restore = 0
    if thirst then restore = thirst.Value end
    if hunger then restore = hunger.Value end

    local energy = getEnergy()

    if energy and energy <= minEnergy and (energy + restore <= maxEnergy) then
        return true
    end
end

-- 🔥 Ver si ya tienes una tool válida equipada
local function hasValidEquipped()
    for _, tool in ipairs(character:GetChildren()) do
        if isToolValid(tool) then
            return true
        end
    end
    return false
end

--------------------------------------------------
-- LOOP
--------------------------------------------------

task.spawn(function()
    while getgenv().AUTO_EQUIP do

        local energy = getEnergy()

        if energy and energy <= minEnergy then

            -- 🔥 Solo si NO tienes una equipada válida
            if not hasValidEquipped() then

                for _, tool in ipairs(backpack:GetChildren()) do
                    if isToolValid(tool) then
                        tool.Parent = character
                        break
                    end
                end

            end

        end

        task.wait(1)
    end
end)

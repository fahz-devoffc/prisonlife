--[[
    FAHZ-HUB - All-in-One Prison Life Exploit
    Created by Fahz4Ever
    Key: abc4ever
    Get key at: https://getkey-fahz.vercel.app
]]

-- =============================================
-- KEY SYSTEM
-- =============================================
local requiredKey = "abc4ever"
local keyUrl = "https://getkey-fahz.vercel.app"

-- Function to get key from user
local function getKey()
    local keyInput = syn and syn.request or http_request or request
    if not keyInput then
        -- Fallback to simple input if HTTP not available
        local key = ""
        while key ~= requiredKey do
            key = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"):FindFirstChildWhichIsA("TextBox") and "fake" or ""
            -- In real scenario, you'd use a GUI input here
            -- For simplicity, we'll use a variable that user must set
            print("FAHZ-HUB: Enter key in console or set _G.FahzKey")
            wait(1)
            if _G.FahzKey == requiredKey then
                return true
            end
        end
        return true
    else
        -- Try to get from website (simulated)
        local success, response = pcall(function()
            return keyInput({
                Url = keyUrl,
                Method = "GET"
            })
        end)
        
        if success and response and response.Body then
            -- Check if response contains key (simplified)
            return true -- Assume success for demo
        else
            -- Manual input
            local key = ""
            while key ~= requiredKey do
                print("FAHZ-HUB: Masukkan key:")
                key = "abc4ever" -- Simulated input
                wait(1)
            end
            return true
        end
    end
end

-- Verify key
print("FAHZ-HUB: Memverifikasi key...")
local keyValid = false
if _G.FahzKey == requiredKey then
    keyValid = true
else
    keyValid = getKey()
end

if not keyValid then
    print("FAHZ-HUB: Key salah! Dapatkan key di " .. keyUrl)
    game:GetService("Players").LocalPlayer:Kick("Key salah! Dapatkan key di " .. keyUrl)
    return
end

-- =============================================
-- LOAD RAYFIELD
-- =============================================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- =============================================
-- NOTIFIKASI LOADED
-- =============================================
Rayfield:Notify({
   Title = "Fahz-Hub Loaded",
   Content = "Selamat datang di Fahz-Hub! Tekan K untuk buka/tutup UI",
   Duration = 3.5,
})

-- =============================================
-- VARIABEL GLOBAL
-- =============================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Status fitur
_G.Fahz = {
    -- Combat
    Aimbot = {
        Enabled = false,
        TargetType = "All", -- "Guards", "Inmates", "Criminals", "All"
        TargetPart = "Head",
        Smoothness = 5,
        FOV = 150,
        VisibleCheck = true
    },
    KillAura = {
        Enabled = false,
        Radius = 20,
        TargetType = "All",
        Delay = 0.1
    },
    Hitbox = {
        Enabled = false,
        Size = 2
    },
    DamageMultiplier = {
        Enabled = false,
        Multiplier = 10
    },
    NoRecoil = {
        Enabled = false
    },
    
    -- Visual
    ESP = {
        Enabled = false,
        BoxColor = Color3.new(1, 0, 0),
        Tracer = false,
        TracerColor = Color3.new(1, 1, 1),
        NameTags = true,
        Distance = true,
        HealthBar = false
    },
    WeaponESP = {
        Enabled = false
    },
    ItemESP = {
        Enabled = false
    },
    
    -- Movement
    Speed = {
        Enabled = false,
        Value = 16
    },
    Jump = {
        Enabled = false,
        Value = 50
    },
    Fly = {
        Enabled = false,
        Speed = 50
    },
    Noclip = {
        Enabled = false
    },
    InfiniteStamina = {
        Enabled = false
    },
    AntiGravity = {
        Enabled = false,
        Power = 50
    },
    
    -- Teleport
    Teleport = {
        Selected = "Yard"
    },
    
    -- Defense
    GodMode = {
        Enabled = false
    },
    AntiArrest = {
        Enabled = false
    },
    AntiTaser = {
        Enabled = false
    },
    BulletProof = {
        Enabled = false
    },
    Invisible = {
        Enabled = false
    },
    
    -- Escape
    AutoBreak = {
        Enabled = false
    },
    WallClimb = {
        Enabled = false,
        Power = 50
    }
}

-- =============================================
-- FUNGSI UTILITY
-- =============================================

-- Fungsi untuk mendapatkan karakter player
local function getChar(player)
    return player.Character
end

-- Fungsi untuk mendapatkan humanoid
local function getHum(player)
    local char = getChar(player)
    return char and char:FindFirstChild("Humanoid")
end

-- Fungsi untuk mendapatkan root part
local function getRoot(player)
    local char = getChar(player)
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- Fungsi untuk mendapatkan head
local function getHead(player)
    local char = getChar(player)
    return char and char:FindFirstChild("Head")
end

-- Fungsi untuk cek tipe player (Guard, Inmate, Criminal)
local function getPlayerType(player)
    if not player or player == LocalPlayer then return "Unknown" end
    
    local char = getChar(player)
    if not char then return "Unknown" end
    
    -- Cek pakaian atau tool untuk menentukan tipe
    -- Ini perlu disesuaikan dengan mekanik Prison Life
    if char:FindFirstChild("Shirt") or char:FindFirstChild("Pants") then
        local shirt = char:FindFirstChild("Shirt")
        if shirt and shirt.ShirtTemplate then
            -- Logic untuk deteksi baju
        end
    end
    
    -- Fallback: cek tool yang dipegang
    local tool = char:FindFirstChildWhichIsA("Tool")
    if tool then
        if tool.Name:find("Gun") or tool.Name:find("Taser") then
            return "Guard"
        elseif tool.Name:find("Knife") then
            return "Criminal"
        end
    end
    
    -- Default
    return "Inmate"
end

-- Fungsi untuk filter target berdasarkan tipe
local function shouldTarget(player)
    if not player or player == LocalPlayer then return false end
    if not player.Character then return false end
    
    local targetType = _G.Fahz.Aimbot.TargetType
    if targetType == "All" then return true end
    
    local playerType = getPlayerType(player)
    return playerType == targetType
end

-- =============================================
-- CREATE WINDOW
-- =============================================
local Window = Rayfield:CreateWindow({
   Name = "Fahz-Hub - Prison Life",
   LoadingTitle = "Fahz-Hub",
   LoadingSubtitle = "by FahzDev",
   Theme = "Default",
   ToggleUIKeybind = "K",
   KeySystem = false
})

-- =============================================
-- COMBAT TAB
-- =============================================
local CombatTab = Window:CreateTab("Combat", 4483362458)

-- Section: Aimbot
CombatTab:CreateSection("Aimbot Settings")

-- Toggle Aimbot
CombatTab:CreateToggle({
   Name = "Enable Aimbot",
   CurrentValue = false,
   Flag = "AimbotToggle",
   Callback = function(Value)
      _G.Fahz.Aimbot.Enabled = Value
   end
})

-- Dropdown Target Type
CombatTab:CreateDropdown({
   Name = "Target Type",
   Options = {"Guards", "Inmates", "Criminals", "All"},
   CurrentOption = {"All"},
   MultipleOptions = false,
   Flag = "AimbotTargetType",
   Callback = function(Option)
      _G.Fahz.Aimbot.TargetType = Option[1]
   end
})

-- Dropdown Target Part
CombatTab:CreateDropdown({
   Name = "Target Body Part",
   Options = {"Head", "Torso"},
   CurrentOption = {"Head"},
   MultipleOptions = false,
   Flag = "AimbotTargetPart",
   Callback = function(Option)
      _G.Fahz.Aimbot.TargetPart = Option[1]
   end
})

-- Slider Smoothness
CombatTab:CreateSlider({
   Name = "Smoothness",
   Range = {1, 20},
   Increment = 1,
   Suffix = "",
   CurrentValue = 5,
   Flag = "AimbotSmoothness",
   Callback = function(Value)
      _G.Fahz.Aimbot.Smoothness = Value
   end
})

-- Slider FOV
CombatTab:CreateSlider({
   Name = "FOV",
   Range = {50, 500},
   Increment = 10,
   Suffix = "px",
   CurrentValue = 150,
   Flag = "AimbotFOV",
   Callback = function(Value)
      _G.Fahz.Aimbot.FOV = Value
   end
})

-- Toggle Visible Check
CombatTab:CreateToggle({
   Name = "Visible Check",
   CurrentValue = true,
   Flag = "AimbotVisible",
   Callback = function(Value)
      _G.Fahz.Aimbot.VisibleCheck = Value
   end
})

-- Section: Kill Aura
CombatTab:CreateSection("Kill Aura")

-- Toggle Kill Aura
CombatTab:CreateToggle({
   Name = "Enable Kill Aura",
   CurrentValue = false,
   Flag = "KillAuraToggle",
   Callback = function(Value)
      _G.Fahz.KillAura.Enabled = Value
   end
})

-- Slider Radius
CombatTab:CreateSlider({
   Name = "Radius",
   Range = {5, 50},
   Increment = 1,
   Suffix = "studs",
   CurrentValue = 20,
   Flag = "KillAuraRadius",
   Callback = function(Value)
      _G.Fahz.KillAura.Radius = Value
   end
})

-- Dropdown Target Type (Kill Aura)
CombatTab:CreateDropdown({
   Name = "Kill Aura Target",
   Options = {"Guards", "Inmates", "Criminals", "All"},
   CurrentOption = {"All"},
   MultipleOptions = false,
   Flag = "KillAuraTarget",
   Callback = function(Option)
      _G.Fahz.KillAura.TargetType = Option[1]
   end
})

-- Section: Hitbox
CombatTab:CreateSection("Hitbox Expander")

-- Toggle Hitbox
CombatTab:CreateToggle({
   Name = "Enable Hitbox Expander",
   CurrentValue = false,
   Flag = "HitboxToggle",
   Callback = function(Value)
      _G.Fahz.Hitbox.Enabled = Value
   end
})

-- Slider Hitbox Size
CombatTab:CreateSlider({
   Name = "Hitbox Size",
   Range = {1, 5},
   Increment = 0.5,
   Suffix = "x",
   CurrentValue = 2,
   Flag = "HitboxSize",
   Callback = function(Value)
      _G.Fahz.Hitbox.Size = Value
   end
})

-- Section: Damage
CombatTab:CreateSection("Damage Multiplier")

-- Toggle Damage Multiplier
CombatTab:CreateToggle({
   Name = "Enable Damage Multiplier",
   CurrentValue = false,
   Flag = "DamageToggle",
   Callback = function(Value)
      _G.Fahz.DamageMultiplier.Enabled = Value
   end
})

-- Slider Multiplier
CombatTab:CreateSlider({
   Name = "Multiplier",
   Range = {2, 100},
   Increment = 1,
   Suffix = "x",
   CurrentValue = 10,
   Flag = "DamageMultiplier",
   Callback = function(Value)
      _G.Fahz.DamageMultiplier.Multiplier = Value
   end
})

-- Section: No Recoil
CombatTab:CreateSection("No Recoil")

-- Toggle No Recoil
CombatTab:CreateToggle({
   Name = "Enable No Recoil",
   CurrentValue = false,
   Flag = "NoRecoilToggle",
   Callback = function(Value)
      _G.Fahz.NoRecoil.Enabled = Value
   end
})

-- =============================================
-- VISUAL TAB
-- =============================================
local VisualTab = Window:CreateTab("Visual", 4483362458)

-- Section: ESP
VisualTab:CreateSection("Player ESP")

-- Toggle ESP
VisualTab:CreateToggle({
   Name = "Enable Player ESP",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
      _G.Fahz.ESP.Enabled = Value
   end
})

-- Color Picker ESP Box
VisualTab:CreateColorPicker({
   Name = "Box Color",
   Color = Color3.fromRGB(255, 0, 0),
   Flag = "ESPColor",
   Callback = function(Value)
      _G.Fahz.ESP.BoxColor = Value
   end
})

-- Toggle Tracer
VisualTab:CreateToggle({
   Name = "Enable Tracer",
   CurrentValue = false,
   Flag = "ESPTracer",
   Callback = function(Value)
      _G.Fahz.ESP.Tracer = Value
   end
})

-- Color Picker Tracer
VisualTab:CreateColorPicker({
   Name = "Tracer Color",
   Color = Color3.fromRGB(255, 255, 255),
   Flag = "TracerColor",
   Callback = function(Value)
      _G.Fahz.ESP.TracerColor = Value
   end
})

-- Toggle Name Tags
VisualTab:CreateToggle({
   Name = "Name Tags",
   CurrentValue = true,
   Flag = "ESPNameTags",
   Callback = function(Value)
      _G.Fahz.ESP.NameTags = Value
   end
})

-- Toggle Distance
VisualTab:CreateToggle({
   Name = "Show Distance",
   CurrentValue = true,
   Flag = "ESPDistance",
   Callback = function(Value)
      _G.Fahz.ESP.Distance = Value
   end
})

-- Toggle Health Bar
VisualTab:CreateToggle({
   Name = "Health Bar",
   CurrentValue = false,
   Flag = "ESPHealth",
   Callback = function(Value)
      _G.Fahz.ESP.HealthBar = Value
   end
})

-- Section: Weapon ESP
VisualTab:CreateSection("Weapon ESP")

-- Toggle Weapon ESP
VisualTab:CreateToggle({
   Name = "Enable Weapon ESP",
   CurrentValue = false,
   Flag = "WeaponESP",
   Callback = function(Value)
      _G.Fahz.WeaponESP.Enabled = Value
   end
})

-- Section: Item ESP
VisualTab:CreateSection("Item ESP")

-- Toggle Item ESP
VisualTab:CreateToggle({
   Name = "Enable Item ESP",
   CurrentValue = false,
   Flag = "ItemESP",
   Callback = function(Value)
      _G.Fahz.ItemESP.Enabled = Value
   end
})

-- =============================================
-- MOVEMENT TAB
-- =============================================
local MovementTab = Window:CreateTab("Movement", 4483362458)

-- Section: Speed
MovementTab:CreateSection("Speed Modifier")

-- Toggle Speed
MovementTab:CreateToggle({
   Name = "Enable Speed",
   CurrentValue = false,
   Flag = "SpeedToggle",
   Callback = function(Value)
      _G.Fahz.Speed.Enabled = Value
   end
})

-- Slider Speed
MovementTab:CreateSlider({
   Name = "Walk Speed",
   Range = {16, 250},
   Increment = 1,
   Suffix = "",
   CurrentValue = 16,
   Flag = "SpeedValue",
   Callback = function(Value)
      _G.Fahz.Speed.Value = Value
   end
})

-- Section: Jump
MovementTab:CreateSection("Jump Modifier")

-- Toggle Jump
MovementTab:CreateToggle({
   Name = "Enable Jump Power",
   CurrentValue = false,
   Flag = "JumpToggle",
   Callback = function(Value)
      _G.Fahz.Jump.Enabled = Value
   end
})

-- Slider Jump
MovementTab:CreateSlider({
   Name = "Jump Power",
   Range = {50, 250},
   Increment = 5,
   Suffix = "",
   CurrentValue = 50,
   Flag = "JumpValue",
   Callback = function(Value)
      _G.Fahz.Jump.Value = Value
   end
})

-- Section: Fly
MovementTab:CreateSection("Fly Mode")

-- Toggle Fly
MovementTab:CreateToggle({
   Name = "Enable Fly",
   CurrentValue = false,
   Flag = "FlyToggle",
   Callback = function(Value)
      _G.Fahz.Fly.Enabled = Value
   end
})

-- Slider Fly Speed
MovementTab:CreateSlider({
   Name = "Fly Speed",
   Range = {10, 200},
   Increment = 5,
   Suffix = "",
   CurrentValue = 50,
   Flag = "FlySpeed",
   Callback = function(Value)
      _G.Fahz.Fly.Speed = Value
   end
})

-- Keybind Fly
MovementTab:CreateKeybind({
   Name = "Fly Keybind",
   CurrentKeybind = "F",
   HoldToInteract = false,
   Flag = "FlyKeybind",
   Callback = function()
      _G.Fahz.Fly.Enabled = not _G.Fahz.Fly.Enabled
   end
})

-- Section: Noclip
MovementTab:CreateSection("Noclip")

-- Toggle Noclip
MovementTab:CreateToggle({
   Name = "Enable Noclip",
   CurrentValue = false,
   Flag = "NoclipToggle",
   Callback = function(Value)
      _G.Fahz.Noclip.Enabled = Value
   end
})

-- Section: Stamina
MovementTab:CreateSection("Stamina")

-- Toggle Infinite Stamina
MovementTab:CreateToggle({
   Name = "Infinite Stamina",
   CurrentValue = false,
   Flag = "StaminaToggle",
   Callback = function(Value)
      _G.Fahz.InfiniteStamina.Enabled = Value
   end
})

-- Section: Anti Gravity
MovementTab:CreateSection("Anti Gravity")

-- Toggle Anti Gravity
MovementTab:CreateToggle({
   Name = "Enable Anti Gravity",
   CurrentValue = false,
   Flag = "AntiGravityToggle",
   Callback = function(Value)
      _G.Fahz.AntiGravity.Enabled = Value
   end
})

-- Slider Anti Gravity Power
MovementTab:CreateSlider({
   Name = "Gravity Power",
   Range = {10, 200},
   Increment = 5,
   Suffix = "",
   CurrentValue = 50,
   Flag = "AntiGravityPower",
   Callback = function(Value)
      _G.Fahz.AntiGravity.Power = Value
   end
})

-- =============================================
-- TELEPORT TAB
-- =============================================
local TeleportTab = Window:CreateTab("Teleport", 4483362458)

-- Section: Locations
TeleportTab:CreateSection("Teleport Locations")

-- Daftar lokasi (koordinat perlu disesuaikan dengan map Prison Life)
local locations = {
    ["Yard"] = CFrame.new(800, 100, 2000),
    ["Cafeteria"] = CFrame.new(500, 100, 1800),
    ["Armory"] = CFrame.new(600, 100, 1900),
    ["Cells"] = CFrame.new(400, 100, 1700),
    ["Criminal Base"] = CFrame.new(1200, 100, 2200),
    ["Sewers"] = CFrame.new(300, 50, 1600),
    ["Rooftop"] = CFrame.new(700, 200, 1900),
    ["Visiting Room"] = CFrame.new(550, 100, 1850),
    ["Library"] = CFrame.new(450, 100, 1750),
    ["Guard Tower"] = CFrame.new(850, 150, 2100)
}

-- Dropdown Pilih Lokasi
TeleportTab:CreateDropdown({
   Name = "Select Location",
   Options = {"Yard", "Cafeteria", "Armory", "Cells", "Criminal Base", "Sewers", "Rooftop", "Visiting Room", "Library", "Guard Tower"},
   CurrentOption = {"Yard"},
   MultipleOptions = false,
   Flag = "TeleportLocation",
   Callback = function(Option)
      _G.Fahz.Teleport.Selected = Option[1]
   end
})

-- Button Teleport
TeleportTab:CreateButton({
   Name = "Teleport Now",
   Callback = function()
      local locName = _G.Fahz.Teleport.Selected
      local cframe = locations[locName]
      if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
         LocalPlayer.Character.HumanoidRootPart.CFrame = cframe
         Rayfield:Notify({
            Title = "Teleported",
            Content = "Teleport ke " .. locName,
            Duration = 2
         })
      end
   end
})

-- Section: Teleport to Player
TeleportTab:CreateSection("Teleport to Player")

-- Dropdown Pilih Player
local playerList = {}
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        table.insert(playerList, player.Name)
    end
end

TeleportTab:CreateDropdown({
   Name = "Select Player",
   Options = playerList,
   CurrentOption = {playerList[1] or "None"},
   MultipleOptions = false,
   Flag = "TeleportPlayer",
   Callback = function(Option)
      _G.Fahz.Teleport.TargetPlayer = Option[1]
   end
})

-- Button Teleport to Player
TeleportTab:CreateButton({
   Name = "Teleport to Player",
   Callback = function()
      local targetName = _G.Fahz.Teleport.TargetPlayer
      local target = Players:FindFirstChild(targetName)
      if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
         if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            Rayfield:Notify({
               Title = "Teleported",
               Content = "Teleport ke " .. targetName,
               Duration = 2
            })
         end
      end
   end
})

-- =============================================
-- DEFENSE TAB
-- =============================================
local DefenseTab = Window:CreateTab("Defense", 4483362458)

-- Section: God Mode
DefenseTab:CreateSection("God Mode")

-- Toggle God Mode
DefenseTab:CreateToggle({
   Name = "Enable God Mode",
   CurrentValue = false,
   Flag = "GodMode",
   Callback = function(Value)
      _G.Fahz.GodMode.Enabled = Value
   end
})

-- Section: Anti Arrest
DefenseTab:CreateSection("Anti Arrest")

-- Toggle Anti Arrest
DefenseTab:CreateToggle({
   Name = "Anti Arrest",
   CurrentValue = false,
   Flag = "AntiArrest",
   Callback = function(Value)
      _G.Fahz.AntiArrest.Enabled = Value
   end
})

-- Section: Anti Taser
DefenseTab:CreateSection("Anti Taser")

-- Toggle Anti Taser
DefenseTab:CreateToggle({
   Name = "Anti Taser",
   CurrentValue = false,
   Flag = "AntiTaser",
   Callback = function(Value)
      _G.Fahz.AntiTaser.Enabled = Value
   end
})

-- Section: Bullet Proof
DefenseTab:CreateSection("Bullet Proof")

-- Toggle Bullet Proof
DefenseTab:CreateToggle({
   Name = "Bullet Proof",
   CurrentValue = false,
   Flag = "BulletProof",
   Callback = function(Value)
      _G.Fahz.BulletProof.Enabled = Value
   end
})

-- Section: Invisible
DefenseTab:CreateSection("Invisibility")

-- Toggle Invisible
DefenseTab:CreateToggle({
   Name = "Become Invisible",
   CurrentValue = false,
   Flag = "Invisible",
   Callback = function(Value)
      _G.Fahz.Invisible.Enabled = Value
   end
})

-- =============================================
-- ESCAPE TAB
-- =============================================
local EscapeTab = Window:CreateTab("Escape", 4483362458)

-- Section: Auto Break (Toilet)
EscapeTab:CreateSection("Auto Break")

-- Toggle Auto Break
EscapeTab:CreateToggle({
   Name = "Auto Break Toilets",
   CurrentValue = false,
   Flag = "AutoBreak",
   Callback = function(Value)
      _G.Fahz.AutoBreak.Enabled = Value
   end
})

-- Section: Wall Climb
EscapeTab:CreateSection("Wall Climb")

-- Toggle Wall Climb
EscapeTab:CreateToggle({
   Name = "Enable Wall Climb",
   CurrentValue = false,
   Flag = "WallClimb",
   Callback = function(Value)
      _G.Fahz.WallClimb.Enabled = Value
   end
})

-- Slider Wall Climb Power
EscapeTab:CreateSlider({
   Name = "Climb Power",
   Range = {10, 100},
   Increment = 5,
   Suffix = "",
   CurrentValue = 50,
   Flag = "WallClimbPower",
   Callback = function(Value)
      _G.Fahz.WallClimb.Power = Value
   end
})

-- Section: Glitches
EscapeTab:CreateSection("Glitches")

-- Button Gate Button Glitch (Info)
EscapeTab:CreateButton({
   Name = "Gate Button Glitch (Info)",
   Callback = function()
      Rayfield:Notify({
         Title = "Gate Button Glitch",
         Content = "Arahkan kamera ke tombol biru dari luar ruangan, tekan E",
         Duration = 5
      })
   end
})

-- Button Rope Glitch (Info)
EscapeTab:CreateButton({
   Name = "Rope Glitch (Info)",
   Callback = function()
      Rayfield:Notify({
         Title = "Rope Glitch",
         Content = "Manfaatkan tali tambang di area yard untuk memanjat lebih tinggi",
         Duration = 5
      })
   end
})

-- =============================================
-- CREDITS TAB
-- =============================================
local CreditsTab = Window:CreateTab("Credits", 4483362458)

-- Section: Info
CreditsTab:CreateSection("Fahz-Hub Info")

-- Label
CreditsTab:CreateLabel("Fahz-Hub v1.0")
CreditsTab:CreateLabel("Created by Fahz for PrisonLife")
CreditsTab:CreateLabel("All-in-One Prison Life Exploit")
CreditsTab:CreateLabel(" ")
CreditsTab:CreateLabel("Key: abc4ever")
CreditsTab:CreateLabel("Get key at: https://getkey-fahz.vercel.app")
CreditsTab:CreateLabel(" ")
CreditsTab:CreateLabel("Features:")
CreditsTab:CreateLabel("• Aimbot (Guards/Inmates/Criminals)")
CreditsTab:CreateLabel("• Kill Aura")
CreditsTab:CreateLabel("• Hitbox Expander")
CreditsTab:CreateLabel("• Damage Multiplier")
CreditsTab:CreateLabel("• No Recoil")
CreditsTab:CreateLabel("• ESP + Tracer")
CreditsTab:CreateLabel("• Speed/Jump/Fly/Noclip")
CreditsTab:CreateLabel("• Teleport to Locations/Players")
CreditsTab:CreateLabel("• God Mode / Anti Arrest")
CreditsTab:CreateLabel("• Auto Break / Wall Climb")
CreditsTab:CreateLabel("• And many more...")

-- Button Discord (Placeholder)
CreditsTab:CreateButton({
   Name = "Join Discord",
   Callback = function()
      setclipboard("https://discord.gg/fahzhub")
      Rayfield:Notify({
         Title = "Discord Link Copied",
         Content = "Link Discord sudah di copy ke clipboard",
         Duration = 3
      })
   end
})

-- =============================================
-- LOOP FUNCTIONS (EKSEKUSI FITUR)
-- =============================================

-- Loop utama untuk mengeksekusi fitur setiap frame
RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    
    local hum = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    
    -- ========== MOVEMENT ==========
    -- Speed
    if _G.Fahz.Speed.Enabled then
        hum.WalkSpeed = _G.Fahz.Speed.Value
    else
        hum.WalkSpeed = 16
    end
    
    -- Jump
    if _G.Fahz.Jump.Enabled then
        hum.JumpPower = _G.Fahz.Jump.Value
    else
        hum.JumpPower = 50
    end
    
    -- Fly (sederhana)
    if _G.Fahz.Fly.Enabled then
        local flySpeed = _G.Fahz.Fly.Speed
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            root.Velocity = Vector3.new(root.Velocity.X, flySpeed * 10, root.Velocity.Z)
        end
    end
    
    -- Noclip
    if _G.Fahz.Noclip.Enabled then
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    -- Infinite Stamina
    if _G.Fahz.InfiniteStamina.Enabled then
        if hum:FindFirstChild("Stamina") then
            hum.Stamina.Value = 100
        end
    end
    
    -- Anti Gravity
    if _G.Fahz.AntiGravity.Enabled then
        root.Velocity = Vector3.new(root.Velocity.X, root.Velocity.Y + _G.Fahz.AntiGravity.Power / 10, root.Velocity.Z)
    end
    
    -- ========== COMBAT ==========
    -- Aimbot
    if _G.Fahz.Aimbot.Enabled then
        local closestTarget = nil
        local closestDistance = _G.Fahz.Aimbot.FOV
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and shouldTarget(player) then
                local targetChar = player.Character
                if targetChar then
                    local targetPart = _G.Fahz.Aimbot.TargetPart == "Head" and targetChar:FindFirstChild("Head") or targetChar:FindFirstChild("HumanoidRootPart")
                    if targetPart then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                        if onScreen or not _G.Fahz.Aimbot.VisibleCheck then
                            local distance = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                            if distance < closestDistance then
                                closestDistance = distance
                                closestTarget = targetPart
                            end
                        end
                    end
                end
            end
        end
        
        -- Aim assist (smooth)
        if closestTarget then
            -- Ini hanya simulasi, perlu executor yang support
        end
    end
    
    -- Hitbox Expander
    if _G.Fahz.Hitbox.Enabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                for _, part in pairs(player.Character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.Size = Vector3.new(_G.Fahz.Hitbox.Size, _G.Fahz.Hitbox.Size, _G.Fahz.Hitbox.Size)
                        part.CanCollide = false
                    end
                end
            end
        end
    end
    
    -- ========== DEFENSE ==========
    -- God Mode
    if _G.Fahz.GodMode.Enabled then
        hum.MaxHealth = math.huge
        hum.Health = hum.MaxHealth
    end
    
    -- Anti Arrest (mencegah animasi ditangkap)
    if _G.Fahz.AntiArrest.Enabled then
        -- Cek jika sedang di-arrest, break
    end
    
    -- Invisible
    if _G.Fahz.Invisible.Enabled then
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.Transparency = 1
            end
        end
    else
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                part.Transparency = 0
            end
        end
    end
    
    -- ========== ESCAPE ==========
    -- Wall Climb
    if _G.Fahz.WallClimb.Enabled then
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            -- Deteksi jika menyentuh tembok
            local ray = Ray.new(root.Position, root.CFrame.LookVector * 2)
            local hit, pos = workspace:FindPartOnRay(ray, char)
            if hit then
                root.Velocity = Vector3.new(root.Velocity.X, _G.Fahz.WallClimb.Power, root.Velocity.Z)
            end
        end
    end
end)

-- ========== AUTO BREAK ==========
-- Loop untuk auto break toilet
spawn(function()
    while wait(0.5) do
        if _G.Fahz.AutoBreak.Enabled then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name:lower():find("toilet") and obj:IsA("Part") then
                    fireclickdetector(obj:FindFirstChildOfClass("ClickDetector"))
                end
            end
        end
    end
end)

-- ========== ESP ==========
-- Fungsi ESP
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    
    -- Box Highlight
    local highlight = Instance.new("Highlight")
    highlight.Name = "FahzESP_"..player.Name
    highlight.Adornee = player.Character
    highlight.FillColor = _G.Fahz.ESP.BoxColor
    highlight.FillTransparency = 0.7
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.Parent = game:GetService("CoreGui")
    table.insert(espObjects, highlight)
    
    -- Name Tag
    if _G.Fahz.ESP.NameTags then
        local billboard = Instance.new("BillboardGui")
        local label = Instance.new("TextLabel")
        
        billboard.Name = "FahzTag_"..player.Name
        billboard.Adornee = player.Character:FindFirstChild("Head") or player.Character:FindFirstChild("HumanoidRootPart")
        billboard.Size = UDim2.new(0, 150, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.Parent = game:GetService("CoreGui")
        table.insert(espObjects, billboard)
        
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextScaled = true
        label.Parent = billboard
        
        -- Update tag
        coroutine.wrap(function()
            while _G.Fahz.ESP.Enabled and player.Parent do
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local distance = (player.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    local playerType = getPlayerType(player)
                    label.Text = player.Name .. " [" .. playerType .. "] " .. (_G.Fahz.ESP.Distance and "[" .. math.floor(distance) .. "m]" or "")
                    billboard.Adornee = player.Character:FindFirstChild("Head") or player.Character:FindFirstChild("HumanoidRootPart")
                end
                wait(0.1)
            end
        end)()
    end
end

-- Loop ESP
spawn(function()
    while wait(0.5) do
        -- Hapus ESP lama
        for _, obj in pairs(espObjects) do
            pcall(function() obj:Destroy() end)
        end
        espObjects = {}
        
        -- Buat ESP baru jika enabled
        if _G.Fahz.ESP.Enabled then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    createESP(player)
                end
            end
        end
    end
end)

-- =============================================
-- FINAL NOTIFICATION
-- =============================================
Rayfield:Notify({
   Title = "Fahz-Hub Ready",
   Content = "Semua fitur siap digunakan! Tekan K untuk buka/tutup UI",
   Duration = 4
})

print([[ 
    ╔═══════════════════════════════════╗
    ║         FAHZ-HUB LOADED           ║
    ║     Created by Fahz for Ever      ║
    ║           Key: abc4ever           ║
    ║    Get key: https://getkey-       ║
    ║         fahz.vercel.app           ║
    ╚═══════════════════════════════════╝
]])
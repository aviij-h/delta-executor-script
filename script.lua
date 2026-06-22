-- ═══════════════════════════════════════════════════════════════
--  SPEED KEYBOARD ESCAPE - BUG BOUNTY SCANNER v5.0 PRO
--  Advanced Vulnerability Discovery & Live Network Analysis
--  Features: Remote Spy, Argument Analyzer, Anti-Cheat Detection
-- ═══════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- ═══════════════════════════════════════════════════════════════
--  ADVANCED DATABASE
-- ═══════════════════════════════════════════════════════════════

local VulnDB = {
    -- Static Scan Results
    RemoteEvents = {},
    RemoteFunctions = {},
    BindableEvents = {},
    TouchInterests = {},
    ValueObjects = {},
    ModuleScripts = {},
    ProximityPrompts = {},
    BodyMovers = {},
    ParticleEmitters = {},
    SoundObjects = {},
    ClickDetectors = {},
    Scripts = {},
    LocalScripts = {},
    
    -- LIVE NETWORK SPY
    LiveRemotes = {},        -- Remotes captured during gameplay
    RemotePatterns = {},     -- Argument patterns discovered
    NetworkLog = {},         -- Full network traffic log
    
    -- Anti-Cheat Detection
    AntiCheatModules = {},
    SuspiciousScripts = {},
    HeartbeatDetectors = {},
    
    -- Exploit Analysis
    Exploits = {},
    Warnings = {},
    Info = {},
    
    -- Session Data
    SessionStart = tick(),
    TotalPackets = 0
}

-- ═══════════════════════════════════════════════════════════════
--  LIVE REMOTE SPY SYSTEM (THE GAME CHANGER)
-- ═══════════════════════════════════════════════════════════════

local OriginalFireServer = nil
local OriginalInvokeServer = nil
local SpyActive = false

function StartRemoteSpy()
    if SpyActive then return end
    SpyActive = true
    
    -- Hook RemoteEvent:FireServer
    OriginalFireServer = Instance.new("RemoteEvent").FireServer
    local mt = getrawmetatable and getrawmetatable(game) or nil
    
    if mt then
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            
            if method == "FireServer" and self:IsA("RemoteEvent") then
                VulnDB.TotalPackets = VulnDB.TotalPackets + 1
                
                local logEntry = {
                    Type = "FireServer",
                    Remote = self,
                    RemoteName = self.Name,
                    ParentPath = self.Parent and self.Parent:GetFullName() or "Unknown",
                    Arguments = args,
                    ArgTypes = {},
                    ArgCount = #args,
                    Timestamp = tick(),
                    Stack = debug.traceback():sub(1, 500),
                    Caller = getcallingscript and getcallingscript() or nil
                }
                
                -- Analyze argument types
                for i, arg in ipairs(args) do
                    local argType = typeof(arg)
                    table.insert(logEntry.ArgTypes, argType)
                    
                    -- Store pattern for this remote
                    if not VulnDB.RemotePatterns[self.Name] then
                        VulnDB.RemotePatterns[self.Name] = {}
                    end
                    VulnDB.RemotePatterns[self.Name][argType] = (VulnDB.RemotePatterns[self.Name][argType] or 0) + 1
                end
                
                table.insert(VulnDB.NetworkLog, logEntry)
                table.insert(VulnDB.LiveRemotes, logEntry)
                
                -- Auto-detect suspicious patterns
                if #args > 0 then
                    local firstArg = args[1]
                    if typeof(firstArg) == "string" then
                        if firstArg:lower():match("admin") or firstArg:lower():match("give") or firstArg:lower():match("win") then
                            AddLog("CRITICAL", "🔥 SPY: Admin/Give Pattern Detected!", 
                                string.format("Remote: %s | Arg[1]: '%s' | Full Args: %s", 
                                self.Name, firstArg, HttpService:JSONEncode(args)), self)
                        end
                    end
                end
                
                -- Limit log size
                if #VulnDB.NetworkLog > 500 then
                    table.remove(VulnDB.NetworkLog, 1)
                end
            elseif method == "InvokeServer" and self:IsA("RemoteFunction") then
                VulnDB.TotalPackets = VulnDB.TotalPackets + 1
                
                table.insert(VulnDB.NetworkLog, {
                    Type = "InvokeServer",
                    Remote = self,
                    RemoteName = self.Name,
                    Arguments = args,
                    ArgTypes = {},
                    ArgCount = #args,
                    Timestamp = tick()
                })
            end
            
            return oldNamecall(self, ...)
        end)
        
        setreadonly(mt, true)
    else
        -- Fallback: Hook specific remotes
        AddLog("WARNING", "⚠️ getrawmetatable unavailable", "Using fallback spy method", nil)
    end
    
    AddLog("INFO", "🔴 LIVE REMOTE SPY ACTIVATED", "Capturing all network traffic...", nil)
end

function StopRemoteSpy()
    SpyActive = false
    AddLog("INFO", "🛑 REMOTE SPY STOPPED", "Network capture paused", nil)
end

-- ═══════════════════════════════════════════════════════════════
--  ARGUMENT ANALYZER - BUILDS SMART PAYLOADS
-- ═══════════════════════════════════════════════════════════════

function AnalyzeArguments(remoteName)
    local patterns = VulnDB.RemotePatterns[remoteName]
    if not patterns then return nil end
    
    local analysis = {
        MostCommonType = nil,
        TypeDistribution = {},
        SamplePayloads = {},
        VulnerabilityScore = 0
    }
    
    -- Find most common type
    local maxCount = 0
    for argType, count in pairs(patterns) do
        analysis.TypeDistribution[argType] = count
        if count > maxCount then
            maxCount = count
            analysis.MostCommonType = argType
        end
    end
    
    -- Generate sample payloads based on patterns
    for argType, count in pairs(patterns) do
        if argType == "string" then
            table.insert(analysis.SamplePayloads, {"test", "admin", "win", "give", "speed", "stage"})
        elseif argType == "number" then
            table.insert(analysis.SamplePayloads, {1, 999, 999999, -1, 0})
        elseif argType == "boolean" then
            table.insert(analysis.SamplePayloads, {true, false})
        elseif argType == "Vector3" then
            table.insert(analysis.SamplePayloads, {Vector3.new(0, 100, 0), Vector3.new(999, 999, 999)})
        elseif argType == "Instance" then
            table.insert(analysis.SamplePayloads, {LocalPlayer, HumanoidRootPart, Workspace})
        elseif argType == "CFrame" then
            table.insert(analysis.SamplePayloads, {CFrame.new(0, 100, 0), CFrame.new(999, 999, 999)})
        end
    end
    
    -- Calculate vulnerability score
    if patterns["string"] and (patterns["number"] or patterns["boolean"]) then
        analysis.VulnerabilityScore = analysis.VulnerabilityScore + 30  -- Mixed types = flexible
    end
    if patterns["Instance"] then
        analysis.VulnerabilityScore = analysis.VulnerabilityScore + 20  -- Instance args = potential spoofing
    end
    if remoteName:lower():match("admin") or remoteName:lower():match("give") or remoteName:lower():match("win") then
        analysis.VulnerabilityScore = analysis.VulnerabilityScore + 50  -- Suspicious name
    end
    
    return analysis
end

-- ═══════════════════════════════════════════════════════════════
--  ANTI-CHEAT DETECTION ENGINE
-- ═══════════════════════════════════════════════════════════════

function DetectAntiCheat()
    AddLog("INFO", "🛡️ Scanning for Anti-Cheat systems...", "Analyzing scripts and behavior patterns", nil)
    
    -- 1. Check for common anti-cheat names
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("ModuleScript") or obj:IsA("LocalScript") then
            local name = obj.Name:lower()
            
            -- Direct anti-cheat detection
            if name:match("anticheat") or name:match("anti.cheat") or name:match("ac_") or name:match("_ac") then
                table.insert(VulnDB.AntiCheatModules, obj)
                AddLog("CRITICAL", "🚫 ANTICHEAT MODULE: " .. obj.Name, 
                    "Path: " .. obj:GetFullName() .. "\nThis module actively monitors player behavior.", obj)
            end
            
            -- Suspicious behavior checkers
            if name:match("speedcheck") or name:match("flycheck") or name:match("teleportcheck") or name:match("jumpcheck") then
                table.insert(VulnDB.SuspiciousScripts, obj)
                AddLog("WARNING", "⚠️ BEHAVIOR CHECKER: " .. obj.Name,
                    "Monitors: " .. name:gsub("check", "") .. " | Path: " .. obj:GetFullName(), obj)
            end
            
            -- Heartbeat/Loop detectors
            if name:match("heartbeat") or name:match("loopdetect") or name:match("framedetect") then
                table.insert(VulnDB.HeartbeatDetectors, obj)
                AddLog("WARNING", "💓 HEARTBEAT DETECTOR: " .. obj.Name,
                    "Detects frame drops / execution pauses (common in exploits)", obj)
            end
        end
    end
    
    -- 2. Check for runtime anti-cheat indicators
    local success, result = pcall(function()
        -- Check if Humanoid state is being forced
        local originalWalkSpeed = Humanoid.WalkSpeed
        Humanoid.WalkSpeed = 100
        wait(0.1)
        if Humanoid.WalkSpeed ~= 100 then
            AddLog("CRITICAL", "🔒 SERVER-SIDE SPEED LOCK", 
                "WalkSpeed is server-authoritative! Client changes are reverted.", nil)
        end
        Humanoid.WalkSpeed = originalWalkSpeed
    end)
    
    -- 3. Check for position validation
    local success2, result2 = pcall(function()
        local originalPos = HumanoidRootPart.CFrame
        HumanoidRootPart.CFrame = CFrame.new(999999, 999999, 999999)
        wait(0.2)
        local newPos = HumanoidRootPart.CFrame
        if (newPos.Position - originalPos.Position).Magnitude < 10 then
            AddLog("INFO", "✅ Position validation detected", "Server validates position changes", nil)
        end
    end)
    
    AddLog("INFO", "🛡️ Anti-Cheat Scan Complete", 
        string.format("Found: %d AntiCheat, %d Behavior Checkers, %d Heartbeat Detectors",
        #VulnDB.AntiCheatModules, #VulnDB.SuspiciousScripts, #VulnDB.HeartbeatDetectors), nil)
end

-- ═══════════════════════════════════════════════════════════════
--  SMART PAYLOAD GENERATOR
-- ═══════════════════════════════════════════════════════════════

function GeneratePayload(remote)
    local analysis = AnalyzeArguments(remote.Name)
    if not analysis then
        return {type = "simple", args = {}}
    end
    
    local payloads = {}
    
    -- Generate based on discovered patterns
    for _, payloadSet in ipairs(analysis.SamplePayloads) do
        for _, payload in ipairs(payloadSet) do
            table.insert(payloads, {payload})
        end
    end
    
    -- Add combo payloads
    if analysis.TypeDistribution["string"] and analysis.TypeDistribution["number"] then
        table.insert(payloads, {"win", 999})
        table.insert(payloads, {"stage", 50})
        table.insert(payloads, {"speed", 999})
        table.insert(payloads, {"give", "admin"})
    end
    
    return payloads
end

-- ═══════════════════════════════════════════════════════════════
--  ENHANCED SCAN FUNCTIONS
-- ═══════════════════════════════════════════════════════════════

local function AddLog(type, title, desc, object)
    local color = type == "CRITICAL" and Color3.fromRGB(255, 0, 0) 
        or type == "WARNING" and Color3.fromRGB(255, 150, 0)
        or type == "INFO" and Color3.fromRGB(0, 150, 255)
        or Color3.fromRGB(0, 255, 100)
    
    table.insert(VulnDB.Exploits, {
        Type = type,
        Title = title,
        Desc = desc,
        Object = object,
        Time = tick(),
        Color = color
    })
end

-- 1. ENHANCED REMOTE EVENT SCAN
function ScanRemoteEvents()
    AddLog("INFO", "🔍 Starting Advanced RemoteEvent Scan...", "Analyzing ReplicatedStorage + Live Network", nil)
    
    for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            table.insert(VulnDB.RemoteEvents, obj)
            local name = obj.Name:lower()
            
            -- Enhanced pattern detection
            if name:match("admin") or name:match("abuse") or name:match("give") 
               or name:match("speed") or name:match("win") or name:match("stage") 
               or name:match("teleport") or name:match("god") or name:match("kill") then
                AddLog("CRITICAL", "🚨 HIGH-RISK RemoteEvent: " .. obj.Name, 
                    "Name suggests admin/game-breaking functionality.\nTry with arguments from Network tab!", obj)
            elseif name:match("damage") or name:match("reset") or name:match("health") then
                AddLog("WARNING", "⚠️ DANGEROUS RemoteEvent: " .. obj.Name,
                    "Handles damage/health. Potential godmode if server doesn't validate.", obj)
            end
            
            -- Check if it was captured by live spy
            local wasUsed = false
            for _, log in ipairs(VulnDB.NetworkLog) do
                if log.Remote == obj then
                    wasUsed = true
                    break
                end
            end
            
            if wasUsed then
                AddLog("INFO", "📡 ACTIVE RemoteEvent: " .. obj.Name, "This remote was used during gameplay! Check Network tab for exact arguments.", obj)
            end
            
        elseif obj:IsA("RemoteFunction") then
            table.insert(VulnDB.RemoteFunctions, obj)
            AddLog("INFO", "📡 RemoteFunction: " .. obj.Name, "Can be invoked. Check Network tab for argument patterns.", obj)
        end
    end
    
    AddLog("INFO", "Found " .. #VulnDB.RemoteEvents .. " RemoteEvents, " .. #VulnDB.RemoteFunctions .. " RemoteFunctions", "Scan complete", nil)
end

-- 2. ENHANCED TOUCH INTEREST SCAN
function ScanTouchInterests()
    AddLog("INFO", "Scanning TouchInterests...", "Looking for exploitable physics triggers", nil)
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("TouchInterest") then
            table.insert(VulnDB.TouchInterests, obj)
            local parent = obj.Parent
            
            if parent and parent:IsA("BasePart") then
                local name = parent.Name:lower()
                
                -- Admin abuse areas
                if name:match("adminabuse") or name:match("admin") then
                    AddLog("CRITICAL", "🔥 ADMIN ABUSE TRIGGER: " .. parent.Name,
                        "Position: " .. tostring(parent.Position) .. "\nSize: " .. tostring(parent.Size) .. "\nTry: firetouchinterest(HRP, workspace." .. parent:GetFullName() .. ", 0)", parent)
                end
                
                -- Win triggers
                if name:match("win") or name:match("checkpoint") or name:match("finish") then
                    AddLog("CRITICAL", "🏆 WIN TRIGGER: " .. parent.Name,
                        "Can be triggered remotely!\nPosition: " .. tostring(parent.Position) .. "\nTry: firetouchinterest(HRP, workspace." .. parent:GetFullName() .. ", 0)", parent)
                end
                
                -- Treadmill exploits
                if name:match("treadmill") or name:match("speedpad") or name:match("boost") then
                    local multiplier = name:match("diamond") and "DIAMOND (x10)" or name:match("gold") and "GOLD (x5)" or "NORMAL"
                    AddLog("WARNING", "⚡ SPEED PAD: " .. parent.Name,
                        "Type: " .. multiplier .. "\nCan be spam-touched for infinite speed!", parent)
                end
                
                -- Stage skips
                if name:match("stage") or name:match("skip") or name:match("level") then
                    AddLog("WARNING", "🎯 STAGE TRIGGER: " .. parent.Name,
                        "Might allow skipping!\nPosition: " .. tostring(parent.Position), parent)
                end
                
                -- Kill bricks / Reset pads
                if name:match("kill") or name:match("die") or name:match("reset") then
                    AddLog("WARNING", "💀 KILL BRICK: " .. parent.Name,
                        "Touch = Death. Avoid or exploit for respawn abuse.", parent)
                end
            end
        end
    end
    
    AddLog("INFO", "Found " .. #VulnDB.TouchInterests .. " TouchInterests", "Scan complete", nil)
end

-- 3. ENHANCED VALUE SCAN
function ScanValueObjects()
    AddLog("INFO", "Scanning Value Objects...", "Looking for client-authoritative data", nil)
    
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue") or obj:IsA("BoolValue") then
            table.insert(VulnDB.ValueObjects, obj)
            local name = obj.Name:lower()
            
            -- Speed values
            if name:match("speed") or name:match("walkspeed") or name:match("velocity") then
                AddLog("CRITICAL", "💨 SPEED VALUE: " .. obj.Name,
                    "Current: " .. tostring(obj.Value) .. "\nPath: " .. obj:GetFullName() .. "\nTry: " .. obj:GetFullName() .. ".Value = 999", obj)
            end
            
            -- Stage/Level values
            if name:match("stage") or name:match("level") or name:match("checkpoint") or name:match("progress") then
                AddLog("CRITICAL", "📊 STAGE VALUE: " .. obj.Name,
                    "Current: " .. tostring(obj.Value) .. "\nTry setting to max stage!\nPath: " .. obj:GetFullName(), obj)
            end
            
            -- Currency/Points
            if name:match("key") or name:match("gold") or name:match("point") or name:match("coin") or name:match("gem") then
                AddLog("WARNING", "💎 CURRENCY: " .. obj.Name,
                    "Current: " .. tostring(obj.Value) .. "\nCheck if server-authoritative!", obj)
            end
            
            -- Health/Godmode
            if name:match("health") or name:match("alive") or name:match("god") or name:match("invincible") then
                AddLog("WARNING", "❤️ HEALTH VALUE: " .. obj.Name,
                    "Current: " .. tostring(obj.Value) .. "\nGodmode potential!", obj)
            end
            
            -- Admin/Permission values
            if name:match("admin") or name:match("mod") or name:match("rank") or name:match("permission") then
                AddLog("CRITICAL", "🛡️ PERMISSION VALUE: " .. obj.Name,
                    "Current: " .. tostring(obj.Value) .. "\nMIGHT GRANT ADMIN POWERS!", obj)
            end
        end
    end
    
    AddLog("INFO", "Found " .. #VulnDB.ValueObjects .. " Value Objects", "Scan complete", nil)
end

-- 4. ENHANCED MODULE SCRIPT SCAN
function ScanModuleScripts()
    AddLog("INFO", "Scanning ModuleScripts...", "Deep analysis of game logic", nil)
    
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("ModuleScript") then
            table.insert(VulnDB.ModuleScripts, obj)
            local name = obj.Name:lower()
            
            if name:match("admin") or name:match("moderator") or name:match("ban") or name:match("kick") then
                AddLog("CRITICAL", "🛡️ ADMIN MODULE: " .. obj.Name,
                    "Contains admin logic!\nPath: " .. obj:GetFullName() .. "\nTry: require(game." .. obj:GetFullName() .. ")", obj)
            elseif name:match("anticheat") or name:match("anti") or name:match("detect") then
                table.insert(VulnDB.AntiCheatModules, obj)
                AddLog("WARNING", "🚫 ANTICHEAT: " .. obj.Name,
                    "Anti-cheat module detected!\nPath: " .. obj:GetFullName(), obj)
            elseif name:match("speed") or name:match("movement") or name:match("physics") then
                AddLog("INFO", "🏃 MOVEMENT MODULE: " .. obj.Name,
                    "Handles player movement. Might have vulnerabilities.\nPath: " .. obj:GetFullName(), obj)
            elseif name:match("data") or name:match("save") or name:match("store") then
                AddLog("INFO", "💾 DATA MODULE: " .. obj.Name,
                    "Handles data storage. Check for client-side data manipulation.\nPath: " .. obj:GetFullName(), obj)
            end
        end
    end
end

-- 5-10. Standard scans (same as v4 but enhanced)
function ScanProximityPrompts()
    AddLog("INFO", "Scanning ProximityPrompts...", "Looking for interaction exploits", nil)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            table.insert(VulnDB.ProximityPrompts, obj)
            AddLog("INFO", "👆 ProximityPrompt: " .. obj.Name,
                "Action: " .. obj.ActionText .. " | Object: " .. obj.ObjectText .. "\nHoldDuration: " .. obj.HoldDuration .. "\nTry: fireproximityprompt(workspace." .. obj.Parent:GetFullName() .. ".ProximityPrompt)", obj.Parent)
        end
    end
end

function ScanBodyMovers()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BodyVelocity") or obj:IsA("BodyPosition") or obj:IsA("BodyGyro") or obj:IsA("BodyForce") or obj:IsA("BodyThrust") then
            table.insert(VulnDB.BodyMovers, obj)
            AddLog("WARNING", "🌪️ BODY MOVER: " .. obj.Name,
                "Can be manipulated for fly/speed!\nParent: " .. obj.Parent.Name .. "\nVelocity: " .. tostring(obj.Velocity or obj.MaxForce), obj)
        end
    end
end

function ScanParticleEmitters()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") then
            table.insert(VulnDB.ParticleEmitters, obj)
            if obj.Name:lower():match("admin") or obj.Name:lower():match("rare") or obj.Name:lower():match("legendary") then
                AddLog("INFO", "✨ RARE PARTICLE: " .. obj.Name, "Might indicate rare item spawn or admin area", obj)
            end
        end
    end
end

function ScanSoundObjects()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Sound") then
            table.insert(VulnDB.SoundObjects, obj)
            if obj.SoundId and obj.SoundId ~= "" then
                AddLog("INFO", "🔊 SOUND: " .. obj.Name, "SoundId: " .. obj.SoundId, obj)
            end
        end
    end
end

function ScanClickDetectors()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ClickDetector") then
            table.insert(VulnDB.ClickDetectors, obj)
            AddLog("INFO", "🖱️ CLICK DETECTOR: " .. obj.Name,
                "MaxDistance: " .. obj.MaxActivationDistance .. "\nCursorIcon: " .. tostring(obj.CursorIcon) .. "\nTry: fireclickdetector(workspace." .. obj.Parent:GetFullName() .. ".ClickDetector)", obj.Parent)
        end
    end
end

function ScanScripts()
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("Script") then
            table.insert(VulnDB.Scripts, obj)
        elseif obj:IsA("LocalScript") then
            table.insert(VulnDB.LocalScripts, obj)
        end
    end
    AddLog("INFO", "Found " .. #VulnDB.Scripts .. " Server Scripts, " .. #VulnDB.LocalScripts .. " LocalScripts", "Total scripts in game", nil)
end

-- ═══════════════════════════════════════════════════════════════
--  FULL SCAN v5.0
-- ═══════════════════════════════════════════════════════════════

function RunFullScan()
    -- Clear previous
    VulnDB.Exploits = {}
    VulnDB.RemoteEvents = {}
    VulnDB.RemoteFunctions = {}
    VulnDB.TouchInterests = {}
    VulnDB.ValueObjects = {}
    VulnDB.ModuleScripts = {}
    VulnDB.AntiCheatModules = {}
    VulnDB.SuspiciousScripts = {}
    VulnDB.HeartbeatDetectors = {}
    
    AddLog("INFO", "🔍 v5.0 PRO FULL SCAN STARTED...", "Advanced vulnerability discovery in progress...", nil)
    
    -- Start live spy first
    StartRemoteSpy()
    wait(0.5)
    
    ScanRemoteEvents()
    wait(0.3)
    ScanTouchInterests()
    wait(0.3)
    ScanValueObjects()
    wait(0.3)
    ScanModuleScripts()
    wait(0.3)
    DetectAntiCheat()
    wait(0.3)
    ScanProximityPrompts()
    wait(0.3)
    ScanBodyMovers()
    wait(0.3)
    ScanParticleEmitters()
    wait(0.3)
    ScanSoundObjects()
    wait(0.3)
    ScanClickDetectors()
    wait(0.3)
    ScanScripts()
    
    AddLog("INFO", "✅ SCAN COMPLETE!", 
        string.format("Found %d potential exploits | %d network packets captured | %d anti-cheat systems detected", 
        #VulnDB.Exploits, VulnDB.TotalPackets, #VulnDB.AntiCheatModules), nil)
    
    SwitchTab("Exploits")
end

-- ═══════════════════════════════════════════════════════════════
--  MOBILE UI v5.0 - ENHANCED DESIGN
-- ═══════════════════════════════════════════════════════════════

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BugBountyScannerPro"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

-- Floating Button with Pulse
local ScanButton = Instance.new("TextButton")
ScanButton.Size = UDim2.new(0, 90, 0, 90)
ScanButton.Position = UDim2.new(0, 20, 0.75, 0)
ScanButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
ScanButton.Text = "🐛"
ScanButton.TextSize = 45
ScanButton.Font = Enum.Font.GothamBlack
ScanButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ScanButton.Parent = ScreenGui
ScanButton.BorderSizePixel = 0

local ScanCorner = Instance.new("UICorner")
ScanCorner.CornerRadius = UDim.new(1, 0)
ScanCorner.Parent = ScanButton

local ScanStroke = Instance.new("UIStroke")
ScanStroke.Color = Color3.fromRGB(255, 100, 100)
ScanStroke.Thickness = 5
ScanStroke.Parent = ScanButton

-- Advanced Pulse Animation
spawn(function()
    while wait(0.4) do
        TweenService:Create(ScanStroke, TweenInfo.new(0.4), {Thickness = 8, Color = Color3.fromRGB(255, 150, 150)}):Play()
        wait(0.4)
        TweenService:Create(ScanStroke, TweenInfo.new(0.4), {Thickness = 5, Color = Color3.fromRGB(255, 100, 100)}):Play()
    end
end)

-- Main Panel
local Panel = Instance.new("Frame")
Panel.Size = UDim2.new(0, 380, 0, 600)
Panel.Position = UDim2.new(0, 120, 0.5, -300)
Panel.BackgroundColor3 = Color3.fromRGB(8, 8, 20)
Panel.BorderSizePixel = 0
Panel.Visible = false
Panel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 24)
PanelCorner.Parent = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(255, 50, 50)
PanelStroke.Thickness = 3
PanelStroke.Parent = Panel

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 70)
Header.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Header.BorderSizePixel = 0
Header.Parent = Panel

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 24)
HeaderCorner.Parent = Header

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -70, 0, 35)
HeaderTitle.Position = UDim2.new(0, 18, 0, 8)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "🐛 BUG BOUNTY PRO"
HeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HeaderTitle.TextSize = 20
HeaderTitle.Font = Enum.Font.GothamBlack
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

local HeaderSub = Instance.new("TextLabel")
HeaderSub.Size = UDim2.new(1, -70, 0, 22)
HeaderSub.Position = UDim2.new(0, 18, 0, 40)
HeaderSub.BackgroundTransparency = 1
HeaderSub.Text = "v5.0 - Live Network Spy & Argument Analyzer"
HeaderSub.TextColor3 = Color3.fromRGB(255, 200, 200)
HeaderSub.TextSize = 12
HeaderSub.Font = Enum.Font.Gotham
HeaderSub.TextXAlignment = Enum.TextXAlignment.Left
HeaderSub.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 50, 0, 50)
CloseBtn.Position = UDim2.new(1, -55, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 24
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseBtn

-- Tab System (6 Tabs)
local TabFrame = Instance.new("Frame")
TabFrame.Size = UDim2.new(1, -20, 0, 45)
TabFrame.Position = UDim2.new(0, 10, 0, 75)
TabFrame.BackgroundTransparency = 1
TabFrame.Parent = Panel

local Tabs = {"Scan", "Exploits", "Network", "Values", "Scripts", "Spy"}
local TabButtons = {}
local ActiveTab = "Scan"

local function CreateTab(name, xPos)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.16, -4, 1, 0)
    Btn.Position = UDim2.new(xPos, 0, 0, 0)
    Btn.BackgroundColor3 = name == "Scan" and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(35, 35, 55)
    Btn.Text = name
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 10
    Btn.Font = Enum.Font.GothamBlack
    Btn.Parent = TabFrame
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 10)
    Corner.Parent = Btn
    
    TabButtons[name] = Btn
    return Btn
end

for i, tab in ipairs(Tabs) do
    CreateTab(tab, (i-1) * 0.166)
end

-- Content Area
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -130)
Content.Position = UDim2.new(0, 10, 0, 125)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 5
Content.ScrollBarImageColor3 = Color3.fromRGB(255, 50, 50)
Content.CanvasSize = UDim2.new(0, 0, 0, 1000)
Content.Parent = Panel

-- ═══════════════════════════════════════════════════════════════
--  RENDER FUNCTIONS
-- ═══════════════════════════════════════════════════════════════

local function ClearContent()
    for _, child in pairs(Content:GetChildren()) do
        child:Destroy()
    end
end

-- SCAN TAB
local function RenderScanTab()
    ClearContent()
    local y = 10
    
    -- Full Scan Button
    local ScanBtn = Instance.new("TextButton")
    ScanBtn.Size = UDim2.new(1, 0, 0, 70)
    ScanBtn.Position = UDim2.new(0, 0, 0, y)
    ScanBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    ScanBtn.Text = "🔴 START FULL SCAN v5.0"
    ScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ScanBtn.TextSize = 20
    ScanBtn.Font = Enum.Font.GothamBlack
    ScanBtn.Parent = Content
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 16)
    BtnCorner.Parent = ScanBtn
    
    ScanBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            TweenService:Create(ScanBtn, TweenInfo.new(0.1), {Size = UDim2.new(0.98, 0, 0, 68)}):Play()
            wait(0.1)
            TweenService:Create(ScanBtn, TweenInfo.new(0.1), {Size = UDim2.new(1, 0, 0, 70)}):Play()
            RunFullScan()
        end
    end)
    
    y = y + 85
    
    -- Live Spy Toggle
    local SpyToggle = Instance.new("TextButton")
    SpyToggle.Size = UDim2.new(1, 0, 0, 50)
    SpyToggle.Position = UDim2.new(0, 0, 0, y)
    SpyToggle.BackgroundColor3 = SpyActive and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(80, 80, 100)
    SpyToggle.Text = SpyActive and "🟢 LIVE SPY: ACTIVE" or "⚪ LIVE SPY: OFF"
    SpyToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    SpyToggle.TextSize = 16
    SpyToggle.Font = Enum.Font.GothamBlack
    SpyToggle.Parent = Content
    
    local SpyCorner = Instance.new("UICorner")
    SpyCorner.CornerRadius = UDim.new(0, 12)
    SpyCorner.Parent = SpyToggle
    
    SpyToggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            if SpyActive then
                StopRemoteSpy()
                SpyToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
                SpyToggle.Text = "⚪ LIVE SPY: OFF"
            else
                StartRemoteSpy()
                SpyToggle.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
                SpyToggle.Text = "🟢 LIVE SPY: ACTIVE"
            end
        end
    end)
    
    y = y + 65
    
    -- Stats Grid
    local stats = {
        {"📡 RemoteEvents", #VulnDB.RemoteEvents},
        {"🔧 RemoteFunctions", #VulnDB.RemoteFunctions},
        {"👆 TouchInterests", #VulnDB.TouchInterests},
        {"💎 Value Objects", #VulnDB.ValueObjects},
        {"📦 ModuleScripts", #VulnDB.ModuleScripts},
        {"👆 ProximityPrompts", #VulnDB.ProximityPrompts},
        {"🌪️ BodyMovers", #VulnDB.BodyMovers},
        {"✨ Particles", #VulnDB.ParticleEmitters},
        {"🔊 Sounds", #VulnDB.SoundObjects},
        {"🖱️ ClickDetectors", #VulnDB.ClickDetectors},
        {"📜 Server Scripts", #VulnDB.Scripts},
        {"💻 LocalScripts", #VulnDB.LocalScripts},
    }
    
    for _, stat in ipairs(stats) do
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 38)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 10)
        Corner.Parent = Frame
        
        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(0.65, 0, 1, 0)
        Label.Position = UDim2.new(0, 12, 0, 0)
        Label.BackgroundTransparency = 1
        Label.Text = stat[1]
        Label.TextColor3 = Color3.fromRGB(200, 200, 220)
        Label.TextSize = 13
        Label.Font = Enum.Font.GothamBold
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.Parent = Frame
        
        local Count = Instance.new("TextLabel")
        Count.Size = UDim2.new(0.35, 0, 1, 0)
        Count.Position = UDim2.new(0.65, -10, 0, 0)
        Count.BackgroundTransparency = 1
        Count.Text = tostring(stat[2])
        Count.TextColor3 = Color3.fromRGB(255, 50, 50)
        Count.TextSize = 15
        Count.Font = Enum.Font.GothamBlack
        Count.TextXAlignment = Enum.TextXAlignment.Right
        Count.Parent = Frame
        
        y = y + 45
    end
    
    -- Network Stats
    y = y + 10
    local NetFrame = Instance.new("Frame")
    NetFrame.Size = UDim2.new(1, 0, 0, 50)
    NetFrame.Position = UDim2.new(0, 0, 0, y)
    NetFrame.BackgroundColor3 = Color3.fromRGB(35, 25, 25)
    NetFrame.BorderSizePixel = 0
    NetFrame.Parent = Content
    
    local NetCorner = Instance.new("UICorner")
    NetCorner.CornerRadius = UDim.new(0, 12)
    NetCorner.Parent = NetFrame
    
    local NetLabel = Instance.new("TextLabel")
    NetLabel.Size = UDim2.new(1, -20, 1, 0)
    NetLabel.Position = UDim2.new(0, 10, 0, 0)
    NetLabel.BackgroundTransparency = 1
    NetLabel.Text = string.format("📊 Network Packets: %d | Session: %ds", VulnDB.TotalPackets, math.floor(tick() - VulnDB.SessionStart))
    NetLabel.TextColor3 = Color3.fromRGB(255, 150, 150)
    NetLabel.TextSize = 12
    NetLabel.Font = Enum.Font.GothamBold
    NetLabel.TextXAlignment = Enum.TextXAlignment.Left
    NetLabel.Parent = NetFrame
    
    y = y + 60
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- EXPLOITS TAB (Enhanced)
local function RenderExploitsTab()
    ClearContent()
    local y = 10
    
    if #VulnDB.Exploits == 0 then
        local Empty = Instance.new("TextLabel")
        Empty.Size = UDim2.new(1, 0, 0, 120)
        Empty.Position = UDim2.new(0, 0, 0, y)
        Empty.BackgroundTransparency = 1
        Empty.Text = "🔍 No exploits found yet.\n\n1. Tap START FULL SCAN\n2. Play the game normally\n3. Check the Spy tab for live data!"
        Empty.TextColor3 = Color3.fromRGB(120, 120, 140)
        Empty.TextSize = 14
        Empty.Font = Enum.Font.GothamBold
        Empty.TextWrapped = true
        Empty.Parent = Content
        Content.CanvasSize = UDim2.new(0, 0, 0, 140)
        return
    end
    
    -- Filter buttons
    local filters = {"ALL", "CRITICAL", "WARNING", "INFO"}
    local filterX = 0
    
    for _, filter in ipairs(filters) do
        local FBtn = Instance.new("TextButton")
        FBtn.Size = UDim2.new(0.24, -3, 0, 32)
        FBtn.Position = UDim2.new(filterX, 0, 0, y)
        FBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 65)
        FBtn.Text = filter
        FBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        FBtn.TextSize = 11
        FBtn.Font = Enum.Font.GothamBlack
        FBtn.Parent = Content
        
        local FCorner = Instance.new("UICorner")
        FCorner.CornerRadius = UDim.new(0, 8)
        FCorner.Parent = FBtn
        
        FBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                RenderExploitsTabFiltered(filter)
            end
        end)
        
        filterX = filterX + 0.25
    end
    
    y = y + 45
    
    for i, exploit in ipairs(VulnDB.Exploits) do
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 90)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 14)
        Corner.Parent = Frame
        
        local TypeBar = Instance.new("Frame")
        TypeBar.Size = UDim2.new(0, 6, 1, 0)
        TypeBar.BackgroundColor3 = exploit.Color
        TypeBar.BorderSizePixel = 0
        TypeBar.Parent = Frame
        
        local TypeLabel = Instance.new("TextLabel")
        TypeLabel.Size = UDim2.new(0, 90, 0, 20)
        TypeLabel.Position = UDim2.new(0, 14, 0, 6)
        TypeLabel.BackgroundColor3 = exploit.Color
        TypeLabel.Text = exploit.Type
        TypeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TypeLabel.TextSize = 10
        TypeLabel.Font = Enum.Font.GothamBlack
        TypeLabel.Parent = Frame
        
        local TypeCorner2 = Instance.new("UICorner")
        TypeCorner2.CornerRadius = UDim.new(0, 5)
        TypeCorner2.Parent = TypeLabel
        
        local Title = Instance.new("TextLabel")
        Title.Size = UDim2.new(1, -20, 0, 22)
        Title.Position = UDim2.new(0, 14, 0, 28)
        Title.BackgroundTransparency = 1
        Title.Text = exploit.Title
        Title.TextColor3 = Color3.fromRGB(255, 255, 255)
        Title.TextSize = 13
        Title.Font = Enum.Font.GothamBlack
        Title.TextXAlignment = Enum.TextXAlignment.Left
        Title.Parent = Frame
        
        local Desc = Instance.new("TextLabel")
        Desc.Size = UDim2.new(1, -20, 0, 40)
        Desc.Position = UDim2.new(0, 14, 0, 50)
        Desc.BackgroundTransparency = 1
        Desc.Text = exploit.Desc
        Desc.TextColor3 = Color3.fromRGB(170, 170, 190)
        Desc.TextSize = 10
        Desc.Font = Enum.Font.Gotham
        Desc.TextXAlignment = Enum.TextXAlignment.Left
        Desc.TextWrapped = true
        Desc.Parent = Frame
        
        if exploit.Object then
            local CopyBtn = Instance.new("TextButton")
            CopyBtn.Size = UDim2.new(0, 55, 0, 24)
            CopyBtn.Position = UDim2.new(1, -62, 0, 6)
            CopyBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 85)
            CopyBtn.Text = "COPY"
            CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            CopyBtn.TextSize = 9
            CopyBtn.Font = Enum.Font.GothamBlack
            CopyBtn.Parent = Frame
            
            local CopyCorner = Instance.new("UICorner")
            CopyCorner.CornerRadius = UDim.new(0, 6)
            CopyCorner.Parent = CopyBtn
            
            CopyBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    pcall(function()
                        setclipboard(exploit.Object:GetFullName())
                    end)
                    CopyBtn.Text = "✓"
                    wait(1)
                    CopyBtn.Text = "COPY"
                end
            end)
        end
        
        y = y + 100
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

function RenderExploitsTabFiltered(filter)
    ClearContent()
    local y = 10
    
    for i, exploit in ipairs(VulnDB.Exploits) do
        if filter ~= "ALL" and exploit.Type ~= filter then continue end
        
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 90)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 14)
        Corner.Parent = Frame
        
        local TypeBar = Instance.new("Frame")
        TypeBar.Size = UDim2.new(0, 6, 1, 0)
        TypeBar.BackgroundColor3 = exploit.Color
        TypeBar.BorderSizePixel = 0
        TypeBar.Parent = Frame
        
        local TypeLabel = Instance.new("TextLabel")
        TypeLabel.Size = UDim2.new(0, 90, 0, 20)
        TypeLabel.Position = UDim2.new(0, 14, 0, 6)
        TypeLabel.BackgroundColor3 = exploit.Color
        TypeLabel.Text = exploit.Type
        TypeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TypeLabel.TextSize = 10
        TypeLabel.Font = Enum.Font.GothamBlack
        TypeLabel.Parent = Frame
        
        local Title = Instance.new("TextLabel")
        Title.Size = UDim2.new(1, -20, 0, 22)
        Title.Position = UDim2.new(0, 14, 0, 28)
        Title.BackgroundTransparency = 1
        Title.Text = exploit.Title
        Title.TextColor3 = Color3.fromRGB(255, 255, 255)
        Title.TextSize = 13
        Title.Font = Enum.Font.GothamBlack
        Title.TextXAlignment = Enum.TextXAlignment.Left
        Title.Parent = Frame
        
        local Desc = Instance.new("TextLabel")
        Desc.Size = UDim2.new(1, -20, 0, 40)
        Desc.Position = UDim2.new(0, 14, 0, 50)
        Desc.BackgroundTransparency = 1
        Desc.Text = exploit.Desc
        Desc.TextColor3 = Color3.fromRGB(170, 170, 190)
        Desc.TextSize = 10
        Desc.Font = Enum.Font.Gotham
        Desc.TextXAlignment = Enum.TextXAlignment.Left
        Desc.TextWrapped = true
        Desc.Parent = Frame
        
        y = y + 100
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- NETWORK TAB (NEW - Shows live captured data)
local function RenderNetworkTab()
    ClearContent()
    local y = 10
    
    local Section = Instance.new("TextLabel")
    Section.Size = UDim2.new(1, 0, 0, 28)
    Section.Position = UDim2.new(0, 0, 0, y)
    Section.BackgroundTransparency = 1
    Section.Text = "📡 LIVE NETWORK CAPTURE"
    Section.TextColor3 = Color3.fromRGB(255, 50, 50)
    Section.TextSize = 15
    Section.Font = Enum.Font.GothamBlack
    Section.TextXAlignment = Enum.TextXAlignment.Left
    Section.Parent = Content
    y = y + 38
    
    if #VulnDB.NetworkLog == 0 then
        local Empty = Instance.new("TextLabel")
        Empty.Size = UDim2.new(1, 0, 0, 80)
        Empty.Position = UDim2.new(0, 0, 0, y)
        Empty.BackgroundTransparency = 1
        Empty.Text = "🔴 No network data captured yet.\n\n1. Enable LIVE SPY\n2. Play the game normally\n3. Watch this tab fill with data!"
        Empty.TextColor3 = Color3.fromRGB(120, 120, 140)
        Empty.TextSize = 13
        Empty.Font = Enum.Font.GothamBold
        Empty.TextWrapped = true
        Empty.Parent = Content
        Content.CanvasSize = UDim2.new(0, 0, 0, 120)
        return
    end
    
    -- Show recent 20 packets
    local startIdx = math.max(1, #VulnDB.NetworkLog - 20)
    for i = startIdx, #VulnDB.NetworkLog do
        local log = VulnDB.NetworkLog[i]
        
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 70)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 12)
        Corner.Parent = Frame
        
        local TypeLabel = Instance.new("TextLabel")
        TypeLabel.Size = UDim2.new(0, 80, 0, 18)
        TypeLabel.Position = UDim2.new(0, 10, 0, 5)
        TypeLabel.BackgroundColor3 = log.Type == "FireServer" and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(100, 150, 255)
        TypeLabel.Text = log.Type
        TypeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TypeLabel.TextSize = 9
        TypeLabel.Font = Enum.Font.GothamBlack
        TypeLabel.Parent = Frame
        
        local NameLabel = Instance.new("TextLabel")
        NameLabel.Size = UDim2.new(1, -100, 0, 18)
        NameLabel.Position = UDim2.new(0, 95, 0, 5)
        NameLabel.BackgroundTransparency = 1
        NameLabel.Text = log.RemoteName
        NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        NameLabel.TextSize = 12
        NameLabel.Font = Enum.Font.GothamBold
        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
        NameLabel.Parent = Frame
        
        local ArgsLabel = Instance.new("TextLabel")
        ArgsLabel.Size = UDim2.new(1, -20, 0, 20)
        ArgsLabel.Position = UDim2.new(0, 10, 0, 26)
        ArgsLabel.BackgroundTransparency = 1
        ArgsLabel.Text = "Args: " .. table.concat(log.ArgTypes, ", ") .. " (" .. log.ArgCount .. ")"
        ArgsLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
        ArgsLabel.TextSize = 10
        ArgsLabel.Font = Enum.Font.Gotham
        ArgsLabel.TextXAlignment = Enum.TextXAlignment.Left
        ArgsLabel.Parent = Frame
        
        local TimeLabel = Instance.new("TextLabel")
        TimeLabel.Size = UDim2.new(1, -20, 0, 16)
        TimeLabel.Position = UDim2.new(0, 10, 0, 46)
        TimeLabel.BackgroundTransparency = 1
        TimeLabel.Text = "Time: " .. string.format("%.2f", log.Timestamp) .. "s ago"
        TimeLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
        TimeLabel.TextSize = 9
        TimeLabel.Font = Enum.Font.Gotham
        TimeLabel.TextXAlignment = Enum.TextXAlignment.Left
        TimeLabel.Parent = Frame
        
        -- Copy args button
        local CopyArgsBtn = Instance.new("TextButton")
        CopyArgsBtn.Size = UDim2.new(0, 50, 0, 22)
        CopyArgsBtn.Position = UDim2.new(1, -58, 0, 26)
        CopyArgsBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 85)
        CopyArgsBtn.Text = "ARGS"
        CopyArgsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        CopyArgsBtn.TextSize = 9
        CopyArgsBtn.Font = Enum.Font.GothamBlack
        CopyArgsBtn.Parent = Frame
        
        local CopyArgsCorner = Instance.new("UICorner")
        CopyArgsCorner.CornerRadius = UDim.new(0, 6)
        CopyArgsCorner.Parent = CopyArgsBtn
        
        CopyArgsBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                pcall(function()
                    local argsStr = ""
                    for j, arg in ipairs(log.Arguments) do
                        argsStr = argsStr .. "Arg" .. j .. ": " .. tostring(arg) .. "\n"
                    end
                    setclipboard(argsStr)
                end)
                CopyArgsBtn.Text = "✓"
                wait(1)
                CopyArgsBtn.Text = "ARGS"
            end
        end)
        
        y = y + 78
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- VALUES TAB (Enhanced with path display)
local function RenderValuesTab()
    ClearContent()
    local y = 10
    
    local Section = Instance.new("TextLabel")
    Section.Size = UDim2.new(1, 0, 0, 28)
    Section.Position = UDim2.new(0, 0, 0, y)
    Section.BackgroundTransparency = 1
    Section.Text = "💎 VALUE MANIPULATOR"
    Section.TextColor3 = Color3.fromRGB(255, 50, 50)
    Section.TextSize = 15
    Section.Font = Enum.Font.GothamBlack
    Section.TextXAlignment = Enum.TextXAlignment.Left
    Section.Parent = Content
    y = y + 38
    
    for _, val in ipairs(VulnDB.ValueObjects) do
        local name = val.Name:lower()
        if name:match("speed") or name:match("stage") or name:match("level") or name:match("key") or name:match("point") or name:match("admin") or name:match("rank") then
            local Frame = Instance.new("Frame")
            Frame.Size = UDim2.new(1, 0, 0, 70)
            Frame.Position = UDim2.new(0, 0, 0, y)
            Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 55)
            Frame.BorderSizePixel = 0
            Frame.Parent = Content
            
            local Corner = Instance.new("UICorner")
            Corner.CornerRadius = UDim.new(0, 14)
            Corner.Parent = Frame
            
            local VName = Instance.new("TextLabel")
            VName.Size = UDim2.new(0.5, 0, 0, 22)
            VName.Position = UDim2.new(0, 12, 0, 6)
            VName.BackgroundTransparency = 1
            VName.Text = val.Name
            VName.TextColor3 = Color3.fromRGB(255, 255, 255)
            VName.TextSize = 13
            VName.Font = Enum.Font.GothamBlack
            VName.TextXAlignment = Enum.TextXAlignment.Left
            VName.Parent = Frame
            
            local VPath = Instance.new("TextLabel")
            VPath.Size = UDim2.new(0.5, 0, 0, 14)
            VPath.Position = UDim2.new(0, 12, 0, 28)
            VPath.BackgroundTransparency = 1
            VPath.Text = val:GetFullName():sub(1, 35) .. "..."
            VPath.TextColor3 = Color3.fromRGB(140, 140, 160)
            VPath.TextSize = 9
            VPath.Font = Enum.Font.Gotham
            VPath.TextXAlignment = Enum.TextXAlignment.Left
            VPath.Parent = Frame
            
            local Current = Instance.new("TextLabel")
            Current.Size = UDim2.new(0.3, 0, 0, 22)
            Current.Position = UDim2.new(0.5, 0, 0, 6)
            Current.BackgroundTransparency = 1
            Current.Text = "Current: " .. tostring(val.Value)
            Current.TextColor3 = Color3.fromRGB(0, 255, 100)
            Current.TextSize = 11
            Current.Font = Enum.Font.GothamBold
            Current.Parent = Frame
            
            local MaxBtn = Instance.new("TextButton")
            MaxBtn.Size = UDim2.new(0, 50, 0, 28)
            MaxBtn.Position = UDim2.new(1, -110, 0, 6)
            MaxBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
            MaxBtn.Text = "MAX"
            MaxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            MaxBtn.TextSize = 11
            MaxBtn.Font = Enum.Font.GothamBlack
            MaxBtn.Parent = Frame
            
            local MaxCorner = Instance.new("UICorner")
            MaxCorner.CornerRadius = UDim.new(0, 8)
            MaxCorner.Parent = MaxBtn
            
            MaxBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    pcall(function()
                        if val:IsA("IntValue") or val:IsA("NumberValue") then
                            val.Value = 999999
                        elseif val:IsA("StringValue") then
                            val.Value = "HACKED"
                        elseif val:IsA("BoolValue") then
                            val.Value = true
                        end
                    end)
                    Current.Text = "Current: " .. tostring(val.Value)
                end
            end)
            
            local ZeroBtn = Instance.new("TextButton")
            ZeroBtn.Size = UDim2.new(0, 50, 0, 28)
            ZeroBtn.Position = UDim2.new(1, -55, 0, 6)
            ZeroBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
            ZeroBtn.Text = "ZERO"
            ZeroBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            ZeroBtn.TextSize = 11
            ZeroBtn.Font = Enum.Font.GothamBlack
            ZeroBtn.Parent = Frame
            
            local ZeroCorner = Instance.new("UICorner")
            ZeroCorner.CornerRadius = UDim.new(0, 8)
            ZeroCorner.Parent = ZeroBtn
            
            ZeroBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    pcall(function()
                        if val:IsA("IntValue") or val:IsA("NumberValue") then
                            val.Value = 0
                        elseif val:IsA("BoolValue") then
                            val.Value = false
                        end
                    end)
                    Current.Text = "Current: " .. tostring(val.Value)
                end
            end)
            
            y = y + 78
        end
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- SCRIPTS TAB
local function RenderScriptsTab()
    ClearContent()
    local y = 10
    
    local Section = Instance.new("TextLabel")
    Section.Size = UDim2.new(1, 0, 0, 28)
    Section.Position = UDim2.new(0, 0, 0, y)
    Section.BackgroundTransparency = 1
    Section.Text = "📜 SCRIPT ANALYSIS & ANTICHEAT"
    Section.TextColor3 = Color3.fromRGB(255, 50, 50)
    Section.TextSize = 15
    Section.Font = Enum.Font.GothamBlack
    Section.TextXAlignment = Enum.TextXAlignment.Left
    Section.Parent = Content
    y = y + 38
    
    -- Stats
    local StatsFrame = Instance.new("Frame")
    StatsFrame.Size = UDim2.new(1, 0, 0, 90)
    StatsFrame.Position = UDim2.new(0, 0, 0, y)
    StatsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
    StatsFrame.BorderSizePixel = 0
    StatsFrame.Parent = Content
    
    local StatsCorner = Instance.new("UICorner")
    StatsCorner.CornerRadius = UDim.new(0, 14)
    StatsCorner.Parent = StatsFrame
    
    local SLabel = Instance.new("TextLabel")
    SLabel.Size = UDim2.new(1, 0, 0, 22)
    SLabel.Position = UDim2.new(0, 12, 0, 6)
    SLabel.BackgroundTransparency = 1
    SLabel.Text = "📜 Server Scripts: " .. #VulnDB.Scripts
    SLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    SLabel.TextSize = 14
    SLabel.Font = Enum.Font.GothamBold
    SLabel.TextXAlignment = Enum.TextXAlignment.Left
    SLabel.Parent = StatsFrame
    
    local LSLabel = Instance.new("TextLabel")
    LSLabel.Size = UDim2.new(1, 0, 0, 22)
    LSLabel.Position = UDim2.new(0, 12, 0, 32)
    LSLabel.BackgroundTransparency = 1
    LSLabel.Text = "💻 LocalScripts: " .. #VulnDB.LocalScripts
    LSLabel.TextColor3 = Color3.fromRGB(100, 150, 255)
    LSLabel.TextSize = 14
    LSLabel.Font = Enum.Font.GothamBold
    LSLabel.TextXAlignment = Enum.TextXAlignment.Left
    LSLabel.Parent = StatsFrame
    
    local MLabel = Instance.new("TextLabel")
    MLabel.Size = UDim2.new(1, 0, 0, 22)
    MLabel.Position = UDim2.new(0, 12, 0, 58)
    MLabel.BackgroundTransparency = 1
    MLabel.Text = "📦 ModuleScripts: " .. #VulnDB.ModuleScripts
    MLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
    MLabel.TextSize = 14
    MLabel.Font = Enum.Font.GothamBold
    MLabel.TextXAlignment = Enum.TextXAlignment.Left
    MLabel.Parent = StatsFrame
    
    y = y + 105
    
    -- Anti-cheat section
    local AntiSection = Instance.new("TextLabel")
    AntiSection.Size = UDim2.new(1, 0, 0, 28)
    AntiSection.Position = UDim2.new(0, 0, 0, y)
    AntiSection.BackgroundTransparency = 1
    AntiSection.Text = "🛡️ ANTICHEAT DETECTION"
    AntiSection.TextColor3 = Color3.fromRGB(255, 50, 50)
    AntiSection.TextSize = 15
    AntiSection.Font = Enum.Font.GothamBlack
    AntiSection.TextXAlignment = Enum.TextXAlignment.Left
    AntiSection.Parent = Content
    y = y + 38
    
    local hasAnticheat = false
    
    for _, mod in ipairs(VulnDB.AntiCheatModules) do
        hasAnticheat = true
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 45)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(45, 20, 20)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 10)
        Corner.Parent = Frame
        
        local AName = Instance.new("TextLabel")
        AName.Size = UDim2.new(1, -20, 1, 0)
        AName.Position = UDim2.new(0, 12, 0, 0)
        AName.BackgroundTransparency = 1
        AName.Text = "🚫 " .. mod.Name
        AName.TextColor3 = Color3.fromRGB(255, 120, 120)
        AName.TextSize = 13
        AName.Font = Enum.Font.GothamBold
        AName.TextXAlignment = Enum.TextXAlignment.Left
        AName.Parent = Frame
        
        y = y + 53
    end
    
    for _, mod in ipairs(VulnDB.SuspiciousScripts) do
        hasAnticheat = true
        local Frame = Instance.new("Frame")
        Frame.Size = UDim2.new(1, 0, 0, 45)
        Frame.Position = UDim2.new(0, 0, 0, y)
        Frame.BackgroundColor3 = Color3.fromRGB(45, 35, 20)
        Frame.BorderSizePixel = 0
        Frame.Parent = Content
        
        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 10)
        Corner.Parent = Frame
        
        local AName = Instance.new("TextLabel")
        AName.Size = UDim2.new(1, -20, 1, 0)
        AName.Position = UDim2.new(0, 12, 0, 0)
        AName.BackgroundTransparency = 1
        AName.Text = "⚠️ " .. mod.Name
        AName.TextColor3 = Color3.fromRGB(255, 180, 100)
        AName.TextSize = 13
        AName.Font = Enum.Font.GothamBold
        AName.TextXAlignment = Enum.TextXAlignment.Left
        AName.Parent = Frame
        
        y = y + 53
    end
    
    if not hasAnticheat then
        local Safe = Instance.new("TextLabel")
        Safe.Size = UDim2.new(1, 0, 0, 35)
        Safe.Position = UDim2.new(0, 0, 0, y)
        Safe.BackgroundTransparency = 1
        Safe.Text = "✅ No anti-cheat systems detected!"
        Safe.TextColor3 = Color3.fromRGB(0, 255, 100)
        Safe.TextSize = 14
        Safe.Font = Enum.Font.GothamBold
        Safe.Parent = Content
        y = y + 45
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- SPY TAB (NEW - Live remote firing with smart payloads)
local function RenderSpyTab()
    ClearContent()
    local y = 10
    
    local Section = Instance.new("TextLabel")
    Section.Size = UDim2.new(1, 0, 0, 28)
    Section.Position = UDim2.new(0, 0, 0, y)
    Section.BackgroundTransparency = 1
    Section.Text = "🔴 SMART PAYLOAD EXECUTOR"
    Section.TextColor3 = Color3.fromRGB(255, 50, 50)
    Section.TextSize = 15
    Section.Font = Enum.Font.GothamBlack
    Section.TextXAlignment = Enum.TextXAlignment.Left
    Section.Parent = Content
    y = y + 38
    
    -- Show remotes with captured patterns
    local shownRemotes = {}
    for _, log in ipairs(VulnDB.NetworkLog) do
        if not shownRemotes[log.RemoteName] then
            shownRemotes[log.RemoteName] = true
            
            local remote = log.Remote
            local analysis = AnalyzeArguments(remote.Name)
            
            local Frame = Instance.new("Frame")
            Frame.Size = UDim2.new(1, 0, 0, 120)
            Frame.Position = UDim2.new(0, 0, 0, y)
            Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 55)
            Frame.BorderSizePixel = 0
            Frame.Parent = Content
            
            local Corner = Instance.new("UICorner")
            Corner.CornerRadius = UDim.new(0, 14)
            Corner.Parent = Frame
            
            local RemoteNameLabel = Instance.new("TextLabel")
            RemoteNameLabel.Size = UDim2.new(1, -20, 0, 22)
            RemoteNameLabel.Position = UDim2.new(0, 10, 0, 6)
            RemoteNameLabel.BackgroundTransparency = 1
            RemoteNameLabel.Text = "📡 " .. log.RemoteName .. " (" .. log.Type .. ")"
            RemoteNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            RemoteNameLabel.TextSize = 14
            RemoteNameLabel.Font = Enum.Font.GothamBlack
            RemoteNameLabel.TextXAlignment = Enum.TextXAlignment.Left
            RemoteNameLabel.Parent = Frame
            
            local PatternLabel = Instance.new("TextLabel")
            PatternLabel.Size = UDim2.new(1, -20, 0, 20)
            PatternLabel.Position = UDim2.new(0, 10, 0, 30)
            PatternLabel.BackgroundTransparency = 1
            PatternLabel.Text = "Patterns: " .. (analysis and table.concat(table.keys(analysis.TypeDistribution), ", ") or "None")
            PatternLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
            PatternLabel.TextSize = 10
            PatternLabel.Font = Enum.Font.Gotham
            PatternLabel.TextXAlignment = Enum.TextXAlignment.Left
            PatternLabel.Parent = Frame
            
            local FireBtn = Instance.new("TextButton")
            FireBtn.Size = UDim2.new(0, 60, 0, 28)
            FireBtn.Position = UDim2.new(1, -70, 0, 6)
            FireBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
            FireBtn.Text = "FIRE"
            FireBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            FireBtn.TextSize = 11
            FireBtn.Font = Enum.Font.GothamBlack
            FireBtn.Parent = Frame
            
            local FireCorner = Instance.new("UICorner")
            FireCorner.CornerRadius = UDim.new(0, 8)
            FireCorner.Parent = FireBtn
            
            FireBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    pcall(function()
                        local payloads = GeneratePayload(remote)
                        for _, payload in ipairs(payloads) do
                            if remote:IsA("RemoteEvent") then
                                remote:FireServer(unpack(payload))
                            elseif remote:IsA("RemoteFunction") then
                                remote:InvokeServer(unpack(payload))
                            end
                        end
                    end)
                    FireBtn.Text = "🔥"
                    wait(1)
                    FireBtn.Text = "FIRE"
                end
            end)
            
            local CopyPathBtn = Instance.new("TextButton")
            CopyPathBtn.Size = UDim2.new(0, 60, 0, 28)
            CopyPathBtn.Position = UDim2.new(1, -70, 0, 40)
            CopyPathBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 85)
            CopyPathBtn.Text = "PATH"
            CopyPathBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            CopyPathBtn.TextSize = 11
            CopyPathBtn.Font = Enum.Font.GothamBlack
            CopyPathBtn.Parent = Frame
            
            local CopyPathCorner = Instance.new("UICorner")
            CopyPathCorner.CornerRadius = UDim.new(0, 8)
            CopyPathCorner.Parent = CopyPathBtn
            
            CopyPathBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    pcall(function()
                        setclipboard(remote:GetFullName())
                    end)
                    CopyPathBtn.Text = "✓"
                    wait(1)
                    CopyPathBtn.Text = "PATH"
                end
            end)
            
            y = y + 130
        end
    end
    
    if #VulnDB.NetworkLog == 0 then
        local Empty = Instance.new("TextLabel")
        Empty.Size = UDim2.new(1, 0, 0, 80)
        Empty.Position = UDim2.new(0, 0, 0, y)
        Empty.BackgroundTransparency = 1
        Empty.Text = "🔴 No remote patterns captured yet.\n\n1. Enable LIVE SPY\n2. Play the game normally\n3. This tab will show discovered remotes!"
        Empty.TextColor3 = Color3.fromRGB(120, 120, 140)
        Empty.TextSize = 13
        Empty.Font = Enum.Font.GothamBold
        Empty.TextWrapped = true
        Empty.Parent = Content
        y = y + 90
    end
    
    Content.CanvasSize = UDim2.new(0, 0, 0, y + 20)
end

-- ═══════════════════════════════════════════════════════════════
--  TAB SWITCHING LOGIC
-- ═══════════════════════════════════════════════════════════════

function SwitchTab(tabName)
    ActiveTab = tabName
    for name, btn in pairs(TabButtons) do
        if name == tabName then
            btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        else
            btn.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
        end
    end
    
    if tabName == "Scan" then
        RenderScanTab()
    elseif tabName == "Exploits" then
        RenderExploitsTab()
    elseif tabName == "Network" then
        RenderNetworkTab()
    elseif tabName == "Values" then
        RenderValuesTab()
    elseif tabName == "Scripts" then
        RenderScriptsTab()
    elseif tabName == "Spy" then
        RenderSpyTab()
    end
end

-- ═══════════════════════════════════════════════════════════════
--  UI INTERACTION LOGIC
-- ═══════════════════════════════════════════════════════════════

ScanButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        Panel.Visible = not Panel.Visible
        if Panel.Visible then
            TweenService:Create(Panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -190, 0.5, -300)}):Play()
            SwitchTab(ActiveTab)
        else
            TweenService:Create(Panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0, 120, 0.5, -300)}):Play()
        end
    end
end)

CloseBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        TweenService:Create(Panel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0, 120, 0.5, -300)}):Play()
        wait(0.3)
        Panel.Visible = false
    end
end)

for name, btn in pairs(TabButtons) do
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            SwitchTab(name)
        end
    end)
end

-- Make Panel draggable
local dragging
local dragInput
local dragStart
local startPosition

Panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = Panel.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

-- Initial render
SwitchTab("Scan")

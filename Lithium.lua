-- Lithium | single-file Roblox client Luau, preview only.
-- Right Shift toggles the windows. Click the key in the mini panel to rebind.
-- Requires a Roblox client Luau environment with a LocalPlayer and PlayerGui.
local player = assert(game:GetService("Players").LocalPlayer, "Run on the client")
local playerGui = player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("LithiumPreviewStandalone")
if previous and previous:GetAttribute("LithiumPreview") then previous:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "LithiumPreviewStandalone"
gui:SetAttribute("LithiumPreview",true)
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui
local catalog = Instance.new("Folder",gui)
catalog.Name = "Catalog"
for _,name in {"Weapons","Skins","Wraps","Charms","Effects"} do
    local folder = Instance.new("Folder",catalog)
    folder.Name = name
end
local memory = playerGui:FindFirstChild("LithiumLocalPreviewSave")
if not memory then
    memory = Instance.new("StringValue",playerGui)
    memory.Name = "LithiumLocalPreviewSave"
    memory.Value = ""
end

local populate = (function()
    -- Original geometric samples, local to the preview.
    return function(catalog)
        local function folder(parent,name,class)
            local obj = Instance.new(class or "Folder")
            obj.Name = name
            obj:SetAttribute("Sample",true)
            obj.Parent = parent
            return obj
        end
        local function block(model,x,y,w,h,d,color,angle)
            local p = Instance.new("Part")
            p.Size = Vector3.new(w,h,d)
            p.Anchored = true
            p.CFrame = CFrame.new(x,y,0)*CFrame.Angles(0,0,math.rad(angle or 0))
            p.Color = Color3.fromHex(color)
            p.Material = Enum.Material.SmoothPlastic
            p.Parent = model
            return p
        end
        local function mount(p)
            local a = Instance.new("Attachment")
            a.Name = "CharmMount"
            a.Position = Vector3.new(0,-p.Size.Y/2,p.Size.Z/2)
            a.Parent = p
        end
        local function sample(name,make)
            if catalog.Weapons:FindFirstChild(name) then return end
            local model = folder(catalog.Weapons,name,"Model")
            make(model,"81879C")
            local skins = catalog.Skins:FindFirstChild(name) or folder(catalog.Skins,name)
            for label,color in {Amethyst="AF88FF",Solstice="FF9656",Lagoon="48D2CA"} do
                if not skins:FindFirstChild(label) then make(folder(skins,label,"Model"),color) end
            end
        end
        sample("Battle Axe",function(m,c)
            mount(block(m,0,0,.18,3.8,.18,"38394B"))
            block(m,0,-1.78,.32,.24,.32,c)
            block(m,0,1.25,1.6,.48,.28,c)
            for _,side in {-1,1} do
                block(m,side*.87,1.25,.52,1.18,.23,c)
                block(m,side*1.18,1.25,.12,1.35,.13,"DFE8FF")
                for _,y in {-1,1} do block(m,side*.7,1.25+y*.43,.8,.17,.2,c,side*y*34) end
            end
            block(m,0,1.25,.5,.5,.43,"D8D5F9",45)
        end)
        sample("Assault Rifle",function(m,c)
            block(m,-1.53,.1,1,.63,.34,"393845",8)
            mount(block(m,-.57,-.42,.34,.9,.3,"454755",-16))
            block(m,.25,-.38,.44,1,.32,c,12)
            block(m,1.48,.25,1.55,.2,.2,"393845")
            block(m,0,.25,2.45,.58,.43,c)
            block(m,-.23,.69,.83,.25,.27,"393845")
            for i=0,4 do block(m,.42+i*.16,.25,.085,.28,.46,"303042",15) end
        end)
        for label,color in {Orchid="BE91FA",Ember="FF795D",Aurora="55E4DA"} do
            for _,group in {"Wraps","Charms","Effects"} do
                local parent = catalog[group]
                if parent:FindFirstChild(label) then continue end
                local item = folder(parent,label,group=="Charms" and "Model" or "Folder")
                item:SetAttribute("Color",Color3.fromHex(color))
                item:SetAttribute("Animated",label=="Aurora")
                if group=="Charms" then
                    block(item,0,-.1,.035,.2,.035,"CCCCDD")
                    block(item,0,-.3,.22,.22,.22,color,45)
                    item.WorldPivot = CFrame.identity
                end
            end
        end
    end
end)()

local R = (function()
    local R = {names = {}, categories = {}, models = {}, items = {}}
    local groups = {
        rifles = "Assault Rifle|Burst Rifle|Energy Rifle|Paintball Gun|Uzi|Wildcat",
        marksman = "Bow|Crossbow|Sniper",
        shotguns = "Shotgun|Shorty",
        pistols = "Energy Pistols|Exogun|Flare Gun|Handgun|Revolver|Slingshot|Spray",
        heavy = "Distortion|Flamethrower|Freeze Ray|Grenade Launcher|Minigun|Permafrost|RPG",
        melee = "Battle Axe|Chainsaw|Daggers|Fists|Gunblade|Katana|Knife|Maul|Riot Shield|Scythe|Spear|Trowel",
        utility = "Flashbang|Grappler|Grenade|Holodome|Jump Pad|Medkit|Molotov|Satchel|Smoke Grenade|Subspace Tripmine|War Horn|Warper|Warpstone",
    }
    function R.add(name, category, model)
        if not R.categories[name] then table.insert(R.names,name) end
        R.categories[name] = groups[category] and category or R.categories[name] or "utility"
        R.models[name] = model
    end
    for category, list in groups do
        for name in list:gmatch("[^|]+") do R.add(name,category,nil) end
    end
    populate(catalog)
    for _,model in catalog.Weapons:GetChildren() do
        if model:IsA("Model") and model:FindFirstChildWhichIsA("BasePart",true) then R.add(model.Name,model:GetAttribute("Category"),model) end
    end
    table.sort(R.names)
    local function hasMount(model)
        local socket = model and model:FindFirstChild("CharmMount",true)
        return socket and socket:IsA("Attachment")
    end
    for _,name in R.names do
        local skins = catalog.Skins:FindFirstChild(name)
        local sets = {}
        R.items[name] = sets
        for tab, folder in {skins=skins, wraps=catalog.Wraps, charms=catalog.Charms, ["kill effects"]=catalog.Effects} do
            local entries = {}
            sets[tab] = entries
            for _,obj in folder:GetChildren() do
                local allowed = obj:GetAttribute("Weapons")
                local model = tab=="skins" or tab=="charms"
                if (not allowed or ("|"..allowed.."|"):find("|"..name.."|",1,true))
                    and (not model or (obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart",true))) then
                    entries[obj.Name] = obj
                end
            end
        end
        sets.skins = sets.skins or {}
    end
    function R.get(name,tab,choice)
        return R.items[name][tab][choice or ""]
    end
    function R.compatible(name,tab,item,selection)
        if not item then return true end
        local model = R.get(name,"skins",selection.skins) or R.models[name]
        if tab=="charms" then return hasMount(model) end
        if tab=="wraps" then return model and not model:GetAttribute("NoWrap") end
        return true
    end
    return R
end)()

local U = (function()
    local input = game:GetService("UserInputService")
    local U = {}
    local rgb = Color3.fromHex
    U.bg,U.dark,U.line,U.active = rgb("171719"),rgb("101012"),rgb("3B3B3D"),rgb("39344E")
    U.accent,U.text,U.muted,U.wait = rgb("AEA0F2"),rgb("E5E2EB"),rgb("898590"),rgb("FFD675")
    local offset = UDim2.fromOffset
    function U.new(parent,class,x,y,w,h,color)
        local g = Instance.new(class)
        g.Position,g.Size = offset(x,y),offset(w,h)
        g.BackgroundTransparency = color and 0 or 1
        g.BackgroundColor3 = color or U.dark
        g.BorderSizePixel = 0
        if g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox") then
            g.Font,g.TextSize,g.TextColor3 = Enum.Font.Code,14,U.text
            g.Text = ""
            g.TextTruncate = Enum.TextTruncate.AtEnd
        end
        g.Parent = parent
        return g
    end
    function U.border(obj,color)
        local s = Instance.new("UIStroke")
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Color = color or U.line
        s.Parent = obj
        return s
    end
    function U.label(parent,title,x,y,w,h,color)
        local g = U.new(parent,"TextLabel",x,y,w,h)
        g.Text,g.TextColor3 = title,color or U.text
        g.TextXAlignment = Enum.TextXAlignment.Left
        return g
    end
    function U.button(parent,title,x,y,w,h,action,active,plain)
        local b = U.new(parent,"TextButton",x,y,w,h,U.dark)
        b.Text = title
        if plain then b.BackgroundTransparency = 1
        else U.border(b,active and U.accent or U.line) end
        if active then b.TextColor3 = U.accent end
        b.Activated:Connect(function() action() end)
        return b
    end
    function U.window(root,x,y,w,h,title)
        local f = U.new(root,"Frame",x,y,w,h,U.bg)
        f.Active = true
        local glow = U.border(f,U.accent)
        glow.Thickness,glow.Transparency = 4,.91
        local edge = U.new(f,"Frame",0,0,w,h)
        U.border(edge)
        local head = U.label(f,title,12,0,w-24,30)
        head.Active = true
        U.new(f,"Frame",0,30,w,1,U.line)
        return f,head,glow
    end
    function U.drag(handle,begin)
        handle.Active = true
        handle.InputBegan:Connect(function(event)
            if event.UserInputType==Enum.UserInputType.MouseButton1 or event.UserInputType==Enum.UserInputType.Touch then
                begin(event)
            end
        end)
    end
    function U.motion(connect)
        local drag,move
        connect(input.InputChanged,function(e)
            if drag and (drag.event==e or (drag.UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==Enum.UserInputType.MouseMovement)) then
                move(e.Position-drag.startPos)
            end
        end)
        connect(input.InputEnded,function(e)
            if drag and (e==drag.event or (drag.UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==drag.UserInputType)) then drag=nil end
        end)
        return function(event,callback)
            drag = {event=event,startPos=event.Position,UserInputType=event.UserInputType}
            move = callback
        end
    end
    return U
end)()

local Render = (function()
    local Render = {}
    local function prepare(model)
        local parts = {}
        for _,obj in model:GetDescendants() do
            if obj:IsA("BasePart") then
                obj.Anchored = true
                obj.CanCollide, obj.CanTouch, obj.CanQuery = false,false,false
                table.insert(parts,obj)
            elseif obj:IsA("LuaSourceContainer") or obj:IsA("Constraint") or obj:IsA("JointInstance") then
                obj:Destroy()
            end
        end
        return parts
    end
    
    function Render.build(parent,name,selection)
        local skin = R.get(name,"skins",selection.skins)
        local source = skin or R.models[name]
        if not source or not source:FindFirstChildWhichIsA("BasePart",true) then return end
        local model = source:Clone()
        if not model then return end
        local parts = prepare(model)
        local wrap = R.get(name,"wraps",selection.wraps)
        local charm = R.get(name,"charms",selection.charms)
        local painted, textures = {}, {}
        if wrap and not model:GetAttribute("NoWrap") then
            local tile = wrap:FindFirstChildWhichIsA("Texture")
            for _,part in parts do
                if part:GetAttribute("NoWrap") or part.Transparency==1 then continue end
                for _,child in part:GetChildren() do
                    if child:IsA("Decal") or child:IsA("SurfaceAppearance") then child:Destroy() end
                end
                if part:IsA("MeshPart") then part.TextureID = "" end
                local mesh = part:FindFirstChildWhichIsA("SpecialMesh")
                if mesh then mesh.TextureId = "" end
                part.Color = wrap:GetAttribute("Color") or Color3.new(1,1,1)
                table.insert(painted,part)
                if tile then
                    for _,face in Enum.NormalId:GetEnumItems() do
                        local t = tile:Clone()
                        t.Face = face
                        t.Parent = part
                        table.insert(textures,t)
                    end
                end
            end
        end
        local socket = model:FindFirstChild("CharmMount",true)
        local pendant
        if charm and socket and socket:IsA("Attachment") then
            pendant = charm:Clone()
            prepare(pendant)
            pendant:PivotTo(socket.WorldCFrame)
            pendant.Parent = model
        end
        local box,size = model:GetBoundingBox()
        local center = box:ToObjectSpace(model:GetPivot())
        model.Parent = parent
        local theta,velocity,last = 0,0,nil
        local animated = wrap and wrap:GetAttribute("Animated")
        local spin = charm and charm:GetAttribute("Animated")
        local function step(dt,pose,time,animate)
            model:PivotTo(pose*center)
            if animated and animate then
                local color = Color3.fromHSV((time*.13)%1,.53,1)
                for _,p in painted do p.Color = color end
                for _,t in textures do t.OffsetStudsU = time%100 end
            end
            if pendant then
                local cf = socket.WorldCFrame
                local force = last and math.clamp((cf.Position-last):Dot(cf.RightVector)/math.max(dt,.001),-9,9) or 0
                last = cf.Position
                dt = math.min(dt,.05)
                velocity += (-30*math.sin(theta)-4*velocity+force*2+math.sin(time*3)*2)*dt
                theta = math.clamp(theta+velocity*dt,-1,1)
                pendant:PivotTo(cf*CFrame.Angles(0,animate and spin and time*2 or 0,animate and theta or 0))
            end
        end
        return {step=step,radius=math.max(size.Magnitude*.5,.01),destroy=function()
            model:Destroy()
        end}
    end
    
    -- Viewports use moving geometry because particle emitters need Workspace.
    function Render.burst(parent,item,position,radius,options)
        local group = Instance.new("Model")
        group.Name = "LithiumBurst"
        group.Parent = parent
        local anchor = Instance.new("Part")
        anchor.Anchored,anchor.CanCollide,anchor.CanTouch,anchor.CanQuery = true,false,false,false
        anchor.Transparency = 1
        anchor.Position = position
        anchor.Parent = group
        local shards = {}
        local color = item:GetAttribute("Color") or Color3.fromHex("AEA0F2")
        for i=1,26 do
            local p = anchor:Clone()
            p.Size = Vector3.new(.035,.16,.035)*radius
            p.Color,p.Material = color,Enum.Material.Neon
            p.Parent = group
            shards[p] = Vector3.new(math.cos(i*2.4),math.sin(i*2.4),math.sin(i))*(.48+i/40)*radius
        end
        for _,obj in item:GetDescendants() do
            if obj:IsA("Sound") and options.sound then
                local sound = obj:Clone()
                sound.Looped = false
                sound.Parent = anchor
                sound:Play()
            end
        end
        local age = 0
        return function(dt)
            age += dt
            if age>=3 or not group.Parent then group:Destroy() return true end
            local t = options.anim and math.min(age*1.3,1) or .55
            for p,v in shards do
                if age>.8 then p:Destroy() shards[p]=nil continue end
                p.CFrame = CFrame.new(position+v*(1-(1-t)^3)-Vector3.yAxis*t*t*radius*.35)*CFrame.Angles(0,0,age*6+v.X)
                p.Transparency = t
            end
            return false
        end
    end
    return Render
end)()

local Config = (function()
    local Http = game:GetService("HttpService")
    
    
    local Config = {}
    function Config.defaults()
        return {key="RightShift",scale=1,alpha=0,hue=-1,speed=25,preview=true,anim=true,
            sound=true,notifications=true,auto=false,enabled=true,wraps=true,charms=true,
            ["kill effects"]=true,choices={},stars={}}
    end
    function Config.validKey(key)
        return key and key~=Enum.KeyCode.Unknown and key~=Enum.KeyCode.Slash and key~=Enum.KeyCode.Escape
    end
    local function validate(raw)
        local c = Config.defaults()
        if type(raw)~="table" then return c end
        for key,v in c do
            if type(v)=="boolean" and type(raw[key])=="boolean" then c[key]=raw[key] end
        end
        for key,range in {scale={.6,1.5},alpha={0,.8},hue={-1,360},speed={0,120}} do
            if type(raw[key])=="number" then c[key]=math.clamp(raw[key],range[1],range[2]) end
        end
        local ok,key = pcall(function() return Enum.KeyCode[raw.key] end)
        if ok and Config.validKey(key) then c.key=key.Name end
        for name,tabs in R.items do
            local row = type(raw.choices)=="table" and raw.choices[name]
            if type(row)=="table" then
                c.choices[name]={}
                for tab,items in tabs do
                    if items[row[tab]] then c.choices[name][tab]=row[tab] end
                end
            end
        end
        if type(raw.stars)=="table" then
            for id,v in raw.stars do if type(id)=="string" and v==true then c.stars[id]=true end end
        end
        return c
    end
    function Config.load()
        if memory.Value=="" then return Config.defaults(),"no save yet" end
        local ok,result=pcall(function() return validate(Http:JSONDecode(memory.Value)) end)
        if ok then return result,"loaded" end
        return nil,"invalid config"
    end
    function Config.save(c)
        local ok=pcall(function() memory.Value=Http:JSONEncode(c) end)
        return ok and "saved for session" or "save failed"
    end
    return Config
end)()

local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local c = Config.defaults()
local alive,open,binding,ready = true,true,false,false
local connections = {}
local pending = {}
local function connect(signal,fn)
    table.insert(connections,signal:Connect(fn))
end
local motion = U.motion(connect)
local new,button,label = U.new,U.button,U.label
local offset = UDim2.fromOffset
local root = new(gui,"Frame",0,0,1,1)
root.Size = UDim2.fromScale(1,1)
local main,title,glow = U.window(root,0,0,662,440,"lithium skin changer")
local preview,header,halo = U.window(root,0,0,202,228,"preview")
local panel = new(root,"Frame",0,0,240,32,U.bg)
U.border(panel)
panel.Active = true
panel.ZIndex = 5
preview.ZIndex = 2
local grip = label(panel,"::",5,0,19,32,U.muted)
local draw,refresh,layout,change,unload
local tab,cat,page,name = "skins","all",1,"Assault Rifle"
local favs,zoom,yaw,pitch = false,1,.32,-.17
local sample,burst

local frame = new(main,"Frame",0,31,662,330)
local bar = new(main,"Frame",0,362,662,42)
local search = new(bar,"TextBox",123,6,184,26,U.dark)
search.PlaceholderText = "search ( / )"
search.ClearTextOnFocus = false
U.border(search)
new(main,"Frame",12,405,638,1,U.line)
local dot = new(main,"Frame",14,420,6,6,U.accent)
local status = label(main,"starting",29,406,617,33,U.muted)
local function say(s,important)
    if alive then status.Text = (c.notifications or important) and s or (c.enabled and "ready" or "disabled") end
end
local view = new(preview,"ViewportFrame",6,36,190,186,U.dark)
view.Ambient = Color3.fromRGB(174,168,192)
view.LightDirection = Vector3.new(-1,-1,-.6)
view.LightColor = Color3.new(1,1,1)
view.Active = true
local world = Instance.new("WorldModel",view)
local camera = Instance.new("Camera",view)
camera.FieldOfView = 36
view.CurrentCamera = camera
local note = label(preview,"",9,192,184,26,U.muted)
note.TextXAlignment = Enum.TextXAlignment.Center
local scales,positions = {},{}
local function place(f,x,y)
    local sz = root.AbsoluteSize
    local s = scales[f].Scale
    f.Position = offset(math.clamp(x,0,math.max(0,sz.X-f.Size.X.Offset*s)),
        math.clamp(y,0,math.max(0,sz.Y-f.Size.Y.Offset*s)))
end
for f,h in {[main]=title,[preview]=header,[panel]=grip} do
    scales[f]=Instance.new("UIScale",f)
    U.drag(h,function(e)
        local start = f.Position
        motion(e,function(delta)
            positions[f]=true
            place(f,start.X.Offset+delta.X,start.Y.Offset+delta.Y)
        end)
    end)
end
layout = function()
    local size = root.AbsoluteSize
    local s = math.max(.1,math.min(c.scale,(size.X-20)/(c.preview and 878 or 662),(size.Y-62)/440))
    scales[main].Scale,scales[preview].Scale = s,s
    scales[panel].Scale = math.clamp(size.X/260,.3,1)
    local x,y = (size.X-(c.preview and 878 or 662)*s)/2,(size.Y-440*s+34)/2
    for f,p in {[main]={x,y},[preview]={x+676*s,y},[panel]={size.X-252,9}} do
        place(f,positions[f] and f.Position.X.Offset or p[1],positions[f] and f.Position.Y.Offset or p[2])
    end
end
connect(root:GetPropertyChangedSignal("AbsoluteSize"),layout)
local function effective(weapon)
    local result = {}
    if c.enabled then
        for k,v in c.choices[weapon] or {} do
            if k=="skins" or c[k] then result[k]=v end
        end
    end
    return result
end
local function clearEffects()
    if burst then burst(4) end
    burst=nil
end
refresh = function()
    if sample then sample.destroy() sample=nil end
    if burst then burst(4) burst=nil end
    
    if not preview.Visible then return end
    local selection = effective(name)
    local source = R.get(name,"skins",selection.skins) or R.models[name]
    local ok,result = pcall(Render.build,world,name,selection)
    sample = ok and result or nil
    note.Text = not sample and "model unavailable" or (source:GetAttribute("Sample") and "demo" or "")
end
local toggleButton,keyButton
local function visible()
    main.Visible,preview.Visible = open,open and c.preview
    toggleButton.Text = open and "hide menu" or "show menu"
    keyButton.Text = binding and "press key..." or c.key
    layout()
end
local function toggle()
    open,binding = not open,false
    visible()
    refresh()
end
local function bind()
    binding = not binding
    visible()
end
toggleButton = button(panel,"hide menu",25,5,89,22,toggle)
keyButton = button(panel,"RightShift",120,5,114,22,bind,true)
local revision = 0
local function save()
    revision+=1
    say("saving...",true)
    say(Config.save(c),true)
end
change = function(message)
    revision+=1
    local ticket = revision
    if c.auto then
        task.delay(.3,function()
            if alive and ticket==revision then save() end
        end)
    end
    if not c.enabled or not c["kill effects"] then clearEffects() end
    draw()
    refresh()
    say(message)
end
local function setChoice(weapon,value)
    local row = c.choices[weapon] or {}
    row[tab]=value
    c.choices[weapon]=next(row) and row or nil
end
local messages = {skins="skin applied",wraps="wrap applied",charms="charm applied",["kill effects"]="kill effect enabled"}
local function equip(value)
    setChoice(name,value)
    change(value and messages[tab] or "restored")
end
local function matches(str)
    return string.find(str:lower(),search.Text:lower(),1,true)~=nil
end
local function starID(value)
    return tab.."|"..(tab=="skins" and name or "").."|"..value
end
local function eligible(weapon,item)
    return R.compatible(weapon,tab,item,c.choices[weapon] or {})
end
local function showEffect()
    local item = R.get(name,tab,effective(name)[tab])
    if not item then say("select and enable an effect",true) return end
    if not c.preview then say("enable preview in settings",true) return end
    if burst then burst(4) end
    burst = Render.burst(world,item,Vector3.zero,sample and sample.radius or 1,c)
end
local function options()
    local row = c.choices[name] or {}
    local items = R.items[name][tab]
    local list = {}
    for value,item in items do
        if (matches(name) or matches(value)) and (not favs or c.stars[starID(value)]) and eligible(name,item) then
            table.insert(list,value)
        end
    end
    table.sort(list)
    local sc = new(frame,"ScrollingFrame",307,87,342,218,U.dark)
    U.border(sc)
    sc.ScrollBarThickness = 3
    sc.ScrollBarImageColor3 = U.accent
    sc.CanvasSize = offset(0,(#list+1)*22)
    local function entry(i,value)
        local y = i*22
        local active = row[tab]==value
        local b = button(sc,"  "..(value or "(default)"),0,y,305,22,function() equip(value) end,active,true)
        b.TextXAlignment = Enum.TextXAlignment.Left
        if active then b.BackgroundTransparency=0 b.BackgroundColor3=U.active end
        if not value then return end
        local id = starID(value)
        button(sc,c.stars[id] and "★" or "☆",306,y,30,22,function()
            c.stars[id]=not c.stars[id] or nil
            change("favorites updated")
        end,c.stars[id],true)
        if tab=="wraps" then
            local item = items[value]
            local chip = new(sc,"ImageLabel",277,y+3,16,16,item:GetAttribute("Color") or U.text)
            local tile = item:FindFirstChildWhichIsA("Texture")
            if tile then chip.Image=tile.Texture end
            b.Size=offset(274,22)
        end
    end
    entry(0,nil)
    for i,v in list do entry(i,v) end
    if #list==0 then label(sc,"no matching cosmetics",15,25,305,22,U.muted) end
    if tab=="skins" then
        label(frame,name,308,308,338,21,U.muted)
        return
    end
    button(frame,c[tab] and "[x]" or "[ ]",307,309,40,20,function()
        c[tab]=not c[tab] change(c[tab] and "enabled" or "disabled")
    end,c[tab])
    button(frame,"apply all",354,309,93,20,function()
        local value = row[tab]
        local count=0
        for _,weapon in R.names do
            local item=R.get(weapon,tab,value)
            if not value or (item and eligible(weapon,item)) then setChoice(weapon,value) count+=1 end
        end
        change("updated "..count.." weapons")
    end)
    if tab~="charms" then
        button(frame,"random",454,309,82,20,function()
            if #list>0 then equip(list[math.random(#list)]) else say("no matching items",true) end
        end)
    end
    if tab=="kill effects" then button(frame,"preview",543,309,105,20,showEffect) end
end
local function settings()
    label(frame,"menu key",17,61,125,25,U.muted)
    button(frame,c.key,155,61,147,24,bind,true)
    local function adjust(index,text,key,step,lo,hi,suffix)
        local y = 63+index*39
        label(frame,text,17,y,139,25,U.muted)
        local function shift(d)
            c[key]=math.clamp(math.round((c[key]+step*d)*100)/100,lo,hi)
            change("settings updated")
        end
        button(frame,"-",155,y,28,24,function() shift(-1) end)
        local value = suffix=="%" and math.round(c[key]*100) or c[key]
        label(frame,tostring(value)..suffix,199,y,72,24,U.accent)
        button(frame,"+",274,y,28,24,function() shift(1) end)
    end
    adjust(1,"ui scale","scale",.05,.6,1.5,"%")
    adjust(2,"transparency","alpha",.05,0,.8,"%")
    adjust(3,"rotation","speed",5,0,120,"°/s")
    label(frame,"accent",17,221,125,24,U.muted)
    for i=0,11 do
        local chip=button(frame,"",113+i*16,224,14,17,function()
            c.hue=i*30 change("accent updated")
        end,false,true)
        chip.BackgroundTransparency=0
        chip.BackgroundColor3=Color3.fromHSV(i/12,.38,1)
    end
    for i,pair in {{"preview","preview"},{"anim","animations"},{"sound","cosmetic sounds"},{"notifications","notifications"},{"auto","auto-save selections"}} do
        local key=pair[1]
        local b=button(frame,(c[key] and "[x] " or "[ ] ")..pair[2],349,61+(i-1)*39,288,25,function()
            c[key]=not c[key]
            change("settings updated")
        end,c[key],true)
        b.TextXAlignment=Enum.TextXAlignment.Left
    end
    button(frame,"save config",16,282,147,28,save)
    button(frame,"load config",175,282,147,28,function()
        local loaded,msg=Config.load()
        if not alive then return end
        if loaded and msg=="loaded" then
            revision+=1 c=loaded clearEffects() draw() refresh()
        end
        say(msg,true)
    end)
    button(frame,"reset config",334,282,147,28,function()
        c=Config.defaults() positions={} clearEffects() change("reset in memory")
    end)
    button(frame,"unload ui",493,282,150,28,unload)
end
local function listWeapons()
    local x=13
    for _,category in {"all","rifles","marksman","shotguns","pistols","heavy","melee","utility"} do
        local w = 79
        button(frame,category,x,47,w,27,function()
            cat,page=category,1 draw()
        end,category==cat,true)
        if category==cat then new(frame,"Frame",x+5,74,w-10,1,U.accent) end
        x+=w
    end
    local list={}
    for _,weapon in R.names do
        if cat~="all" and cat~=R.categories[weapon] then continue end
        local match=matches(weapon)
        for value in R.items[weapon][tab] do
            if matches(value) then match=true break end
        end
        if match then table.insert(list,weapon) end
    end
    local pages=math.max(1,math.ceil(#list/12))
    page=math.clamp(page,1,pages)
    local left=new(frame,"Frame",13,87,280,242,U.dark)
    U.border(left)
    local first=(page-1)*12+1
    local previous=name
    if #list>0 and not table.find(list,name,first) then name=list[first] end
    if #list>0 and table.find(list,name)>first+11 then name=list[first] end
    for i=first,math.min(first+11,#list) do
        local weapon=list[i]
        local y=(i-first)*18
        local b=button(left,"  "..weapon,0,y,280,18,function()
            name=weapon zoom=1 draw() refresh()
        end,false,true)
        b.TextXAlignment=Enum.TextXAlignment.Left
        if name==weapon then b.BackgroundTransparency=0 b.BackgroundColor3=U.active end
        if not ready or pending[weapon] then label(left,"wait",237,y,40,18,U.wait)
        elseif next(effective(weapon)) then label(left,"on",247,y,30,18,Color3.fromHex("B6A8FF")) end
    end
    if #list==0 then label(left,"no matching weapons",12,4,255,24,U.muted) end
    local function advance(d)
        page=(page-1+d)%pages+1
        draw()
    end
    button(left,"<",82,218,25,21,function() advance(-1) end,false,true)
    local indicator=label(left,page.."/"..pages,108,218,64,21,U.muted)
    indicator.TextXAlignment=Enum.TextXAlignment.Center
    button(left,">",173,218,25,21,function() advance(1) end,false,true)
    if previous~=name then zoom=1 refresh() end
    if #list>0 then options() end
end
draw = function()
    frame:ClearAllChildren()
    for _,child in bar:GetChildren() do if child~=search then child:Destroy() end end
    U.accent=c.hue<0 and Color3.fromHex("AEA0F2") or Color3.fromHSV(c.hue/360,.38,1)
    dot.BackgroundColor3,glow.Color,halo.Color,keyButton.TextColor3=U.accent,U.accent,U.accent,U.accent
    keyButton.UIStroke.Color=U.accent
    main.BackgroundTransparency,preview.BackgroundTransparency=c.alpha,c.alpha
    visible()
    for i,key in {"skins","wraps","charms","kill effects","settings"} do
        button(frame,key,13+(i-1)*129,11,119,26,function()
            tab=key page=1 search.Text="" draw()
        end,key==tab)
    end
    if tab=="settings" then settings() else listWeapons() end
    button(bar,c.enabled and "[x] enabled" or "[ ] enabled",11,6,106,26,function()
        c.enabled=not c.enabled change(c.enabled and "ready" or "disabled")
    end,c.enabled,true)
    button(bar,"favs",316,6,68,26,function()
        if tab=="settings" then tab="skins" end
        favs=not favs draw()
    end,favs)
    button(bar,"restore",444,6,92,26,function()
        c.choices[name]=nil change("restored")
    end)
    button(bar,"clear all",546,6,103,26,function()
        c.choices={} clearEffects() change("restored")
    end)
end
unload = function()
    if not alive then return end
    alive=false
    for _,connection in connections do connection:Disconnect() end
    clearEffects() 
    if sample then sample.destroy() end
    if c.auto then Config.save(c) end
    gui:Destroy()
end
connect(gui.Destroying,function()
    if not alive then return end
    alive=false
    for _,connection in connections do connection:Disconnect() end
    clearEffects() 
end)
connect(search:GetPropertyChangedSignal("Text"),function()
    if tab=="settings" then tab="skins" end
    page=1 draw()
end)
connect(input.InputBegan,function(e,processed)
    if e.UserInputType~=Enum.UserInputType.Keyboard or input:GetFocusedTextBox() then return end
    local key=e.KeyCode
    if binding then
        binding=false
        if Config.validKey(key) then c.key=key.Name change("key updated") else visible() end
        return
    end
    if processed then return end
    if key.Name==c.key then toggle()
    elseif open and key==Enum.KeyCode.Slash then
        task.defer(function() if alive then search:CaptureFocus() end end)
    end
end)
U.drag(view,function(e)
    local a,b=yaw,pitch
    motion(e,function(d)
        yaw=a+d.X*.015 pitch=math.clamp(b+d.Y*.015,-1.4,1.4)
    end)
end)
connect(view.InputChanged,function(e)
    if e.UserInputType==Enum.UserInputType.MouseWheel then zoom=math.clamp(zoom+e.Position.Z*.1,.5,2.5) end
end)
connect(run.RenderStepped,function(dt)
    if not alive then return end
    local time=os.clock()
    if preview.Visible then
        if c.anim and not input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then yaw+=math.rad(c.speed)*dt end
        camera.CFrame=CFrame.new(0,0,(sample and sample.radius or 1)*3.6/zoom)
        if sample then sample.step(dt,CFrame.Angles(pitch,yaw,0),time,c.anim) end
        if burst and burst(dt) then burst=nil end
    end
end)
draw()
refresh()
say("loading cosmetics...",true)
local provider = game:GetService("ContentProvider")
local queue = {}
for _,weapon in R.names do
    local assets = {}
    if R.models[weapon] then table.insert(assets,R.models[weapon]) end
    for _,skin in R.items[weapon].skins do table.insert(assets,skin) end
    if #assets>0 then
        pending[weapon]=true
        table.insert(queue,{weapon,assets})
    end
end
task.spawn(function()
    for _,pair in queue do
        if not alive then return end
        pcall(provider.PreloadAsync,provider,pair[2])
        pending[pair[1]]=nil
        if alive and ready and tab~="settings" then draw() end
    end
end)
local loaded,msg=Config.load()
if alive then
    if loaded and revision==0 then c=loaded end
    ready=true
    draw() refresh()
    say(loaded and (c.enabled and "ready" or "disabled") or msg,true)
end

local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))

local FOVCircle = {}
FOVCircle.__index = FOVCircle

local function Create(Class, Props)
    local Obj = Instance.new(Class)
    for k, v in next, Props do
        if k ~= "Parent" then Obj[k] = v end
    end
    if Props.Parent then Obj.Parent = Props.Parent end
    return Obj
end

local Dir = "FOVCircle"
if not isfolder(Dir) then makefolder(Dir) end
if not isfile(Dir .. "/GlowCircle.png") then
    writefile(Dir .. "/GlowCircle.png", game:HttpGet("https://pasted-detected.online/glowCircle.png"))
end

local Gui = Create("ScreenGui", {
    IgnoreGuiInset = true,
    DisplayOrder = 2,
    Parent = gethui(),
})

function FOVCircle.New(Config)
    Config = Config or {}

    local Self = setmetatable({}, FOVCircle)

    Self.Saturation = Config.Saturation or 0.45
    Self.LerpSpeed = Config.LerpSpeed or 0.15
    Self.LerpEnabled = Config.LerpEnabled ~= false
    Self.GlowIntensity = Config.GlowIntensity or 0.8
    Self.GlowScale = Config.GlowScale or 1.13
    Self.PositionFunction = Config.PositionFunction or nil
    Self._Rotation = 0
    Self._CurrentPosition = Vector2.new(0, 0)

    Self.Holder = Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 460, 0, 460),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Visible = true,
        Parent = Gui,
    })

    Self.Outline = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 1,
        Parent = Self.Holder,
    })

    Self.Inline = Create("Frame", {
        BackgroundTransparency = 1,
        ZIndex = 2,
        Size = UDim2.new(1, 2, 1, 2),
        Position = UDim2.new(0, -1, 0, -1),
        Parent = Self.Outline,
    })

    Self.Glow = Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(Self.GlowScale, 0, Self.GlowScale, 0),
        Image = getcustomasset(Dir .. "/GlowCircle.png"),
        ImageTransparency = 1 - Self.GlowIntensity,
        ZIndex = 0,
        Parent = Self.Outline,
    })

    Create("UIStroke", { Thickness = 4, Color = Color3.new(0, 0, 0), Enabled = false, Parent = Self.Outline })
    Self.InlineStroke = Create("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1), Parent = Self.Inline })

    Self.InlineGradient = Create("UIGradient", { Parent = Self.InlineStroke })
    Self.GlowGradient = Create("UIGradient", {
        Transparency = NumberSequence.new(1 - Self.GlowIntensity),
        Parent = Self.Glow,
    })

    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Self.Outline })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Self.Inline })

    Self._RenderConnection = RunService.RenderStepped:Connect(function(DeltaTime)
        Self:_Update(DeltaTime)
    end)

    return Self
end

function FOVCircle:_Update(DeltaTime)
    if self.PositionFunction then
        local Target = self.PositionFunction()

        if self.LerpEnabled then
            local Alpha = 1 - math.pow(1 - self.LerpSpeed, DeltaTime * 60)
            self._CurrentPosition = self._CurrentPosition:Lerp(Target, Alpha)
        else
            self._CurrentPosition = Target
        end

        self.Holder.Position = UDim2.fromOffset(self._CurrentPosition.X, self._CurrentPosition.Y)
    end

    if self._SpinActive then
        self._Rotation = (self._Rotation + 1.2 * DeltaTime * 60) % 360
        self.InlineGradient.Rotation = self._Rotation
        self.GlowGradient.Rotation = self._Rotation
    end

    if self._RainbowActive then
        local Time = tick() * 0.3
        local Keypoints = {}
        for Index = 0, 1, 0.1 do
            Keypoints[#Keypoints + 1] = ColorSequenceKeypoint.new(
                Index,
                Color3.fromHSV((Time + Index * 0.33) % 1, self.Saturation, 1)
            )
        end
        local Sequence = ColorSequence.new(Keypoints)
        self.InlineGradient.Color = Sequence
        self.GlowGradient.Color = Sequence
    end
end

function FOVCircle:SetPosition(Position)
    self._CurrentPosition = Position
    self.Holder.Position = UDim2.fromOffset(Position.X, Position.Y)
end

function FOVCircle:SetPositionFunction(Function)
    self.PositionFunction = Function
end

function FOVCircle:SetRadius(Radius)
    self.Holder.Size = UDim2.new(0, Radius, 0, Radius)
    local GlowOffset = Radius * (self.GlowScale - 1)
    self.Glow.Size = UDim2.new(0, Radius + GlowOffset, 0, Radius + GlowOffset)
end

function FOVCircle:SetColor(Color1, Color2)
    local Sequence = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color1),
        ColorSequenceKeypoint.new(1, Color2),
    })
    self.InlineGradient.Color = Sequence
    self.GlowGradient.Color = Sequence
end

function FOVCircle:SetGlowIntensity(Intensity)
    self.GlowIntensity = math.clamp(Intensity, 0, 1)
    self.Glow.ImageTransparency = 1 - self.GlowIntensity
    self.GlowGradient.Transparency = NumberSequence.new(1 - self.GlowIntensity)
end

function FOVCircle:SetGlowScale(Scale)
    self.GlowScale = Scale
    local Radius = self.Holder.Size.X.Offset
    local GlowOffset = Radius * (Scale - 1)
    self.Glow.Size = UDim2.new(0, Radius + GlowOffset, 0, Radius + GlowOffset)
end

function FOVCircle:SetLerpSpeed(Speed)
    self.LerpSpeed = math.clamp(Speed, 0, 1)
end

function FOVCircle:SetLerpEnabled(State)
    self.LerpEnabled = State
end

function FOVCircle:SetSpin(State)
    self._SpinActive = State
    if not State then
        self._Rotation = 0
        self.InlineGradient.Rotation = 0
        self.GlowGradient.Rotation = 0
    end
end

function FOVCircle:SetRainbow(State)
    self._RainbowActive = State
end

function FOVCircle:SetVisible(State)
    self.Holder.Visible = State
end

function FOVCircle:Destroy()
    if self._RenderConnection then
        self._RenderConnection:Disconnect()
        self._RenderConnection = nil
    end
    self.Holder:Destroy()
end

return FOVCircle

---- main.lua ----

-- 1. SETUP THE GAME WORLD
local Map = {
	{1,1,1,1,1,1,1,1,1,1,1,1,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,1,1,0,0,0,0,0,1},
	{1,0,0,0,0,1,1,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,1,1,0,0,0,0,0,1},
	{1,0,0,0,0,1,1,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1},
	{1,0,0,0,0,0,0,0,0,0,0,0,1}
}

-- Explicitily define width and height limits based on your actual map array length
local Map_Width = 13
local Map_Height = 18
local Tile_Size = 64

-- 2. SETUP PLAYER VARIABLES
local Player = {
	X = 120,
	Y = 120,
	Angle = 0,     -- Facing right (in radians)
	Speed = 350,   -- Pixels per second
	Rot_Speed = 3   -- Radians per second
}

-- 3. RAYCASTING CONFIGURATION
local Field_0f_View = math.rad(60)  -- 60-degree field of view

-- System variables handled dynamically in love.load
local Number_of_Rays, Screen_Height, Horizon

function love.load()
	-- Grabbing the resolution you chosen in conf.lua automatically
	Number_of_Rays = love.graphics.getWidth()
	Screen_Height = love.graphics.getHeight()
	Horizon = Screen_Height / 2
	love.window.setTitle(" Mad-Ramx's Raycaster - L0VE2D - Scaled Mode ")
end

function love.update(dt)
	-- W_A_S_D CONTROLS: Handle Rotation / Turning View (A = Left, D = Right)
	if love.keyboard.isDown("a") then
		Player.Angle = Player.Angle - Player.Rot_Speed * dt
	end
	if love.keyboard.isDown("d") then
		Player.Angle = Player.Angle + Player.Rot_Speed * dt
	end

	-- W_A_S_D CONTROLS: Handle Movement (W = Forward, S = Backward)
	local Move_X, Move_Y = 0, 0
	if love.keyboard.isDown("w") then
		Move_X = math.cos(Player.Angle) * Player.Speed * dt
		Move_Y = math.sin(Player.Angle) * Player.Speed * dt
	end
	if love.keyboard.isDown("s") then
		Move_X = - math.cos(Player.Angle) * Player.Speed * dt
		Move_Y = - math.sin(Player.Angle) * Player.Speed * dt
	end

	-- Simple Collision Check: Only move if the target tile isn't a wall (1)
	local Check_X = math.floor((Player.X + Move_X) / Tile_Size) + 1
	local Check_Y = math.floor((Player.Y + Move_Y) / Tile_Size) + 1

	if Map[Check_Y] and Map[Check_Y][Check_X] == 0 then
        Player.X = Player.X + Move_X
        Player.Y = Player.Y + Move_Y
    end
end

function love.draw()
    -- Draw Floor (Bottom half of screen)
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", 0, Horizon, Number_of_Rays, Horizon)

     -- Draw Ceiling (Top half of screen)
    love.graphics.setColor(0.1, 0.1, 0.3)
    love.graphics.rectangle("fill", 0, 0, Number_of_Rays, Horizon)

     -- RAYCASTING CORE LOOP
    local Start_Angle = Player.Angle - (Field_0f_View / 2)
    local Angle_Step = Field_0f_View / Number_of_Rays

    for i = 0, Number_of_Rays - 1 do
        local Ray_Angle = Start_Angle + (i * Angle_Step)
        local Distance = 0
        local Hit_Wall = false
    
        local Cos_A = math.cos(Ray_Angle)
        local Sin_A = math.sin(Ray_Angle)
    
        -- Step forward in tiny increments (increased limit to 1200 for the larger window space)
        while not Hit_Wall and Distance < 1200 do
            Distance = Distance + 1
            local Ray_X = Player.X + Cos_A * Distance
            local Ray_Y = Player.Y + Sin_A * Distance
    
            local Tile_X = math.floor(Ray_X / Tile_Size) + 1
            local Tile_Y = math.floor(Ray_Y / Tile_Size) + 1

            -- FIXED: Checked against the accurate map dimensions
            if Tile_Y < 1 or Tile_Y > Map_Height or Tile_X < 1 or Tile_X > Map_Width then
                Hit_Wall = true
            elseif Map[Tile_Y][Tile_X] == 1 then
                Hit_Wall = true
            end
        end
                
        -- FIX FISH-EYE LENS EFFECT
        local Corrected_Distance = Distance * math.cos(Ray_Angle - Player.Angle)
                
        -- WALL PROJECTION
        -- FIXED: Uses screenHeight to dynamically size walls relative to resolution
        local Wall_Height = (Tile_Size * (Screen_Height * 0.75)) / (Corrected_Distance + 0.0001)
                
        if Wall_Height > Screen_Height then Wall_Height = Screen_Height end
                
        -- SHADING EFFECT
        local Color_Intensity = 1 - (Corrected_Distance / 800)
        if Color_Intensity < 0.1 then Color_Intensity = 0.1 end
        love.graphics.setColor(0, Color_Intensity, Color_Intensity * 0.5) -- Teal walls
                
        -- DRAW THE VERTICAL WALL STRIP
        local X_Position = i
        local Y_Start = Horizon - (Wall_Height / 2)
        local Y_End = Y_Start + Wall_Height
        love.graphics.line(X_Position, Y_Start, X_Position, Y_End)
    end
                
    -- DRAW INSTRUCTIONS
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Use W / S to move forward and backward", 10, 10)
    love.graphics.print("Use A / D to look left and right", 10, 25)
end

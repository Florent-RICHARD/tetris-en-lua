-- Cette ligne permet d'afficher des traces dans la console pendant l'éxécution
io.stdout:setvbuf('no')

-- Empèche Love de filtrer les contours des images quand elles sont redimentionnées
-- Indispensable pour du pixel art
love.graphics.setDefaultFilter("nearest")

-- Cette ligne permet de déboguer pas à pas dans ZeroBraneStudio
if arg[#arg] == "-debug" then require("mobdebug").start() end

math.randomseed(love.timer.getTime())

local Tetros = {}

Tetros[1] = {}

Tetros[1].shape = { {
    {0,0,0,0},
    {1,1,1,1},
    {0,0,0,0},
    {0,0,0,0}
  },
  {
    {0,0,1,0},
    {0,0,1,0},
    {0,0,1,0},
    {0,0,1,0}
    } }

Tetros[1].color = {255/255,0,0}

Tetros[2] = {}

Tetros[2].shape = { {
    {0,0,0,0},
    {0,1,1,0},
    {0,1,1,0},
    {0,0,0,0}
    } }

Tetros[2].color = {0,71/255,222/255}

Tetros[3] = {}

Tetros[3].shape = { {
    {0,0,0},
    {1,1,1},
    {0,0,1},
  },
  {
    {0,1,0},
    {0,1,0},
    {1,1,0},
  },
  {
    {1,0,0},
    {1,1,1},
    {0,0,0},
  },
  {
    {0,1,1},
    {0,1,0},
    {0,1,0},
    } }

Tetros[3].color = {222/255,184/255,0}

Tetros[4] = {}

Tetros[4].shape = { {
    {0,0,0},
    {1,1,1},
    {1,0,0},
  },
  {
    {1,1,0},
    {0,1,0},
    {0,1,0},
  },
  {
    {0,0,1},
    {1,1,1},
    {0,0,0},
  },
  {
    {1,0,0},
    {1,0,0},
    {1,1,0},
  } }

Tetros[4].color = {222/255,0,222/255}

Tetros[5] = {}

Tetros[5].shape = { {
    {0,0,0},
    {0,1,1},
    {1,1,0},
  },
  {
    {0,1,0},
    {0,1,1},
    {0,0,1},
  },
  {
    {0,0,0},
    {0,1,1},
    {1,1,0},
  },
  {
    {0,1,0},
    {0,1,1},
    {0,0,1},
    } }

Tetros[5].color = {255/255,151/255,0}

Tetros[6] = {}

Tetros[6].shape = { {
    {0,0,0},
    {1,1,1},
    {0,1,0},
  },
  {
    {0,1,0},
    {1,1,0},
    {0,1,0},
  },
  {
    {0,1,0},
    {1,1,1},
    {0,0,0},
  },
  {
    {0,1,0},
    {0,1,1},
    {0,1,0},
  } }

Tetros[6].color = {71/255,184/255,0}

Tetros[7] = {}

Tetros[7].shape = { {
    {0,0,0},
    {1,1,0},
    {0,1,1},
  },
  {
    {0,1,0},
    {1,1,0},
    {1,0,0},
  },
  {
    {0,0,0},
    {1,1,0},
    {0,1,1},
  },
  {
    {0,1,0},
    {1,1,0},
    {1,0,0},
  } }

Tetros[7].color = {0,184/255,151/255}


local currentTetros = {}
currentTetros.shapeid = 1
currentTetros.rotation = 1
currentTetros.position = { x=0, y=0 }

local Grid = {}
Grid.offsetX = 0
Grid.width = 10
Grid.height = 20
Grid.cellSize = 0
Grid.cells = {}
-------------------------------------------------------------------------------------------------------------------------------------
local Bonus = {}
Bonus = {}
Bonus.img = love.graphics.newImage("life.png")
Bonus.imgWidth = Bonus.img:getWidth()
Bonus.x = 0
Bonus.y = 0
Bonus.rayon = 10
Bonus.blocked = false
-------------------------------------------------------------------------------------------------------------------------------------
local dropSpeed = 1
local dropSpeed2 = 0.5
local dropSpeed3 = timerDrop3
local timerDrop = 1
local timerDrop2 = 0.5
local timerDrop3 = math.random(10,15)
local pauseForceDrop = false

local sndMusicMenu
local sndMusicPlay
local sndMusicGameover
local gameState = ""

local score = 0
local level = 0
local line = 0

local fontMenu
local fontScore
local menuSin = 0

local bag = {}

function InitBag()
  bag = {}
  for n=1,#Tetros do
    table.insert(bag,n)
    table.insert(bag,n)
    table.insert(bag,n)
    table.insert(bag,n)
  end
end

function InitialisationTime()
  dropSpeed = 1
  dropSpeed2 = 0.5
  dropSpeed3 = timerDrop3
  dropSpeed = 1
  timerDrop2 = 0.5
  timerDrop3 = math.random(60,180)
end

function SpawnTetros()
  local nBag = math.random(1,#bag)
  local new = bag[nBag]
  table.remove(bag,nBag)
  if #bag == 0 then
    InitBag()
  end
  currentTetros.shapeid = new
  currentTetros.rotation = 1
  local tetrosWidth = #Tetros[currentTetros.shapeid].shape[currentTetros.rotation][1]
  currentTetros.position.x = (math.floor((Grid.width - tetrosWidth) / 2)) + 1
  currentTetros.position.y = 1
  pauseForceDrop = true
  timerDrop = dropSpeed
  
  if Collide() then
    StartGameover()
  end
end
-------------------------------------------------------------------------------------------------------------------------------------
function SpawnBonus()
    Bonus.x = Grid.offsetX - Bonus.imgWidth
    Bonus.y = 0
end
-------------------------------------------------------------------------------------------------------------------------------------
function Transfer()
  
  local Shape = Tetros[currentTetros.shapeid].shape[currentTetros.rotation]
  
  for l=1, #Shape do
    for c=1, #Shape[l] do
      local cGrid = (c-1) + currentTetros.position.x
      local lGrid = (l-1) + currentTetros.position.y
      if Shape[l][c] ~= 0 then
        Grid.cells[lGrid][cGrid] = currentTetros.shapeid
      end
    end
  end
end

function RemoveLineGrid(pLine)
  
  -- On remonte du bas vers le haut à partir de pLine
  for l=pLine,2,-1 do
    for c=1,Grid.width do
      Grid.cells[l][c] = Grid.cells[l-1][c]
    end
  end
end

function Collide()
  
  local Shape = Tetros[currentTetros.shapeid].shape[currentTetros.rotation]
  
  for l=1, #Shape do
    for c=1, #Shape[l] do
      local cGrid = (c-1) + currentTetros.position.x
      local lGrid = (l-1) + currentTetros.position.y
      if Shape[l][c] == 1 then
        if cGrid <=0 or cGrid > Grid.width then
          return true
        end
        if lGrid > Grid.height then
          return true
        end
        if Grid.cells[lGrid][cGrid] ~= 0 then
          return true
        end
      end
    end
  end
  return false
end

function InitGrid()
  local h = hauteur / Grid.height
  Grid.cellSize = h
  
  Grid.offsetX = (largeur / 2) - ((Grid.cellSize * Grid.width) / 2)
  
  Grid.cells = {}
  for l=1,Grid.height do
    Grid.cells[l] = {}
    for c=1,Grid.width do
      Grid.cells[l][c] = 0
    end
  end
end

function StartGame()
  
  love.graphics.setFont(fontScore)
  gameState = "play"
  InitialisationTime()
  Bonus.blocked = false
  sndMusicMenu:stop()
  sndMusicPlay:play()
  InitBag()
  SpawnTetros()
  SpawnBonus()
  
  score = 0
  level = 1
  line = 0
  
end

function StartMenu()
  love.graphics.setFont(fontMenu)
  gameState = "menu"
  dropSpeed = 1
  dropSpeed2 = 0.5
  sndMusicPlay:stop()
  sndMusicGameover:stop()
  sndMusicMenu:play()
end

function StartGameover()
  love.graphics.setFont(fontMenu)
  gameState = "gameover"
  dropSpeed = 1
  dropSpeed2 = 0.5
  sndMusicPlay:stop()
  sndMusicMenu:stop()
  sndMusicGameover:play()
end

function love.load()
  
  sndLevel = love.audio.newSource("levelup.wav","static")
  sndLine = love.audio.newSource("line.wav","static")

  sndMusicMenu = love.audio.newSource("tetris-gameboy-01.mp3","static")
  sndMusicMenu:setLooping(true)
  sndMusicPlay = love.audio.newSource("tetris-gameboy-02.mp3","static")
  sndMusicPlay:setLooping(true)
  sndMusicGameover = love.audio.newSource("tetris-gameboy-04.mp3","static")
  sndMusicGameover:setLooping(true)
  
  fontMenu = love.graphics.newFont("blocked.ttf", 50)
  fontScore = love.graphics.newFont("blocked.ttf", 30)
  love.graphics.setFont(fontMenu)
  
  love.keyboard.setKeyRepeat(true)
  
  largeur = love.graphics.getWidth()
  hauteur = love.graphics.getHeight()
  
  InitGrid()
  StartMenu()
  
end

function UpdateMenu(dt)
  menuSin = menuSin + 60*5*dt
end

function ManageLevel()
  local newLevel = math.floor(line / 10) + 1
  if newLevel <= 20 then
    if newLevel > level then
      sndLevel:play()
      level = newLevel
      dropSpeed = dropSpeed - 0.08
    end
  end
end

function UpdatePlay(dt)
  
   if love.keyboard.isDown("down") == false then
    pauseForceDrop = false
  end
-------------------------------------------------------------------------------------------------------------------------------------
  if Bonus.y > hauteur then
    Bonus.blocked = true
  end 
  
  if Bonus.blocked == true then
    timerDrop3 = timerDrop3 - dt
    if timerDrop3 <=0 then
      Bonus.blocked = false
      SpawnBonus()
      timerDrop3 = dropSpeed3
    end
  end
  
  local i
  if Bonus.blocked == false then
    -- Next line for bonus
    timerDrop2 = timerDrop2 - dt
    if timerDrop2 <= 0 then
      Bonus.y = Bonus.y + Grid.cellSize
      timerDrop2 = dropSpeed2
    end
  end
  
-------------------------------------------------------------------------------------------------------------------------------------
  -- Next line
  timerDrop = timerDrop - dt
  if timerDrop <= 0 then
    currentTetros.position.y = currentTetros.position.y + 1
    timerDrop = dropSpeed
  end
  
  if Collide() then
    currentTetros.position.y = currentTetros.position.y - 1
    Transfer()
    SpawnTetros()
  end
  
  -- Test de ligne complète
  local bLineComplete
  local nbLines = 0
  for l=1,Grid.height do
    bLineComplete = true
    for c=1,Grid.width do
      if Grid.cells[l][c] == 0 then
        bLineComplete = false
        break
      end
    end
    if bLineComplete == true then
      RemoveLineGrid(l)
      nbLines = nbLines + 1
    end
  end
  if nbLines > 0 then
    sndLine:play()
  end
  line = line + nbLines
  if nbLines == 1 and Bonus.blocked == true then
    score = score + (100*level)
  elseif nbLines == 2 and Bonus.blocked == true then
    score = score + (300*level)
  elseif nbLines == 3 and Bonus.blocked == true then
    score = score + (400*level)
  elseif nbLines == 4 and Bonus.blocked == true then
    score = score + (800*level)
  elseif nbLines == 1 and Bonus.blocked == false then
    score = score + (400*level)
  elseif nbLines == 2 and Bonus.blocked == false then
    score = score + (800*level)
  elseif nbLines == 3 and Bonus.blocked == false then
    score = score + (1500*level)
  elseif nbLines == 4 and Bonus.blocked == false then
    score = score + (2500*level)
  end
  ManageLevel()
end

function UpdateGameover(dt)
  
end

function love.update(dt)

  if gameState == "menu" then
    UpdateMenu(dt)
  elseif gameState == "play" then
    UpdatePlay(dt)
  elseif gameState == "gameover" then
    UpdateGameover(dt)
  end
  
end

function DrawGrid()
  
  local h = Grid.cellSize
  local w = h
  
  local x,y
  for l=1,Grid.height do
    for c=1,Grid.width do
      x = (c-1)*w
      y = (l-1)*h
      x = x + Grid.offsetX
      local id = Grid.cells[l][c]
      if id == 0 then
        love.graphics.setColor(1,1,1,0.20)
      else
        local color = Tetros[id].color
        love.graphics.setColor(color[1], color[2], color[3], 1)
      end
      love.graphics.rectangle("fill", x, y, w-1, h-1)
    end
  end
  
end

function DrawShape(pShape, pColor, pColumn, pLine)
  love.graphics.setColor(pColor[1],pColor[2],pColor[3],1)
  
  for l=1,#pShape do
    for c=1,#pShape[l] do
      local x = (c-1) * Grid.cellSize
      local y = (l-1) * Grid.cellSize
      -- Ajouter la position de la pièce
      x = x + (pColumn-1) * Grid.cellSize
      y = y + (pLine-1) * Grid.cellSize
      -- Ajoute la position de la grille
      x = x + Grid.offsetX
      -- Affichage de la cellule
      if pShape[l][c] == 1 then
        love.graphics.rectangle("fill", x, y, Grid.cellSize-1, Grid.cellSize-1)
      end
    end
  end
end

function DrawMenu()
 
  local color
  local idcolor = 1
  local sMessage = "GAMECODEUR TETRIS"
  local w = fontMenu:getWidth(sMessage)
  local h = fontMenu:getHeight(sMessage)
  local x = (largeur - w) / 2
  local y = 0
  
  for c=1,sMessage:len() do
    Color = Tetros[idcolor].color
    love.graphics.setColor(Color[1], Color[2], Color[3])
    local char = string.sub(sMessage, c, c)
    y = math.sin((x+menuSin)/50)*30
    love.graphics.print(char, x, y + (hauteur - h) / 4)
    x = x + fontMenu:getWidth(char)
    idcolor = idcolor + 1
    if idcolor > #Tetros then
      idcolor = 1
    end
  end
 
 local sMessageEnter = "PRESS ENTER TO PLAY"
   love.graphics.setColor(1,1,1,1)
  love.graphics.print(sMessageEnter, (largeur - w) / 2, (hauteur - h) / 2)
 
end

function DrawPlay()
  
  local Shape = Tetros[currentTetros.shapeid].shape[currentTetros.rotation]
  
  DrawShape(Shape, Tetros[currentTetros.shapeid].color, currentTetros.position.x, currentTetros.position.y)

------------------------------------------------------------------------------------------------------------------------------------
  love.graphics.setColor(1,1,1,1)
--  if Bonus.blocked == false then
--    Bonus.img = love.graphics.circle("fill", Bonus.x, Bonus.y, Bonus.rayon)
--  end

  love.graphics.draw(Bonus.img, Bonus.x, Bonus.y)

 ------------------------------------------------------------------------------------------------------------------------------------
  love.graphics.setColor(0,0,1,1)
  love.graphics.print("Bonus in", 10, hauteur - 60)
  love.graphics.print(tostring(math.floor(timerDrop3).." secondes"), 10, hauteur - 30)
 
  love.graphics.setColor(1,1,1,1)
  local y = 100
  local h = fontScore:getHeight("X")
  love.graphics.print("SCORE", 50, y)
  y = y + h
  love.graphics.print(tostring(score), 50, y)
  y = y + h
  y = y + h
  love.graphics.print("LEVEL", 50, y)
  y = y + h
  love.graphics.print(tostring(level), 50, y)
  y = y + h
  y = y + h
  love.graphics.print("LINE", 50, y)
  y = y + h
  love.graphics.print(tostring(line), 50, y)
  y = y + h
  y = y + h
  
end

function DrawGameover()
  love.graphics.setColor(1,1,1,1)
  local sMessage = "GAME OVER :("
  local w = fontMenu:getWidth(sMessage)
  local h = fontMenu:getHeight(sMessage)
  love.graphics.print(sMessage, (largeur - w) / 2, (hauteur - h) / 2)
  
  local sMessageEnter = "PRESS ENTER TO REMOVE"
  local w2 = fontMenu:getWidth(sMessageEnter)
  local h2 = fontMenu:getHeight(sMessageEnter)
  love.graphics.print(sMessageEnter, (largeur - w) / 4 - 50, (hauteur - h) / 2 + 100)
end

function love.draw()
  
  DrawGrid()
  
  if gameState == "menu" then
    DrawMenu()
  elseif gameState == "play" then
    DrawPlay()
  elseif gameState == "gameover" then
    DrawGameover()
  end

end

function InputMenu(key)
  
  if key == "return" then
    StartGame()
  end
  
end

function InputPlay(key)
  
  if key == "t" then
    currentTetros.shapeid = currentTetros.shapeid + 1
    currentTetros.rotation = 1
    if currentTetros.shapeid > #Tetros then
      currentTetros.shapeid = 1
    end
  end
  
  -- Sauvegarde l'état courant
  local oldX = currentTetros.position.x
  local oldY = currentTetros.position.y
  local oldRotation = currentTetros.rotation
  
  if key == "up" then
    currentTetros.rotation = currentTetros.rotation + 1
    if currentTetros.rotation > #Tetros[currentTetros.shapeid].shape then
      currentTetros.rotation = 1
    end
  end
  
  if key == "right" then
    currentTetros.position.x = currentTetros.position.x + 1
  end
  
  if key == "left" then
    currentTetros.position.x = currentTetros.position.x - 1
  end
  
  -- Test collision
  if Collide() then
    currentTetros.position.x = oldX
    currentTetros.position.y = oldY
    currentTetros.rotation = oldRotation
  end
  
  if pauseForceDrop == false then 
    if key == "down" then
      currentTetros.position.y = currentTetros.position.y + 1
      timerDrop = dropSpeed
    end
    
    if Collide() then
      currentTetros.position.y = oldY
      Transfer()
      SpawnTetros()
    end
  end
  
end

function InputGameover(key)
  
  if key == "return" then
    StartMenu()
    InitGrid()
  end
  
end

function love.keypressed(key)
  
  if gameState == "menu" then
    InputMenu(key)
  elseif gameState == "play" then
    InputPlay(key)
  elseif gameState == "gameover" then
    InputGameover(key)
  end
  
  if key == "a" then
    print(Bonus.blocked)
  end
  
end
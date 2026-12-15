local strips = require("src.strips")
local P,Cabinet,Guides,g
local Reels = {}
Reels.__index = Reels

local normal = {xs={203,320,437},width=112}
local quad = {xs={188,276,364,452},width=82}
local top,center,height = 97,164,134
local motionShader,stock

function Reels.layout(core)
    return (core=='quad' or core=='orbit') and quad or normal
end

local function symbol(sprite,x,y,scale,shadow)
    P.blit(sprite,x+1,y+shadow,scale,0,'763129',0.23)
    P.blit(sprite,x,y,scale)
end

local function style(pitch,scale,shadow)
    return {columns={},pitch=pitch,scale=scale,shadow=shadow}
end

-- Cache only the latest artwork for each column and layout. A strip edit
-- invalidates just that column, even when the reel controller is replaced.
local function artwork(bank,i,reel,sprites,w)
    local cached=bank.columns[i]
    if cached and cached.key==reel.key and cached.sprites==sprites then return cached end
    local strip,pitch=reel.strip,bank.pitch
    -- Repeat two tiles past each seam for the glass window and blur samples.
    local h=(#strip+4)*pitch
    local image=P.canvas(w,h,function()
        g.setScissor()
        P.rect('fff2cf',0,0,w,h)
        for j=-1,#strip+2 do
            local y=(#strip+2.5-j)*pitch
            P.rect('d8b681',6,y-pitch/2,w-12,1,0.54)
            P.rect('ffffff',6,y-pitch/2+1,w-12,1,0.75)
            local id=strip[(j-1)%#strip+1]
            symbol(sprites[id],w/2,y,bank.scale,bank.shadow)
        end
    end)
    -- Each column now has its own texture height and texture coordinates.
    cached={key=reel.key,sprites=sprites,image=image,crop=g.newQuad(0,0,w,height,w,h)}
    bank.columns[i]=cached
    return cached
end

function Reels.build()
    P,Cabinet,g=require('src.pixel'),require('src.cabinet'),love.graphics
    Guides=require('src.reel_guides')
    motionShader=g.newShader('assets/shaders/motion.glsl')
    stock={
        standard=style(88,2,3),
        quad=style(88,1.5,3),
        grid=style(44,1,1)
    }
    stock.orbit,stock.cross,stock.cascade=stock.quad,stock.grid,stock.grid
    -- Gentle glass shading leaves the top and bottom scoring rows legible.
    stock.grid.shading=P.canvas(normal.width,height,function()
        for j=0,13 do
            local alpha=0.25*(1-j/14)^2
            P.rect('713f39',0,j,112,1,alpha)
            P.rect('392137',0,height-1-j,112,1,alpha)
        end
        P.rect('713f39',0,0,3,height,0.12)
        P.rect('ffffff',4,5,2,height-10,0.35)
        P.rect('43213a',109,0,3,height,0.17)
    end)
end

-- Equal symbols can have different neighbours. A supplied physical stop
-- is authoritative; the classic machine still sends just the symbol.
local function stopFor(strip,id,stop)
    if stop then
        assert(strip[stop]==id,'Reel stop does not match its symbol')
        return stop
    end
    for j,v in ipairs(strip) do if v==id then return j end end
    error('Symbol missing from reel')
end

function Reels.new(symbols,core,customStrips,stops)
    local self=setmetatable({list={},elapsed=0,core=core or 'standard'},Reels)
    for i,v in ipairs(symbols) do
        local strip=customStrips and customStrips[i] or strips[i]
        self.list[i]={strip=strip,key=table.concat(strip,','),
            pos=stopFor(strip,v,stops and stops[i]),stopped=true,blur=0}
    end
    return self
end

function Reels:start(target,locked,stops)
    self.elapsed,self.nextClick,self.duration=0,0.12,0
    self.spinning=true
    local moving=0
    for i,r in ipairs(self.list) do
        r.start,r.blur=r.pos,0
        r.locked=locked and locked[i] or false
        r.stopped=r.locked
        if r.locked then
            r.distance,r.duration=0,0
        else
            moving=moving+1
            local length=#r.strip
            r.target=stopFor(r.strip,target[i],stops and stops[i])
            local delta=(r.target-r.pos)%length
            r.distance=delta+length*(moving+1)
            r.duration=0.67+0.30*moving
            self.duration=r.duration
        end
    end
end

-- Cubic acceleration, steady travel and a damped detent at each stop.
local function motion(t)
    if t<0.12 then return t*t/(2*0.12*0.78) end
    if t<0.68 then return (t-0.06)/0.78 end
    if t<1 then return 1-(1-t)^2/(2*0.32*0.78) end
    return 1
end

function Reels:update(dt,audio)
    self.elapsed=self.elapsed+dt
    if not self.spinning then return true end
    if self.elapsed>self.nextClick and self.elapsed<self.duration-0.08 then
        audio:play('tick')
        self.nextClick=self.elapsed+0.075
    end
    for i,r in ipairs(self.list) do
        if not r.locked then
            local u=self.elapsed-r.duration
            if u<0 then
                local time=self.elapsed/r.duration
                r.pos=r.start+motion(time)*r.distance
                local speed=math.min(1,time/0.12,(1-time)/0.32)*r.distance/(0.78*r.duration)
                r.blur=math.min(11,speed*0.49)
            else
                r.blur=0
                if not r.stopped then
                    audio:play('stop',i)
                    r.stopped=true
                end
                r.pos=r.start+r.distance+math.sin(u*34)*math.exp(-17*u)*0.19
            end
        end
    end
    if self.duration==0 or self.elapsed>self.duration+0.16 then
        for _,r in ipairs(self.list) do
            if not r.locked then r.pos=r.target end
        end
        self.spinning=false
        -- Only time after the final detent belongs to the first ball.
        return true,self.duration==0 and dt or self.elapsed-(self.duration+0.16)
    end
    return false
end

-- Cover the three-column dividers baked into the cabinet, then draw the
-- narrow brass ribs of the four-column mechanism in the new gaps.
local function quadBezel()
    P.rect('0d1624',147,top,346,height)
    for x=229,405,88 do
        P.rect('47313d',x,top,6,height)
        P.rect('a97646',x+1,98,4,132)
        P.rect('eeb857',x+1,106,2,108)
        P.rect('fff0ad',x+1,143,1,38)
    end
end

local function drawStrip(bank,art,r,left,width,viewY,viewH)
    local image=art.image
    local length=#r.strip
    local phase=(r.pos-0.5)%length+0.5
    local y=math.floor((length+2.5-phase)*bank.pitch-viewH/2+0.5)
    art.crop:setViewport(0,y,width,viewH)
    local blur=r.blur*bank.pitch/88
    if blur>=1 then
        g.setShader(motionShader)
        motionShader:send('travel',blur/(image:getHeight()*5))
    end
    P.color('ffffff')
    g.draw(image,art.crop,left,viewY)
    if blur>=1 then g.setShader() end
end

-- The pin cabinet uses its own paper dimensions but shares the actual
-- stops, edited strips, motion shader and texture cache with the big drums.
function Reels:drawPinDrum(i,sprites,bank,x,y,w,h)
    local reel=self.list[i]
    local art=artwork(bank,i,reel,sprites,w)
    drawStrip(bank,art,reel,x,w,y,h)
end

local function highlight(sprite,bank,x,y,width,t,hittime)
    local h=bank.pitch
    local left,upper=x-width/2,y-h/2
    local grid=h==44
    local c=math.sin(t*9)>0 and 'ffac19' or 'ffca23'
    local lift=math.sin(hittime*15)*math.exp(-hittime*4)*(grid and 1 or 6)
    local scale=bank.scale
    if not grid then scale=scale*(1+0.06*math.exp(-hittime*1.5)) end
    P.rect('ffed95',left,upper,width,h)
    symbol(sprite,x,y-lift,scale,bank.shadow)
    local offset=grid and 26 or width/2-18
    local radius=grid and 2 or 4
    local dy=grid and 10 or 21
    P.spark('ffffff',x-offset,y-dy,radius+math.floor(radius*0.5*math.sin(t*5)))
    P.spark('ffffff',x+offset,y+dy,radius+math.floor(radius*0.5*math.cos(t*5)))
    P.rect(c,left,upper,width,2)
    P.rect(c,left,upper+h-2,width,2)
    P.rect(c,left,upper,2,h)
    P.rect(c,left+width-2,upper,2,h)
end

function Reels:draw(sprites,matched,t,hittime,result)
    local layout=Reels.layout(self.core)
    local bank=stock[self.core] or stock.standard
    local grid=bank==stock.grid
    local width=layout.width
    if layout==quad then quadBezel() end
    for i,r in ipairs(self.list) do
        local x=layout.xs[i]
        local left=x-width/2
        local art=artwork(bank,i,r,sprites,width)
        g.setScissor(left,top,width,height)
        drawStrip(bank,art,r,left,width,top,height)
        if not grid then
            P.rect('aa7356',left,top,width,23,0.22)
            P.rect('aa7356',left,208,width,23,0.22)
        end
        if matched and not self.spinning then
            local strip=r.strip
            local current=math.floor(r.pos+0.5)
            for row=1,grid and 3 or 1 do
                local mask=matched
                if grid then mask=matched[row] end
                if mask and mask[i] then
                    local delta=grid and 2-row or 0
                    local id=strip[(current+delta-1)%#strip+1]
                    highlight(sprites[id],bank,x,center-delta*bank.pitch,width,t,hittime or 0)
                end
            end
        end
        g.setBlendMode('alpha','premultiplied')
        P.blit(grid and stock.grid.shading or Cabinet.shading,x,center,width/112,0,nil,1,1)
        g.setBlendMode('alpha')
        g.setScissor()
    end
    Guides.draw(self.core,layout.xs[1],center,layout.xs[2]-layout.xs[1],
        bank.pitch,false,t,not self.spinning and result)
end

return Reels

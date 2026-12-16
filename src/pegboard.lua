-- Board coordinates are local pixels. Balls ignore one another, so the same
-- launch always follows the same path regardless of frame rate or batch size.
local Board = {width=300}
Board.__index = Board

local STEP, GRAVITY, BALL = 1/240, 845, 5
local SLOT = Board.width/5
local floor, sqrt, abs = math.floor, math.sqrt, math.abs

-- Rows are symmetric about the centreline. Adjacent pegs leave more than one
-- ball diameter of clearance even next to the three larger bumpers.
local fullRows = {
    'o*ooooo*o',
    'ooo*oo*ooo',
    'oBo*o*oBo',
    'oo*oooo*oo',
    '*oooBooo*',
    'ooo*oo*ooo',
    'oo*ooo*oo',
    'o*oo**oo*o',
}
-- The title cabinet fits a shorter set of rows. Both fields use the same
-- rail, contact geometry, divider caps and fixed-step integrator.
function Board.layout(rows,top,dividerY,height)
    local pegs,nearby = {},{}
    for y=0,height do nearby[y]={} end
    for j,row in ipairs(rows) do
        for i=1,#row do
            local ch=row:sub(i,i)
            local peg={
                x=150+30*(i-(#row+1)/2), y=top+(j-1)*22,
                r=ch=='B' and 9 or ch=='*' and 4 or 3,
                kind=ch=='B' and 'bumper' or ch=='*' and 'lit' or 'peg'
            }
            local index=#pegs+1
            pegs[index]=peg
            local reach=math.max(peg.r,4)+BALL -- silver pins can turn into gold pins
            for y=peg.y-reach,peg.y+reach do
                local bucket=nearby[y]
                bucket[#bucket+1]=index
            end
        end
    end
    return {pegs=pegs,nearby=nearby,height=height,dividerY=dividerY}
end

local standard=Board.layout(fullRows,30,206,228)
Board.pegs,Board.height,Board.dividerY=standard.pegs,standard.height,standard.dividerY

-- Park-Miller stream per ball. No dependency on the game's shared RNG.
local function random(ball)
    ball.seed=(ball.seed*48271)%2147483647
    return ball.seed/2147483647
end

-- Give every device its own reproducible stream. A lucky roll never
-- advances a ball's bounce seed or changes the next device's odds.
function Board:roll(device,n)
    local state=self.streams[device]
    if not state then
        state=self.seed
        for i=1,#device do
            state=(state*48271+device:byte(i))%2147483647
        end
        if state==0 then state=1 end
    end
    state=state*48271%2147483647
    self.streams[device]=state
    return 1+floor(state*n/2147483647)
end

function Board:material(i)
    if self.gilded[i] or self.fireflies and self.fireflies[i] then return 'lit' end
    return self.layout.pegs[i].kind
end

-- One clock drives both the carriage and every individual ball release.
-- Start at the centre moving right, then reverse at either end of the rail.
function Board.track(seconds)
    local t=(seconds+1)%4
    if t<2 then return 25+t*125,1 end
    return 275-(t-2)*125,-1
end

function Board.new(balls,startTime,seed,rules,gilded,layout)
    local interval=math.max(24,31-math.max(0,#balls-8))
    local sim=setmetatable({
        layout=layout or standard, active={}, queue=balls, startTime=startTime, rules=rules or {}, gilded=gilded or {},
        seed=seed, streams={}, interval=interval, releases=#balls, nextId=1, tick=0, accumulator=0,
    },Board)
    if sim.rules.compassrose then sim.wind=sim:roll('compassrose',2)==1 and -1 or 1 end
    if sim.rules.firefly then
        -- A temporary overlay must never write to the island's gilded map.
        local silver={}
        for i,p in ipairs(sim.layout.pegs) do
            if p.kind=='peg' and not sim.gilded[i] then silver[#silver+1]=i end
        end
        sim.fireflies={}
        for _=1,math.min(8,#silver) do
            local i=table.remove(silver,sim:roll('firefly',#silver))
            sim.fireflies[i]=true
        end
    end
    return sim
end

local function newBall(self,id)
    local data=self.queue[id]
    local elastic=data.symbol==2 or data.alias==2
    local ball={
        id=id, data=data, r=BALL, y=BALL+1, age=0,
        seed=(self.seed+id*104729)%2147483646+1, lastHit={},
        bounce=elastic and 0.61 or 0.44,
    }
    random(ball)
    self.active[#self.active+1]=ball
    return ball
end

local function spawn(self,emit)
    local id=self.nextId
    local ball=newBall(self,id)
    ball.x=Board.track(self.startTime+self.tick*STEP)
    ball.vx=(random(ball)-0.5)*36
    ball.vy=10+random(ball)*12
    self.nextId=id+1
    emit('spawn',ball,id)
end

-- Children get ids after every scheduled release, but start at the impact
-- point immediately. They never advance the rail or delay an existing shot.
function Board:fork(parent,index)
    local data,id=parent.data,#self.queue+1
    self.queue[id]={line=data.line,symbol=data.symbol,charge=math.ceil(data.charge/2),
        child=true,parent=parent.id,alias=data.alias,col=data.col,row=data.row}
    local child=newBall(self,id)
    local peg=self.layout.pegs[index]
    child.x,child.y=parent.x,parent.y
    child.lastHit[index]=0
    -- Reflect on the other tangent, away from the same pin. The child
    -- uses its own stream so the parent's next random bounce is unchanged.
    local dx,dy=child.x-peg.x,child.y-peg.y
    local length=sqrt(dx*dx+dy*dy)
    local nx,ny=0,-1
    if length>0 then nx,ny=dx/length,dy/length end
    local tangent=(parent.vx*ny-parent.vy*nx>0 and -1 or 1)*(80+random(child)*20)
    child.vx,child.vy=nx*90+ny*tangent,ny*90-nx*tangent
    return child
end

-- Project the ball out of a circle, reflect only the incoming normal
-- component, and retain most of the tangential velocity.
local function collide(ball,x,y,r,bumper)
    local dx,dy=ball.x-x,ball.y-y
    local rr=ball.r+r
    local ds=dx*dx+dy*dy
    if ds>=rr*rr then return end
    local length=sqrt(ds)
    local nx,ny=0,-1
    if length>0 then nx,ny=dx/length,dy/length end
    ball.x,ball.y=x+nx*rr,y+ny*rr
    local vn=ball.vx*nx+ball.vy*ny
    if vn>=0 then return end
    local speed=-vn*ball.bounce
    if bumper then speed=math.min(175,speed+60) end
    -- Elasticity tapers off late in unusually long runs.
    if ball.age>400 then speed=speed*math.max(0.15,1-(ball.age-400)/280) end
    ball.vx=(ball.vx-vn*nx)*0.97+speed*nx
    ball.vy=(ball.vy-vn*ny)*0.97+speed*ny
    -- A tiny lateral kick prevents balancing on a perfectly centred peg.
    if ny < -0.96 and abs(ball.vx)<10 then
        ball.vx=(dx<0 and -1 or 1)*(24+random(ball)*6)
    end
    return -vn
end

-- A return is still the same ball. Its accumulated score, symbol and
-- single-use effects survive, but a new flight has fresh contact timers.
local function returnBall(ball,x,dir)
    ball.fromY=ball.y
    ball.x,ball.y=x,BALL+1
    ball.vx,ball.vy=dir*36,15
    ball.age,ball.lastHit=0,{}
end

function Board.slotAt(x)
    return math.min(5,math.max(1,floor(x/SLOT)+1))
end

local function advance(self,ball,emit)
    ball.age=ball.age+1
    local rules,field=self.rules,self.layout
    if self.wind and ball.y<106 and ball.age<400 then
        ball.vx=ball.vx+self.wind*170*STEP
    end
    if rules.balloon and not ball.checkedLift and ball.y>=106 then
        ball.checkedLift=true
        if self:roll('balloon',2)==1 then
            ball.vy=-310
            emit('balloon',ball,ball.id)
        end
    end
    if (rules.tide or rules.paddle) and ball.y>=106 and ball.y<200 then
        local pull=math.max(-320,math.min(320,(150-ball.x)*5))
        -- The two opposing currents cancel exactly, even across returns.
        if rules.paddle then pull=rules.tide and 0 or -pull end
        ball.vx=ball.vx+pull*STEP
        if not ball.swept and pull~=0 then
            ball.swept=true
            emit(rules.paddle and 'paddle' or 'tide',ball,ball.id)
        end
    end
    ball.vy=ball.vy+GRAVITY*STEP
    ball.x=ball.x+ball.vx*STEP
    ball.y=ball.y+ball.vy*STEP

    if ball.x<BALL or ball.x>Board.width-BALL then
        local left=ball.x<BALL
        if rules.portal and not ball.warped and ball.y<field.dividerY-BALL then
            ball.warped=true
            returnBall(ball,left and 270 or 30,left and -1 or 1)
            emit('portal',ball,left and 1 or 5)
            return
        end
        ball.x=left and BALL or Board.width-BALL
        ball.vx=abs(ball.vx)*(left and 0.72 or -0.72)
    end
    if ball.y<BALL then ball.y,ball.vy=BALL,abs(ball.vy)*0.5 end

    local candidates=field.nearby[floor(ball.y)]
    if candidates then
        for _,i in ipairs(candidates) do
            local peg=field.pegs[i]
            local material=self:material(i)
            local radius=material=='lit' and 4 or peg.r
            local speed=collide(ball,peg.x,peg.y,radius,peg.kind=='bumper')
            if speed and speed>8 and ball.age-(ball.lastHit[i] or -100)>24 then
                ball.lastHit[i]=ball.age
                emit('hit',ball,i)
                if rules.glider and material=='peg' and not ball.glided then
                    ball.glided=true
                    ball.vx=self:roll('glider',2)==1 and -185 or 185
                    ball.vy=math.min(-80,ball.vy)
                    emit('glider',ball,i)
                end
                if rules.spring and peg.kind=='bumper' and not ball.sprung then
                    ball.sprung=true
                    ball.vy=-math.max(295,abs(ball.vy))
                    local dir=ball.x<peg.x and -1 or 1
                    ball.vx=dir*math.max(55,abs(ball.vx))
                    emit('spring',ball,i)
                end
            end
        end
    end

    -- Round the caps of the dividers. Below each cap the same contact
    -- becomes a vertical wall, so a ball cannot pass through to another bin.
    if ball.y>=field.dividerY-BALL-1 then
        local rail=floor(ball.x/SLOT+0.5)
        if rail>=1 and rail<=4 then
            collide(ball,rail*SLOT,math.max(ball.y,field.dividerY),1,false)
        end
    end
    if ball.y>=field.height then
        ball.y=field.height
        local slot=Board.slotAt(ball.x)
        if rules.pump and not ball.pumped and (slot==2 or slot==4) then
            ball.pumped=true
            returnBall(ball,(slot-0.5)*SLOT,slot==2 and 1 or -1)
            emit('pump',ball,slot)
            return
        end
        -- The pump fires first. If this same ball enters another low
        -- pocket afterwards, the raft has one independent rescue left.
        if rules.lifering and not ball.rescued and (slot==2 or slot==4) then
            ball.rescued=true
            returnBall(ball,150,slot==2 and 1 or -1)
            emit('lifering',ball,slot)
            return
        end
        emit('land',ball,slot)
        return true
    end
    return false
end

local function noop() end
function Board:update(dt,onEvent)
    if self.nextId>self.releases and #self.active==0 then return true end
    local emit=onEvent or noop
    -- Release immediately, even when less than one physics step remains
    -- in the frame in which the last reel stops.
    if self.nextId==1 and dt>0 then spawn(self,emit) end
    self.accumulator=self.accumulator+dt
    while self.accumulator+1e-10>=STEP do
        self.accumulator=self.accumulator-STEP
        self.tick=self.tick+1
        for i=#self.active,1,-1 do
            if advance(self,self.active[i],emit) then table.remove(self.active,i) end
        end
        if self.nextId<=self.releases and self.tick==(self.nextId-1)*self.interval then
            spawn(self,emit)
        end
        if self.nextId>self.releases and #self.active==0 then return true end
    end
    return false
end

return Board

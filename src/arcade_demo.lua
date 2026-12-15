-- A silent attract loop. It owns its reels, fixed-step clock and launch
-- seeds, so leaving a run on the title screen cannot advance the run.
local Reels=require('src.reels')
local Relics=require('src.relics')
local Cores=require('src.cores')
local Marbles=require('src.marbles')
local Board=require('src.pegboard')
local Demo={
    field=Board.layout({'o*ooooo*o','ooBo**oBoo','oo*ooo*oo','o*oo**oo*o','o*ooBoo*o'},20,124,146)
}
Demo.__index=Demo

-- These seeds spread the opening shots across the small display. All
-- trajectories are still simulated, including rebounds and rail reversals.
local examples={
    {row={6,6,6,6},seed=721241}, {row={1,1,4,4},seed=664113},
    {row={5,5,5,5},seed=3049207}, {row={2,3,2,3},seed=5516},
    {row={4,4,4,4},seed=6895}, {row={3,1,5,2},seed=8274}
}
local silent={play=function() end}
local step=1/240

local function settle(self)
    local example=examples[self.turn]
    local row=example.row
    self.result=Cores.evaluate('quad',row,self.plan,self.turn,0,0)
    self.batch=Marbles.make(self.result,row)
    self.sim=Board.new(self.batch,self.time,example.seed,nil,nil,self.field)
    self.released,self.landed,self.lastStop=0,0,self.time
    self.hits,self.pockets,self.link={},{},nil
    self.only=self.batch[1].symbol
    for _,data in ipairs(self.batch) do
        if data.symbol~=self.only then self.only=nil break end
    end
end

local function tick(self)
    if self.reels.spinning then
        if self.reels:update(step,silent) then settle(self) end
    elseif self.landed<#self.batch then
        self.sim:update(step,self.onEvent)
        if self.sim.tick%6==0 then
            for _,ball in ipairs(self.sim.active) do
                table.insert(ball.trail,1,{ball.x,ball.y})
                ball.trail[6]=nil
            end
        end
    elseif self.time-self.lastStop>2.35 and self.time-self.finished>.28 then
        self.turn=self.turn%#examples+1
        self.pullAt=self.time
        self.reels:start(examples[self.turn].row)
    end
    self.time=self.time+step
end

function Demo:update(dt)
    self.accumulator=self.accumulator+dt
    while self.accumulator+1e-10>=step do
        self.accumulator=self.accumulator-step
        tick(self)
    end
    self.x,self.dir=Board.track(self.time)
    local p=(self.time-self.pullAt)/.55
    self.pull=p<1 and math.sin(math.pi*p)^2 or 0
end

function Demo.new()
    local self=setmetatable({
        turn=1,time=-.35,accumulator=0,pullAt=-5,
        plan=Relics.build(),
        reels=Reels.new(examples[1].row,'quad')
    },Demo)
    self.onEvent=function(kind,ball,i)
        if kind=='spawn' then
            ball.trail={}
            self.released=self.released+1
            self.link={x=ball.x,id=ball.data.symbol,line=ball.data.line,time=self.time}
        elseif kind=='hit' then
            self.hits[i]=self.time
        elseif kind=='land' then
            self.pockets[i]=self.time
            self.landed=self.landed+1
            self.finished=self.time
        end
    end
    settle(self)
    self:update(.35)
    return self
end

return Demo

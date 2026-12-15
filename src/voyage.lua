-- One six-island run. Display, sounds and input never decide the score.
local Relics = require('src.relics')
local Strips = require('src.strips')
local Cores = require('src.cores')
local Marbles = require('src.marbles')
local Fusion = require('src.fusion')
local Chance = require('src.chance')
local Run = {}
Run.__index=Run
Run.islands={'晴湾港','珊瑚礁','白帆岛','落日湾','星灯港','月潮岛'}
Run.targets=Cores.layouts.standard.targets
Run.maxSpins=6
Run.docks={[2]=1,[4]=2}
Run.voyage=true

function Run.new(rng,lootRng,marble,unlocked)
    local self=setmetatable({marble=marble==true,rng=rng or love.math.random,lootRng=lootRng or love.math.random},Run)
    self.unlocked=unlocked or Cores.initial
    self:reset()
    return self
end

function Run:has(id)
    if self.gear==id or (self.trial and self.trial==id) then return true end
    for _,owned in ipairs(self.items) do if owned==id then return true end end
    for _,owned in ipairs(self.modules) do if owned==id then return true end end
    return false
end

local function refreshPlan(u)
    u.plan=Relics.build(u.gear,u.items,u.modules,{unpack(u.fusion)})
    -- A loan only activates board hooks. It never adds to permanent
    -- item counts, category bonuses, or the eight inventory slots.
    if u.trial then u.plan.board[u.trial]=true end
    u.plan.seed,u.plan.stage=u.seed,u.stage
end

function Run:enter(stage)
    self.batch,self.drop=nil,nil
    self.modNotes,self.autoNote,self.changes=nil,nil,nil
    self.locked,self.gilded={},{}
    self.stage,self.target=stage,self.targets[stage]
    self.spins,self.score,self.banked=0,0,0
    self.mid,self.trial=false,nil
    self.supply=nil
    if self.marble then
        self.supply=stage%2==1 and 'reward' or (Fusion.full(self.fusion) and 'trial' or 'fusion')
    end
    refreshPlan(self)
    self.maxEdits,self.maxSpins=self.plan.edits,self.plan.spins
    self.used,self.edits,self.changed=0,self.maxEdits,{}
    self.phase,self.spinning='ready',false
    self.offers,self.result,self.move=nil,nil,nil
    self.lastWin=0
end

local function configure(self,core)
    self.core,self.layout=core,Cores.layouts[core]
    self.slots=self.marble and 8 or 5
    self.targets=self.marble and Marbles.targets(core) or self.layout.targets
    self.symbols[4]=self.layout.cols==4 and (self.symbols[4] or 3) or nil
    for i,id in ipairs(self.symbols) do
        if not self.strips[i] then
            self.strips[i]={unpack(Strips[i])}
            self.stops[i]=Strips.index(i,id)
        end
    end
    if self.layout.cols==3 then self.strips[4],self.stops[4]=nil,nil end
end

function Run:reset()
    self.winRecorded,self.award=false,nil
    self.items,self.modules,self.history={},{},{}
    self.seen,self.dealt,self.seed={},false,1
    self.starters={unpack(Relics.gear,1,3)}
    self.fusion=Fusion.new()
    self.strips,self.stops,self.modified={},{},{}
    self.favorite=nil
    self.symbols={1,6,4}
    configure(self,'standard')
    self.gear,self.selected=nil,false
    self:enter(1)
    self.phase='outfit'
end

-- Deal once per new voyage, independently of menu visits and card previews.
-- Simulations can keep the reference starter trio or inject their own deck.
function Run:dealStarters(rng)
    if self.phase~='outfit' or self.dealt then return false end
    rng=rng or self.lootRng
    local bag={unpack(Relics.gear)}
    for i=1,3 do self.starters[i]=table.remove(bag,rng(#bag)) end
    self.seed=rng(2147483646)
    self.dealt=true
    return true
end

function Run:setMarble(value)
    if self.phase~='outfit' then return false end
    self.marble=value
    self.supply=value and 'reward' or nil
    configure(self,self.core)
    self.target=self.targets[1]
    return true
end

function Run:setCore(core)
    if self.phase~='outfit' or not Cores.info[core] then return false end
    if core~='standard' then
        local available=false
        for i=1,self.unlocked do
            if Cores.order[i]==core then available=true break end
        end
        if not available then return false end
    end
    configure(self,core)
    self.target,self.selected=self.targets[1],true
    return true
end

function Run:canLock(i)
    if not self.layout.lock or self.spins==0 or self.spins>=self.maxSpins
        or (self.phase~='drop' and self.phase~='ready')
        or self.changed[i] or not self.symbols[i] then return false end
    local count=0
    for _ in pairs(self.locked) do count=count+1 end
    return self.locked[i] or count<2
end

function Run:toggleLock(i)
    if not self:canLock(i) then return false end
    self.locked[i]=not self.locked[i] or nil
    return true
end

function Run:choose(index)
    if self.phase~='outfit' or not self.starters[index] then return false end
    self.gear=self.starters[index]
    self:enter(1)
    return true
end

function Run:previewEdit(column,slot,op,symbol)
    if self.phase~='ready' then return nil,'请在旋转前改造' end
    if self.locked[column] then return nil,'请先解锁这列转轮' end
    if self.edits<1 then return nil,'本关次数已用完' end
    return Strips.preview(self.strips[column],self.stops[column],slot,op,symbol)
end

function Run:edit(column,slot,op,symbol)
    local edit,reason=self:previewEdit(column,slot,op,symbol)
    if not edit then return false,reason end
    self.strips[column],self.stops[column]=edit.strip,edit.stop
    self.symbols[column]=edit.strip[edit.stop]
    -- A new strip becomes eligible for a hold after its first spin.
    self.modified[column],self.changed[column]=true,true
    self.used,self.edits=self.used+1,self.edits-1
    return true
end

function Run:spin()
    if self.spins>=self.maxSpins or self.phase~='ready' then return end
    self.batch,self.drop=nil,nil
    self.banked=self.score
    self.spins=self.spins+1
    local symbols,stops={},{}
    for i,strip in ipairs(self.strips) do
        if self.locked[i] then
            stops[i]=self.stops[i]
        else
            local draw=self.rng(#strip)
            -- Preserve the original draw order on stock reels. Each
            -- physical stop on a customized reel is equally likely.
            stops[i]=self.modified[i] and draw or Strips.index(i,draw)
        end
        symbols[i]=strip[stops[i]]
    end
    self.changed,self.result,self.lastWin={},nil,0
    self.phase,self.spinning='spin',true
    self.move={symbols=symbols,stops=stops,redirects=Chance.redirect(self,symbols,stops)}
    return symbols
end

function Run:offersForStage(kind)
    -- Normal item drafts pool all board categories in the third slot.
    -- A board trial instead samples three distinct board categories.
    local groups,boardPool={},{}
    local withBoard=self.marble and kind=='item'
    for _,group in ipairs(Relics.groups) do
        if group.kind==kind or (withBoard and group.kind=='board') then
            local pool=withBoard and group.kind=='board' and boardPool or {}
            for _,id in ipairs(group.ids) do
                if not self.seen[id] and not self:has(id) then pool[#pool+1]=id end
            end
            if pool~=boardPool and #pool>0 then groups[#groups+1]=pool end
        end
    end
    local count=withBoard and 2 or 3
    assert(#groups>=count,'Not enough distinct reward categories')
    self.offers={}
    for i=1,count do
        local pool=table.remove(groups,self.lootRng(#groups))
        self.offers[i]=pool[self.lootRng(#pool)]
    end
    if withBoard then
        assert(#boardPool>0,'No board reward available')
        self.offers[3]=boardPool[self.lootRng(#boardPool)]
    end
end

local function dealFusion(u)
    u.phase='fusion'
    u.offers=Fusion.offers(u.fusion,u.lootRng)
end

local function settle(self,points)
    self.lastWin=points
    self.score=self.banked+points
    if self.score>=self.target then
        self.history[self.stage]=self.score
        if self.stage==#self.targets then self.phase='won'
        else
            self.phase='reward'
            self:offersForStage('item')
        end
    elseif self.spins==self.maxSpins then
        self.phase='lost'
    elseif self.supply and (self.spins>=2 or self.score*2>=self.target) then
        -- At most one supply stop between pulls. Never stack two rewards
        -- on a clear or hold a terminal result behind a supply screen.
        self.mid=true
        if self.supply=='fusion' then dealFusion(self)
        elseif self.supply=='trial' then
            self.phase='trial'
            self:offersForStage('board')
        else
            self.phase='reward'
            self:offersForStage('item')
        end
        self.supply=nil
    else
        self.phase='ready'
    end
end

function Run:finish(startTime,seed)
    if not self.spinning then return false end
    local redirects=self.move.redirects
    self.symbols,self.stops,self.spinning,self.move=self.move.symbols,self.move.stops,false,nil
    self.result=Cores.evaluate(self.core,self.symbols,self.plan,self.spins,
        self.used,self.edits,self.strips,self.stops)
    self.result.redirects=redirects
    for _,e in ipairs(redirects) do self.result.active[e.id]=true end
    if self.marble then
        self.batch=Marbles.make(self.result,self.symbols,self.plan.board,self.fusion)
        self.drop=Marbles.new(self.batch,startTime,seed,self.plan.board,self.gilded)
        self.phase='drop'
    else
        settle(self,self.result.score)
    end
    return true
end

function Run:updateDrop(dt,onEvent)
    if self.phase~='drop' then return false end
    local drop=self.drop
    local complete=drop.sim:update(dt,function(kind,ball,index)
        local rec=Marbles.event(drop,kind,ball,index,onEvent)
        if onEvent then onEvent(kind,ball,index,rec) end
    end)
    if not complete then return false end
    assert(drop.landed==#self.batch)
    settle(self,drop.total)
    return true
end

function Run:pick(i)
    if not self.offers then return false end
    local id=self.offers[i]
    if self.phase=='fusion' then
        if not self.marble or Fusion.full(self.fusion)
            or not (self.mid or Fusion.reward(self.stage,self.fusion)) then return false end
        if i~='skip' and not Fusion.install(self.fusion,id) then return false end
    elseif not id or self:has(id) then
        return false
    elseif self.phase=='trial' then
        if not self.mid or not self.marble or Relics.info[id].kind~='board' then return false end
        for _,v in ipairs(self.offers) do self.seen[v]=true end
        self.trial=id
    elseif self.phase=='reward' and #self.items<self.slots then
        local kind=Relics.info[id].kind
        if kind~='item' and not (self.marble and kind=='board') then return false end
        for _,v in ipairs(self.offers) do self.seen[v]=true end
        self.items[#self.items+1]=id
        if not self.mid and self.marble and Fusion.reward(self.stage,self.fusion) then
            dealFusion(self)
            return true
        end
        if not self.mid and self.docks[self.stage] then
            self.phase='dock'
            self:offersForStage('module')
            return true
        end
    elseif self.phase=='dock' and self.docks[self.stage]==#self.modules+1 then
        if Relics.info[id].kind~='module' then return false end
        for _,v in ipairs(self.offers) do self.seen[v]=true end
        self.modules[#self.modules+1]=id
    else
        return false
    end
    if self.mid then
        -- Keep score, spins, physical stops, edits, gilded pins and the
        -- last drop intact. Only future pulls see the changed inventory.
        self.mid,self.offers,self.phase=false,nil,'ready'
        refreshPlan(self)
    else
        self:enter(self.stage+1)
    end
    return true
end

function Run:total()
    local total=self.score
    for i=1,self.stage-1 do total=total+self.history[i] end
    return total
end

return Run

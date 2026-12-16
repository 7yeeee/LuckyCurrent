-- Each visible cell launches one full-energy ball before match bonuses.
-- No part of the slot evaluation is directly credited to the island.
local L=require('src.locale')
local Board=require('src.pegboard')
local M={
    pockets={1.5,1,3,1,1.5},
    pins={peg=1,lit=3,bumper=5},
    types={
        {name='樱桃',color='64efad',rule='前 3 撞各多 10%'},
        {name='柠檬',color='ffe84f',rule='弹性更强'},
        {name='铃铛',color='ffb654',rule='撞鼓多 60%'},
        {name='钻石',color='75ddff',rule='两侧边槽 ×2.5'},
        {name='星星',color='dc9aff',rule='金钉多 40%'},
        {name='红七',color='ff636a',rule='中央槽 ×5'}
    }
}

-- Each layout has its own number of visible cells and eligible bonus lines.
local targets={
    standard={1080,1900,3100,4400,6500,8400},
    quad={1650,3400,6500,11400,20500,34000},
    grid={3200,7000,13100,23500,45000,75000},
    lock={1200,2300,4300,7600,14000,22500},
    cross={2950,6200,11500,20500,39000,66000},
    cascade={2100,4150,7700,13500,26500,43000},
    orbit={2400,5200,9300,16500,31500,53000}
}
function M.targets(core)
    return {unpack(targets[core])}
end

-- The relic catalogue is shared by both voyage rulesets.
function M.description(game,info,i)
    if L.en() then return L.description(game,info,i) end
    local s=info.lines[i]
    if not game.marble then return s end
    -- Keep the inventory category distinct from actual pin-table devices.
    if not s:find('图案道具',1,true) then s=s:gsub('图案','弹珠') end
    return (s:gsub('基础分','基础能量'):gsub('本线得分','本线能量'):gsub('得分','能量'):gsub(' 分',' 能量')
        :gsub('同一行四枚相同，行分翻倍','四同让本行能量翻倍')
        :gsub('上中下三行同时计分','九球全出，三行分别加球')
        :gsub('中行和两条斜线计分','九球全出，中行和斜线加球')
        :gsub('中心格参与全部三线','中心格取三线最高能量')
        :gsub('中行对子加算上行','九球全出，中行对子开上行')
        :gsub('单行三轮，首通前固定','每转发射 3 颗原球')
        :gsub('中排三枚组成一条线','对子加 1 颗，三同加 2 颗'))
end

local bonusCount={miss=0,pair=1,triple=2}
local unlitCharge=require('src.relics').miss

function M.lineCharge(result,line)
    return result.doubled and result.doubled[line.row] and line.score*2 or line.score
end

-- The physical window, not the list of paylines, owns the originals.
-- Release in reading order. Shared cells keep the best charge (first line
-- wins ties), and even cells outside the active paths get a normal shot.
function M.make(result,symbols,rules,fusion)
    local lines=result.lines or {result}
    local rows=result.window or {result.symbols or symbols}
    local aliases=lines[1].fusion or fusion
    local batch,originals={},{}
    local function add(id,col,row,charge,line,bonus)
        local ball={symbol=id,alias=aliases and aliases[id] or 0,col=col,row=row,
            charge=charge,line=line,bonus=bonus}
        batch[#batch+1]=ball
        return ball
    end
    for y,row in ipairs(rows) do
        originals[y]={}
        for x,id in ipairs(row) do
            originals[y][x]=add(id,x,y,unlitCharge,0)
        end
    end

    -- Each active line adds its own rewards, even at a crossing. Copy the
    -- first matching contributors, keeping both colours of a fused marble.
    -- A pure wildcard substitution only changes the bonus, never the stop.
    for i,line in ipairs(lines) do
        local charge=M.lineCharge(result,line)
        local remaining=bonusCount[line.kind]
        for k=1,3 do
            local cell=line.cells and line.cells[k]
            local ball=originals[cell and cell.row or 1][cell and cell.col or k]
            if ball.line==0 or charge>ball.charge then
                ball.line,ball.charge=i,charge
            end
            if remaining>0 and line.mask[k] then
                local natural=ball.symbol==line.match or ball.alias==line.match
                add(natural and ball.symbol or line.match,ball.col,ball.row,charge,i,true)
                remaining=remaining-1
            end
        end
    end
    if rules and rules.split then
        local first=batch[1]
        table.insert(batch,2,{symbol=first.symbol,charge=first.charge,line=first.line,
            alias=first.alias,col=first.col,row=first.row,copy=true})
    end
    return batch
end

function M.energy(batch)
    local charge=0
    for _,ball in ipairs(batch) do charge=charge+ball.charge end
    return charge
end

function M.multiplier(id,slot,alias)
    if (id==4 or alias==4) and (slot==1 or slot==5) then return 2.5 end
    if (id==6 or alias==6) and slot==3 then return 5 end
    return M.pockets[slot]
end

function M.new(batch,startTime,seed,rules,gilded)
    local sim=Board.new(batch,startTime,seed,rules,gilded)
    local drop={sim=sim,records={},landed=0,launched=0,total=0,
        hits=0,hitsByKind={peg=0,lit=0,bumper=0},
        triggers={},bonus={0,0,0,0,0},seenSlots={},rainbow=0}
    if sim.rules.bullseye then
        drop.bullseye=sim:roll('bullseye',5)
        drop.triggers.bullseye=1
    end
    if sim.wind then drop.triggers.compassrose=1 end
    if sim.fireflies and next(sim.fireflies) then drop.triggers.firefly=1 end
    return drop
end

-- Permanent changes to the rails are visible even before the next pull.
function M.railBonus(rules,slot)
    if slot==1 or slot==5 then return rules.paddle and 1 or 0 end
    if rules.sluice then return slot==3 and -1 or 1.5 end
    return 0
end

-- A mirror shares the rail but never claims the next real ball's bonus.
function M.pocketBonus(drop,slot,reflected)
    local rules=drop.sim.rules
    return M.railBonus(rules,slot)+drop.bonus[slot]+(drop.lamp==slot and 2 or 0)+drop.rainbow
        +(drop.bullseye==slot and 4 or 0)+(not reflected and drop.beacon==slot and 4 or 0)
        +(not reflected and rules.mooring and drop.last and drop.last.slot==slot and 2 or 0)
end

local function trigger(drop,id)
    drop.triggers[id]=(drop.triggers[id] or 0)+1
end

-- All impacts share base and fusion bonuses. Only physical hits can
-- activate contact items, modify a pin or start another chain.
local function impact(drop,rec,pin,physical)
    local id=rec.symbol
    local gain=M.pins[pin]
    if (id==1 or rec.alias==1) and rec.hits<3 then gain=gain+1 end
    if (id==3 or rec.alias==3) and pin=='bumper' then gain=gain+6 end
    if (id==5 or rec.alias==5) and pin=='lit' then gain=gain+4 end
    if physical and pin=='peg' and drop.sim.rules.frost then
        gain=gain+1
        trigger(drop,'frost')
    end
    rec.hits,rec.boost=rec.hits+1,rec.boost+gain
    drop.hits=drop.hits+1
    drop.hitsByKind[pin]=drop.hitsByKind[pin]+1
    return gain
end

local function launch(drop,ball)
    local data=ball.data
    local rec={originX=ball.x,originY=ball.y,hits=0,contacts=0,boost=10,
        charge=data.charge,symbol=data.symbol,copy=data.copy,bonus=data.bonus,alias=data.alias or 0,
        child=data.child,parent=data.parent}
    if drop.sim.rules.potluck then
        rec.potluck=1+drop.sim:roll('potluck',9)
        rec.boost=rec.boost+rec.potluck
        trigger(drop,'potluck')
    end
    drop.launched=drop.launched+1
    drop.records[ball.id]=rec
    return rec
end

-- Pin positions are fixed, but gilding can change their material between
-- two explosions. Cache the distance order, never the point values.
local nearest={}
local function neighbours(index)
    if not nearest[index] then
        local origin,order,dist=Board.pegs[index],{},{}
        for i,p in ipairs(Board.pegs) do
            if i~=index then
                order[#order+1]=i
                dist[i]=(p.x-origin.x)^2+(p.y-origin.y)^2
            end
        end
        table.sort(order,function(a,b)
            if dist[a]==dist[b] then return a<b end
            return dist[a]<dist[b]
        end)
        nearest[index]=order
    end
    return nearest[index]
end

local function hitDrums(drop,ball,index,rec,onEvent,kind)
    local gain=0
    for _,peg in ipairs(drop.sim.layout.pegs) do
        if peg.kind=='bumper' then gain=gain+impact(drop,rec,'bumper') end
    end
    rec[kind..'Gain']=gain
    trigger(drop,kind)
    if onEvent then onEvent(kind,ball,index,rec) end
end

local function firstContact(drop,ball,index,rec,onEvent)
    local sim=drop.sim
    if sim.rules.fork and not rec.child and ball.id<=2 then
        local child=sim:fork(ball,index)
        -- Reserve report positions for original balls still on the rail.
        for id=#drop.records+1,child.id-1 do drop.records[id]={pending=true} end
        local childRec=launch(drop,child)
        trigger(drop,'fork')
        if onEvent then onEvent('fork',child,index,childRec) end
    end
    if sim.rules.nova then
        local order=neighbours(index)
        rec.novaPins,rec.novaGain={},0
        for i=1,2 do
            local j=order[i]
            rec.novaPins[i]=j
            local pin=sim:material(j)
            rec.novaGain=rec.novaGain+impact(drop,rec,pin)
        end
        trigger(drop,'nova')
        if onEvent then onEvent('nova',ball,index,rec) end
    end
    if sim.rules.windchime and rec.alias~=0 then
        hitDrums(drop,ball,index,rec,onEvent,'windchime')
    end
end

-- Bonus contacts score their real materials but never recursively activate
-- devices. Meteor excludes the first pin and draws without replacement.
local function extraHits(drop,kind,ball,index,rec,onEvent)
    local sim=drop.sim
    local nearby=neighbours(index)
    local pins,gain={},0
    if kind=='meteor' then
        local pool={unpack(nearby)}
        for j=1,sim:roll(kind,4) do
            pins[j]=table.remove(pool,sim:roll(kind,#pool))
        end
    else
        pins[1],pins[2]=nearby[1],nearby[2]
    end
    for _,i in ipairs(pins) do gain=gain+impact(drop,rec,sim:material(i)) end
    rec.extraPins,rec.extraGain=pins,gain
    trigger(drop,kind)
    if onEvent then onEvent(kind,ball,index,rec) end
end

-- Collision bonuses use integer tenths. Apply slot multipliers only at landing.
function M.event(drop,kind,ball,index,onEvent)
    local sim=drop.sim
    local rules=sim.rules
    if kind=='spawn' then
        launch(drop,ball)
        if ball.data.copy then trigger(drop,'split') end
        if rules.lantern and drop.launched==1 then
            drop.lamp=Board.slotAt(ball.x)
            trigger(drop,'lantern')
        end
    end
    local rec=drop.records[ball.id]
    if kind=='hit' then
        local pin=sim:material(index)
        rec.pin,rec.gain=pin,impact(drop,rec,pin,true)
        rec.contacts=rec.contacts+1
        if rec.contacts==1 then firstContact(drop,ball,index,rec,onEvent) end
        if rules.meteor and rec.contacts==1 then extraHits(drop,'meteor',ball,index,rec,onEvent) end
        if rules.sonar and pin=='bumper' then extraHits(drop,'sonar',ball,index,rec,onEvent) end
        if rules.pinata and not rec.pinata and sim:roll('pinata',100)<=15 then
            rec.pinata=true
            rec.boost=rec.boost+15
            trigger(drop,'pinata')
            if onEvent then onEvent('pinata',ball,index,rec) end
        end
        if rules.flare and rec.contacts==6 then
            rec.boost=rec.boost+10
            trigger(drop,'flare')
            if onEvent then onEvent('flare',ball,index,rec) end
        end
        if rules.gild and Board.pegs[index].kind=='peg' and not sim.gilded[index] then
            sim.gilded[index]=true
            trigger(drop,'gild')
        end
        if rules.amber and rec.alias==0 and pin=='lit' and not rec.amber then
            rec.amber=true
            rec.boost=rec.boost+10
            trigger(drop,'amber')
            if onEvent then onEvent('amber',ball,index,rec) end
        end
        if rules.arc and pin=='lit' and not rec.discharged then
            rec.discharged=true
            hitDrums(drop,ball,index,rec,onEvent,'arc')
        end
    elseif kind=='paddle' then
        rec.paddle=true
        trigger(drop,'paddle')
    elseif kind=='spring' or kind=='glider' or kind=='balloon' then
        trigger(drop,kind)
    elseif kind=='portal' or kind=='pump' or kind=='lifering' or kind=='tide' then
        trigger(drop,kind)
        rec.fromY=ball.fromY
    elseif kind=='land' and not rec.slot then
        rec.slot=index
        rec.multiplier=M.multiplier(rec.symbol,index,rec.alias)+M.pocketBonus(drop,index)
        -- A child can be born below the current. Even with opposing
        -- currents the edge bonus is active. Count the paddle once per ball.
        if rules.paddle and not rec.paddle and (index==1 or index==5) then trigger(drop,'paddle') end
        if rules.sluice and index>=2 and index<=4 then trigger(drop,'sluice') end
        if rules.mooring and drop.last and drop.last.slot==index then
            trigger(drop,'mooring')
            if onEvent then onEvent('mooring',ball,index,rec) end
        end
        -- A real contact is a physical collision. Chains may add many
        -- score hits, and returns continue the same contact count.
        if rules.net and rec.contacts<=8 then
            rec.multiplier=rec.multiplier+1.5
            trigger(drop,'net')
            if onEvent then onEvent('net',ball,index,rec) end
        end
        if drop.beacon==index then trigger(drop,'beacon') end
        if rules.clover and sim:roll('clover',4)==1 then
            rec.multiplier=rec.multiplier+3
            rec.clover=true
            trigger(drop,'clover')
            if onEvent then onEvent('clover',ball,index,rec) end
        end
        rec.points=math.floor(rec.charge*rec.boost*rec.multiplier/10)
        if rules.mirrorboard then
            -- Read both slots before the actual landing raises any bonus.
            -- The reflection scores separately and does not land a second time.
            local other=6-index
            rec.mirrorSlot=other
            rec.mirrorMultiplier=M.multiplier(rec.symbol,other,rec.alias)+M.pocketBonus(drop,other,true)
            rec.mirrorPoints=math.floor(rec.charge*rec.boost*rec.mirrorMultiplier/40)
            rec.points=rec.points+rec.mirrorPoints
            trigger(drop,'mirror')
            trigger(drop,'mirrorboard')
            if onEvent then onEvent('mirror',ball,index,rec) end
        end
        drop.landed=drop.landed+1
        drop.total=drop.total+rec.points
        drop.last=rec
        -- Apply to later landings, even when several arrive in one tick.
        if rules.beacon then
            drop.beacon=drop.landed<#sim.queue and sim:roll('beacon',5) or nil
        end
        if rules.rainbowrail and not drop.seenSlots[index] then
            drop.seenSlots[index]=true
            drop.rainbow=drop.rainbow+0.5
            trigger(drop,'rainbowrail')
        end
        if rules.relay then
            local raised=false
            for side=-1,1,2 do
                local i=index+side
                if drop.bonus[i] and drop.bonus[i]<3 then
                    drop.bonus[i]=drop.bonus[i]+1
                    raised=true
                end
            end
            if raised then trigger(drop,'relay') end
        end
    end
    return rec
end
return M

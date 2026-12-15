-- Share line charge across its original balls before applying launch items.
-- No part of the slot evaluation is directly credited to the island.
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

-- Keep the first island unchanged. Later islands allow time to use
-- supplies even as overlapping colours increase the number of matches.
local targets={
    standard={295,495,790,1130,1655,2100},
    quad={580,1150,2200,3800,6800,11200},
    grid={865,1850,3350,5850,10750,17500},
    lock={325,600,1100,1900,3400,5300},
    cross={865,1850,3350,5850,10750,17500},
    cascade={410,920,1830,3290,6250,10200},
    orbit={1110,2390,4330,7590,14000,22750}
}
function M.targets(core)
    return {unpack(targets[core])}
end

-- The relic catalogue is shared by both voyage rulesets.
function M.description(game,info,i)
    local s=info.lines[i]
    if not game.marble then return s end
    -- Keep the inventory category distinct from actual pin-table devices.
    if not s:find('图案道具',1,true) then s=s:gsub('图案','弹珠') end
    return (s:gsub('基础分','基础能量'):gsub('本线得分','本线能量'):gsub('得分','能量'):gsub(' 分',' 能量')
        :gsub('同一行四枚相同，行分翻倍','四同让本行能量翻倍')
        :gsub('上中下三行同时计分','上中下三行分别出球')
        :gsub('单行三轮，保留原版关卡','单行三轮，每转出一组球'))
end

local counts={miss=1,pair=2,triple=3}

-- Use the real contributor to a mixed match for the reel badge. The two
-- quad windows still prefer opposite ends when several sources qualify.
local function contributor(line,symbols,reverse)
    local row,aliases=line.symbols or symbols,line.fusion
    if not line.match then return 2,row[2] end
    local natural
    for n=1,3 do
        local k=reverse and 4-n or n
        local id=row and row[k]
        if id and (not line.mask or line.mask[k]) then
            if aliases and aliases[id]==line.match then return k,id end
            if id==line.match and not natural then natural=k end
        end
    end
    return natural or 2,line.match
end

function M.line(line,symbols)
    local _,id=contributor(line,symbols)
    return counts[line.kind],id
end

function M.source(line,symbols,core,j)
    local column,id=contributor(line,symbols,core=='quad' and j==2)
    if core=='quad' then column=column+j-1 end
    return column,counts[line.kind],id
end

function M.make(result,symbols,rules,fusion)
    local batch={}
    for i,line in ipairs(result.lines or {result}) do
        local row,aliases=line.symbols or symbols,line.fusion or fusion
        local count,charge=counts[line.kind],line.score
        if result.doubled and result.doubled[line.row] then charge=charge*2 end
        local sent=0
        local function add(id,column)
            sent=sent+1
            local share=math.floor(charge/count)+(sent<=charge%count and 1 or 0)
            batch[#batch+1]={symbol=id,alias=aliases and aliases[id] or 0,
                charge=share,line=i,column=column}
        end
        if not line.match then
            add(row[2],2)
        else
            -- A borrowed colour counts toward the match without repainting
            -- the source ball. Only pure wildcard substitutions change type.
            if row then
                for k=1,3 do
                    local id=row[k]
                    local matches=id==line.match or (aliases and aliases[id]==line.match)
                    if (line.mask and line.mask[k]) or (not line.mask and matches) then
                        add(matches and id or line.match,k)
                        if sent==count then break end
                    end
                end
            end
            -- A simulated payline may supply just the match and its score.
            while sent<count do add(line.match) end
        end
    end
    if rules and rules.split then
        local first=batch[1]
        table.insert(batch,2,{symbol=first.symbol,charge=first.charge,line=first.line,
            alias=first.alias,column=first.column,copy=true})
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
        charge=data.charge,symbol=data.symbol,copy=data.copy,alias=data.alias or 0,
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

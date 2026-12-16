-- New launch, physical-contact and pocket rules, including old-item interactions.
local M=require('src.marbles')
local Board=require('src.pegboard')
local Run=require('src.voyage')
local R=require('src.relics')
local first=function() return 1 end

-- Split is once per pull, after four-of-a-kind doubles every launch.
local u=Run.new(first,first,true,3)
assert(u:setCore('quad') and u:choose(1))
u.items={'split'}
u:enter(2)
assert(u:spin() and u:finish(0,853))
local batch=u.batch
assert(#batch==9 and batch[2].copy and batch[2]~=batch[1])
for _,b in ipairs(batch) do assert(b.charge==94) end
assert(batch[2].symbol==1 and batch[2].line==1 and M.energy(batch)==9*94)
assert(u:updateDrop(25) and u.drop.triggers.split==1)
assert(u.drop.records[1].originX~=u.drop.records[2].originX)
assert(u.drop.records[2].copy and not u.drop.records[3].copy)
local miss={kind='miss',score=17,symbols={1,4,2}}
local function rows(...)
    local result={window={...},lines={}}
    for i,row in ipairs(result.window) do
        local pair=row[1]==row[2]
        result.lines[i]={kind=pair and 'pair' or 'miss',score=pair and 21 or 17,
            match=pair and row[1],mask={pair,pair,false},
            cells={{row=i,col=1},{row=i,col=2},{row=i,col=3}}}
    end
    return result
end
local pair={3,3,6}
local mixed=M.make(rows(miss.symbols,pair),nil,{split=true})
assert(#mixed==8 and mixed[2].symbol==1 and mixed[3].charge==17 and mixed[8].bonus)
assert(M.energy(mixed)==4*17+4*21 and M.energy(M.make(miss))==3*17)

-- Frost is awarded on silver only. Virtual bumper hits never count toward flare.
local pin={}
for i,p in ipairs(Board.pegs) do pin[p.kind]=i end
local data={symbol=2,charge=10}
local drop=M.new({data},0,447,{gild=true,arc=true,flare=true,frost=true},{})
local ball={id=1,x=150,data=data}
local rec=M.event(drop,'spawn',ball,1)
local fireworks=0
local function hit(index)
    M.event(drop,'hit',ball,index,function(kind)
        if kind=='flare' then fireworks=fireworks+1 end
    end)
end
hit(pin.peg)
assert(rec.boost==12 and drop.triggers.frost==1 and drop.triggers.gild==1)
hit(pin.peg)
assert(rec.hits==5 and rec.contacts==2 and rec.boost==30 and drop.triggers.arc==1)
for i=3,5 do hit(pin.lit) end
assert(rec.contacts==5 and rec.boost==39 and not drop.triggers.flare)
hit(pin.lit)
assert(rec.boost==52 and fireworks==1)
for i=7,12 do hit(pin.lit) end
assert(fireworks==1 and drop.triggers.flare==1 and drop.triggers.frost==1)

-- Lamp uses the first spawn, even if another ball lands first. Relay has
-- its own +3 cap. A new slot improves only the following balls.
local rules={relay=true,rainbowrail=true,lantern=true}
drop=M.new({},0,24,rules,{})
local balls={}
for i=1,7 do
    local b={id=i,x=i==1 and 120 or 59,data={symbol=6,charge=10}}
    balls[i]=b
    M.event(drop,'spawn',b,i)
end
assert(drop.lamp==3 and drop.triggers.lantern==1)
local function land(id,slot,multiplier)
    local result=M.event(drop,'land',balls[id],slot)
    assert(result.multiplier==multiplier and result.points==multiplier*10)
end
land(2,2,1)
land(1,3,5+2+1+0.5)
land(3,2,1+1+1)
land(4,2,1+1+1)
land(5,2,1+1+1)
land(6,3,5+2+3+1)
land(7,1,1.5+3+1)
assert(drop.rainbow==1.5 and drop.triggers.rainbowrail==3)
assert(M.pocketBonus(drop,3)==6.5 and drop.landed==7)
local nextDrop=M.new({},1,24,rules,{})
assert(not nextDrop.lamp and M.pocketBonus(nextDrop,3)==0 and not next(nextDrop.seenSlots))

-- Replays exercise every subset of the new devices, including returns.
local function replay(mask,dt)
    local flags={pump=true,arc=true}
    for i,id in ipairs(R.groups[R.info.split.group].ids) do
        if math.floor(mask/2^(i-1))%2==1 then flags[id]=true end
    end
    local queue=M.make(rows(pair,miss.symbols,pair),nil,flags)
    local d=M.new(queue,mask/19,385+mask*83,flags,{})
    local sprung={}
    local function emit(kind,b,i)
        if kind=='spring' then
            assert(flags.spring and b.vy<=-295 and not sprung[b.id])
            assert(Board.pegs[i].kind=='bumper')
            sprung[b.id]=true
        end
        M.event(d,kind,b,i)
    end
    while not d.sim:update(dt,emit) do assert(d.sim.tick<25*240) end
    assert(d.landed==#queue and #queue==(flags.split and 12 or 11))
    local total,expected=0,0
    for _,record in ipairs(d.records) do
        total=total+record.points
        if flags.flare and record.contacts>=6 then expected=expected+1 end
    end
    assert(total==d.total and (d.triggers.flare or 0)==expected)
    assert((d.triggers.frost or 0)==(flags.frost and d.hitsByKind.peg or 0))
    return d
end
local seen={}
for mask=0,63 do
    local slow,fast=replay(mask,1/60),replay(mask,4/60)
    assert(slow.sim.tick==fast.sim.tick and slow.total==fast.total)
    for id,n in pairs(slow.triggers) do
        assert(fast.triggers[id]==n)
        seen[id]=true
    end
end
for _,id in ipairs(R.groups[R.info.split.group].ids) do assert(seen[id],id) end
print('OK: copied charge, silver and arc interactions, lamp and pocket stacking, 64 device combinations at 1x and 4x')

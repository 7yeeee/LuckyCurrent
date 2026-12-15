-- The twelve board devices roll exclusively from the current drop seed.
local M=require('src.marbles')
local Board=require('src.pegboard')
local R=require('src.relics')
local devices={
    'potluck','bullseye','firefly','meteor','clover','pinata',
    'glider','lifering','balloon','compassrose','sonar','beacon'
}
local pins={}
for i,p in ipairs(Board.pegs) do pins[p.kind]=i end

-- Temporary gold is local to the field, except for an actual hammer hit.
do
    local gilded={[pins.peg]=true}
    local rules={firefly=true,gild=true,arc=true}
    local data={symbol=5,charge=10}
    local d=M.new({data},0,71,rules,gilded)
    local count,index=0
    for i in pairs(d.sim.fireflies) do
        assert(Board.pegs[i].kind=='peg' and not gilded[i] and d.sim:material(i)=='lit')
        count,index=count+1,i
    end
    assert(count==8)
    local ball={id=1,data=data}
    M.event(d,'spawn',ball,1)
    M.event(d,'hit',ball,index)
    assert(d.triggers.gild==1 and d.triggers.arc==1 and gilded[index])
    local clean=M.new({},0,71,{},gilded)
    for i in pairs(d.sim.fireflies) do
        assert(clean.sim:material(i)==(i==index and 'lit' or 'peg'))
    end
end

-- The target lasts one turn. A beacon is good for just the next real
-- landing. A lucky clover changes only that ball, never a mirror payout.
do
    local balls={}
    for j=1,3 do balls[j]={symbol=4,charge=10,alias=6} end
    local d=M.new(balls,0,1,{beacon=true,bullseye=true,clover=true,mirrorboard=true})
    local function land(id,slot)
        local b={id=id,data=balls[id]}
        local rec=M.event(d,'spawn',b,id)
        local mirrored=M.multiplier(4,6-slot,6)+(d.bullseye==6-slot and 4 or 0)
        local actual=M.multiplier(4,slot,6)+(d.bullseye==slot and 4 or 0)+(d.beacon==slot and 4 or 0)
        M.event(d,'land',b,slot)
        assert(rec.multiplier==actual+(rec.clover and 3 or 0))
        assert(rec.mirrorMultiplier==mirrored)
        assert(rec.points==10*rec.multiplier+math.floor(10*mirrored/4))
    end
    assert(not d.beacon and M.pocketBonus(d,d.bullseye)==4)
    land(1,d.bullseye)
    land(2,d.beacon)
    land(3,d.beacon%5+1)
    assert(not d.beacon and d.triggers.beacon==1 and d.landed==3)
end

-- Neither a pump nor a raft resets the other's once-per-ball flag.
do
    local d=M.new({{symbol=1,charge=5}},0,73,{pump=true,lifering=true})
    local function event(...) M.event(d,...) end
    d.sim:update(1/240,event)
    local b=d.sim.active[1]
    event('hit',b,pins.peg)
    local boost=d.records[1].boost
    for i,x in ipairs({90,150,90}) do
        b.x,b.y,b.vx,b.vy=90,227.9,0,150
        local done=d.sim:update(1/240,event)
        assert(b.x==x and done==(i==3) and d.records[1].boost==boost)
        if i<3 then assert(d.landed==0 and b.y==6) end
    end
    assert(d.triggers.pump==1 and d.triggers.lifering==1 and d.landed==1)
end

-- Adding score-only devices must not perturb trajectories or other rolls.
local function replay(seed,flags,dt,seen)
    local data={}
    for i=1,9 do data[i]={charge=10+i,line=i,symbol=(i-1)%6+1,alias=i%6+1} end
    local d=M.new(data,seed/7,seed,flags,{})
    local trace={}
    local function event(kind,ball,i)
        trace[#trace+1]=table.concat({d.sim.tick,kind,ball.id,i},'/')
        M.event(d,kind,ball,i,function(name,other,index,rec)
            if name=='meteor' or name=='sonar' then
                local n=#rec.extraPins
                assert(n>=1 and n<=4 and (name~='sonar' or n==2))
                local unique={[index]=true}
                for _,pin in ipairs(rec.extraPins) do
                    assert(not unique[pin] and Board.pegs[pin])
                    unique[pin]=true
                end
            end
        end)
    end
    while not d.sim:update(dt,event) do assert(d.sim.tick<=25*240) end
    assert(d.launched==#data and d.landed==#data)
    local total=0
    for _,rec in ipairs(d.records) do
        total=total+rec.points
        if flags.potluck then assert(rec.potluck>=2 and rec.potluck<=10) end
        assert(rec.points==math.floor(rec.charge*rec.boost*rec.multiplier/10)+(rec.mirrorPoints or 0))
    end
    assert(total==d.total)
    for _,id in ipairs({'potluck','meteor','clover','pinata','glider','lifering','balloon'}) do
        assert((d.triggers[id] or 0)<=d.launched)
    end
    if seen then for id in pairs(d.triggers) do seen[id]=true end end
    return table.concat(trace,','),d
end

local all=R.build(nil,devices).board
local seen,slots,dirs={},{},{}
for _,id in ipairs(devices) do assert(all[id] and R.info[id].kind=='board') end
for _,id in ipairs({'pump','spring','gild','arc','flare','relay','rainbowrail','portal','frost','tide'}) do all[id]=true end
for seed=1,12 do
    local trace,d=replay(seed,all,1/60,seen)
    slots[d.bullseye],dirs[d.sim.wind]=true,true
    for _,dt in ipairs({2/60,4/60}) do
        local other,v=replay(seed,all,dt)
        assert(trace==other and d.total==v.total and d.bullseye==v.bullseye)
        for _,id in ipairs(devices) do assert(d.triggers[id]==v.triggers[id]) end
    end
end
for _,id in ipairs(devices) do assert(seen[id],id) end
assert(dirs[-1] and dirs[1] and next(slots,next(slots)))
local base,d=replay(927,{potluck=true},1/60)
local copy,v=replay(927,{potluck=true,bullseye=true,clover=true,pinata=true,meteor=true,sonar=true},4/60)
assert(base==copy and d.total<=v.total)
for i,rec in ipairs(d.records) do assert(rec.potluck==v.records[i].potluck) end
print('OK: 12 board devices, transient gold, pocket rolls, chained returns, independent RNG, 1/2/4x replay')

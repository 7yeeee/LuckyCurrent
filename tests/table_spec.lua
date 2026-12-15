local Board=require('src.pegboard')
local M=require('src.marbles')
local R=require('src.relics')
local ids={'amber','windchime','paddle','sluice','mooring','net'}
local rules=R.build(nil,ids).board
for _,id in ipairs(ids) do assert(rules[id] and R.info[id].kind=='board',id) end
local pins={}
for i,p in ipairs(Board.pegs) do pins[p.kind]=i end
local function spawn(d,i,alias)
    local b={id=i,data={symbol=4,alias=alias,charge=10},x=150,y=6}
    return b,M.event(d,'spawn',b,i)
end

-- Only real gold impacts count for amber, including gold created by a
-- previous collision. A mixed ball can ring the drums and discharge once.
do
    local d=M.new({},0,9,{amber=true,windchime=true,gild=true,arc=true})
    local b,r=spawn(d,1)
    M.event(d,'hit',b,pins.peg)
    assert(r.boost==11 and not d.triggers.amber and not d.triggers.windchime)
    M.event(d,'hit',b,pins.peg)
    M.event(d,'hit',b,pins.lit)
    assert(r.boost==11+3+10+15+3 and d.triggers.amber==1)
    b,r=spawn(d,2,3)
    M.event(d,'hit',b,pins.lit)
    M.event(d,'hit',b,pins.lit)
    assert(r.contacts==2 and r.hits==8 and r.windchimeGain==33 and r.arcGain==33)
    assert(d.triggers.amber==1 and d.triggers.arc==2 and d.triggers.windchime==1)
end

-- A mirror neither starts nor receives a streak. Sluice and paddle
-- change the rails themselves, including both halves of a mirror.
do
    local rules={sluice=true,paddle=true,mooring=true,mirrorboard=true}
    local d=M.new({},0,71,rules)
    for i,slot in ipairs({3,3,3,1,5,5,2,4}) do
        local b,r=spawn(d,i,6)
        local base=({3.5,2.5,4,2.5,3.5})[slot]
        local actual=base+((i==2 or i==3 or i==6) and 2 or 0)
        assert(M.multiplier(4,slot,6)+M.pocketBonus(d,slot)==actual)
        M.event(d,'land',b,slot)
        assert(r.multiplier==actual and r.mirrorMultiplier==base)
        assert(r.points==10*actual+math.floor(10*base/4))
    end
    assert(d.triggers.mooring==3 and d.triggers.sluice==5 and d.triggers.paddle==3)
    assert(M.pocketBonus(M.new({},0,71,rules),4)==1.5)
end

-- Exactly eight physical hits still qualify, regardless of bonus hits.
do
    local d=M.new({},0,12,{net=true,nova=true,windchime=true,mirrorboard=true})
    for i=1,2 do
        local b,r=spawn(d,i,6)
        for hit=1,7+i do M.event(d,'hit',b,pins.peg) end
        M.event(d,'land',b,3)
        assert(r.contacts==7+i and r.hits==12+i)
        assert(r.multiplier==(i==1 and 6.5 or 5) and r.mirrorMultiplier==5)
    end
    assert(d.triggers.net==1)
end

-- Stream direction, opposing currents and one application per real ball.
local function current(flags)
    local d=M.new({{symbol=1,charge=10}},0,5,flags)
    local function event(...) M.event(d,...) end
    d.sim:update(1/240,event)
    local b=d.sim.active[1]
    b.x,b.y,b.vx,b.vy=90,129,0,0
    d.sim:update(2/240,event)
    return b.vx,d.triggers
end
local vx,t=current({paddle=true})
assert(vx<0 and t.paddle==1)
assert(current({tide=true})>0)
assert(current({paddle=true,tide=true})==0)

-- Child balls, mirror payouts and returns all share the event timeline.
local function replay(seed,speed)
    local data,trace={},{}
    for i=1,9 do
        data[i]={symbol=1+(i-1)%6,alias=i%2==1 and 1+i%6 or 0,charge=i+10}
    end
    local d=M.new(data,seed*.37,seed,rules)
    local function log(k,b,index)
        trace[#trace+1]=table.concat({d.sim.tick,k,b.id,index},'/')
    end
    local function event(k,b,index)
        log(k,b,index)
        M.event(d,k,b,index,log)
    end
    while not d.sim:update(speed/60,event) do assert(d.sim.tick<25*240) end
    local sum=0
    for _,r in ipairs(d.records) do
        assert(r.points==math.floor(r.charge*r.boost*r.multiplier/10)+r.mirrorPoints)
        sum=sum+r.points
    end
    assert(sum==d.total and d.landed==#data)
    for _,id in ipairs(ids) do trace[#trace+1]=d.triggers[id] or 0 end
    trace[#trace+1]=d.total
    return table.concat(trace,',')
end
rules.pump,rules.fork,rules.mirrorboard=true,true,true
for seed=1,8 do
    local trace=replay(seed,1)
    assert(trace==replay(seed,2) and trace==replay(seed,4))
end
print('OK: 6 table devices, colour-specific hits, shared rails, physical contact cap and 1/2/4x playback')

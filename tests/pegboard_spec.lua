-- Run with Lua 5.1 / LuaJIT from the project root: lua tests/pegboard_spec.lua
local Board=require('src.pegboard')
local abs=math.abs
local W,H=Board.width,Board.height
assert(W==300 and H==228 and Board.dividerY==206)
local pins={}
for i,p in ipairs(Board.pegs) do
    assert(p.r==({peg=3,lit=4,bumper=9})[p.kind])
    pins[p.kind]=i
    local mirror=false
    for j,q in ipairs(Board.pegs) do
        if q.x==W-p.x and q.y==p.y and q.kind==p.kind then mirror=true end
        if i~=j then
            assert((p.x-q.x)^2+(p.y-q.y)^2>(p.r+q.r+10)^2)
        end
    end
    assert(mirror)
end
assert(pins.peg and pins.lit and pins.bumper)

-- Isolate a central impact on each obstacle to measure the outgoing speed.
local function rebound(symbol,kind)
    local sim=Board.new({{symbol=symbol}},0,1)
    sim:update(1/240)
    local ball=sim.active[1]
    local i=pins[kind]
    local peg=Board.pegs[i]
    ball.x,ball.y,ball.vx,ball.vy=peg.x,peg.y-peg.r-ball.r,0,100
    local count=0
    sim:update(1/240,function(event,b,k)
        assert(event=='hit' and b==ball and k==i)
        count=count+1
    end)
    assert(count==1 and ball.vy<0)
    return -ball.vy
end
local ordinary=rebound(1,'peg')
assert(rebound(2,'peg')>ordinary)
assert(rebound(1,'bumper')>ordinary)
assert(rebound(1,'lit')==ordinary)

-- Stress the rounded divider caps, both side walls and exact vertical drops.
for rail=0,5 do
    local sim=Board.new({{symbol=3}},0,5)
    assert(not sim:update(1/240))
    local b=sim.active[1]
    b.x,b.y,b.vx,b.vy=rail*60,Board.dividerY-7,0,285
    if rail==0 or rail==5 then
        b.x=rail==0 and 5 or W-5
        b.vx=rail==0 and -170 or 170
    end
    sim:update(1/240)
    if rail==0 then assert(b.vx>0) elseif rail==5 then assert(b.vx<0)
    else assert(b.vy<0 and abs(b.vx)>0) end
    assert(sim:update(4))
end

local slots,contacts={},{}
local function run(n,startTime,seed,dt,tilt,record)
    local batch={}
    for i=1,n do batch[i]={symbol=(i+seed)%6+1} end
    local sim=Board.new(batch,startTime,seed)
    local spawned,landed,latest,sequence={},{},{},{}
    local launched,finished,previous=0,0,nil
    local function onEvent(kind,b,i)
        local id=b.id
        assert(b.data==batch[id] and b.r==5 and not landed[id])
        if record then
            sequence[#sequence+1]=table.concat({kind,id,i,b.age,b.x,b.y},'/')
        end
        if kind=='spawn' then
            assert(not spawned[id] and id==launched+1 and i==id)
            assert(abs(b.x-Board.track(startTime+sim.tick/240))<1e-7)
            if previous then assert(sim.tick-previous>=24 and sim.tick-previous<=31) end
            spawned[id],latest[id],previous=b,{},sim.tick
            launched=launched+1
        elseif kind=='hit' then
            local p=assert(Board.pegs[i])
            assert(spawned[id]==b and b.age-(latest[id][i] or -100)>24)
            assert(abs((b.x-p.x)^2+(b.y-p.y)^2-(b.r+p.r)^2)<1e-6)
            contacts[p.kind],latest[id][i]=true,b.age
        else
            assert(kind=='land' and spawned[id]==b)
            assert(b.y==H and i>=1 and i<=5 and i==math.floor(b.x/60)+1)
            slots[i],landed[id],finished=true,true,finished+1
        end
    end
    local done=false
    while not done do
        done=sim:update(dt,onEvent)
        if tilt and sim.tick>=160 then
            for _,b in ipairs(sim.active) do b.vx=b.vx+tilt end
            tilt=nil
        end
        assert(sim.tick<8*240,'batch did not settle')
        for _,b in ipairs(sim.active) do
            assert(spawned[b.id]==b and not landed[b.id])
            assert(b.x>=b.r and b.x<=W-b.r and b.y>=b.r and b.y<H)
            assert(abs(b.vx)<1000 and abs(b.vy)<1000)
            if b.y>=Board.dividerY then
                local gap=abs(b.x-60*math.floor(b.x/60+0.5))
                assert(gap>=b.r-1e-6)
            end
        end
    end
    assert(launched==n and finished==n and #sim.active==0)
    assert(sim:update(1,onEvent))
    return table.concat(sequence,',')
end

-- Replay across unrelated presentation rates, including a single large frame.
local trace=run(18,0,42,1/60,nil,true)
assert(trace==run(18,0,42,1/137,nil,true))
assert(trace==run(18,0,42,9,nil,true))
assert(trace~=run(18,0,43,1/60,nil,true))
for x=25,275 do
    local time=3+(x-25)/125
    run(1,time,x,1/60)
    run(x%18+1,time,x*17,1/30,x%2==0 and 100 or -100)
end
for slot=1,5 do assert(slots[slot]) end
assert(contacts.peg and contacts.lit and contacts.bumper)
print('OK: pegboard collisions, 251 starting positions, 1-18 balls, tilts, replay and all five bins')

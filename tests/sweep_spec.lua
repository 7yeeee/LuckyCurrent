-- A four-second round trip starting at the midpoint, 125 pixels/second.
-- Keep the reference piecewise so an error in Board.track cannot also
-- silently change the expected release positions.
local Board=require('src.pegboard')
local function near(a,b)
    assert(math.abs(a-b)<1e-8,('expected %.12f, got %.12f'):format(b,a))
end
local function position(t)
    local p=t%4
    if p<1 then return 150+125*p,1 end
    if p<3 then return 275-125*(p-1),-1 end
    return 25+125*(p-3),1
end

for tick=0,2*4*240 do
    local t=tick/240
    local x,dir=Board.track(t)
    local expected,sign=position(t)
    near(x,expected)
    assert(x>=25 and x<=275 and (dir==1 or dir==-1))
    -- At the precise corner both legs meet. Check the outgoing direction
    -- immediately after it and the incoming direction immediately before.
    if t%2~=1 then assert(dir==sign) end
    near(Board.track(t+4),x)
    near(Board.track(t+4000),x)
end
for _,edge in ipairs({1,3,5,7}) do
    local delta=1/960
    local left,before=Board.track(edge-delta)
    local right,after=Board.track(edge+delta)
    near(left,right)
    near(math.abs(Board.track(edge)-left),125*delta)
    assert(before==-after)
end

local function replay(start,seed,steps)
    local batch={}
    for i=1,18 do batch[i]={symbol=(i-1)%6+1,charge=i} end
    local sim=Board.new(batch,start,seed)
    local shots,events,landed={},{},0
    local function record(kind,b,index)
        events[#events+1]=table.concat({kind,sim.tick,b.id,index,b.x,b.y,b.vx,b.vy},'/')
        if kind=='spawn' then
            assert(b.id==#shots+1 and (b.id~=1 or sim.tick==0))
            local time=start+sim.tick/240
            near(b.x,Board.track(time))
            near(b.x,position(time))
            shots[b.id]={x=b.x,vx=b.vx,vy=b.vy,tick=sim.tick}
        elseif kind=='land' then
            landed=landed+1
        end
    end
    local done=false
    for frame=1,2400 do
        local dt=steps[(frame-1)%#steps+1]
        local tick,n=sim.tick,#events
        done=sim:update(dt,record)
        if dt==0 then assert(tick==sim.tick and #events==n) end
        if done then break end
    end
    assert(done and #shots==#batch and landed==#batch)
    return shots,table.concat(events,',')
end

-- Cross both turns and the wrap point within batches. A large update,
-- irregular rendering, pauses and triple speed must preserve every event.
for _,start in ipairs({0.6,2.6,3.875,7+1/137}) do
    local shots,trace=replay(start,403,{1/60})
    assert(shots[1].x~=shots[2].x and shots[2].tick>0)
    for _,steps in ipairs({{1/137},{10},{3/60},{0,1/120,0,1/41,3/60}}) do
        local _,other=replay(start,403,steps)
        assert(trace==other,'frame schedule changed sweep or collisions')
    end
end

-- The clock alone sets launch position. The random seed still affects
-- velocity, and the initial seed cannot freeze subsequent balls in place.
local a=replay(0.25,19,{1/60})
local b=replay(0.75,19,{1/60})
local c=replay(0.25,20,{1/60})
near(b[1].x-a[1].x,62.5)
assert(a[1].vx~=c[1].vx or a[1].vy~=c[1].vy)
for i,ball in ipairs(a) do near(ball.x,c[i].x) end
print('OK: sweep speed, turns, per-ball release positions, pauses, 3x and frame replay')

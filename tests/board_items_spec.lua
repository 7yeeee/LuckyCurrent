-- Replay real physics, including mid-flight returns and simultaneous effects.
-- Each run starts on a clean island. No graphics or global RNG are needed.
local M=require('src.marbles')
local Board=require('src.pegboard')
local ids={'portal','pump','gild','arc','tide','relay'}
local once={portal=true,pump=true,arc=true,tide=true}
local seen={}

local function run(mask,n,steps)
    local flags,batch={},{}
    for i,id in ipairs(ids) do
        if math.floor(mask/2^(i-1))%2==1 then flags[id]=true end
    end
    for i=1,n do batch[i]={symbol=(i+mask)%6+1,charge=3+i} end
    local start=((mask*29+n*13)%960)/240
    local drop=M.new(batch,start,553+mask*307+n,flags,{})
    local sim=drop.sim
    local tag=('board mask %d, %d balls'):format(mask,n)
    local trace=n==18 and {} or nil
    local spawned,landed,called={},{},{}
    local function event(kind,ball,index)
        local i=ball.id
        assert(batch[i] and not landed[i],tag)
        if kind=='spawn' then
            assert(not spawned[i] and i==drop.launched+1,tag)
            assert(math.abs(ball.x-Board.track(start+sim.tick/240))<1e-7,tag)
            spawned[i],called[i]=ball.x,{}
        end
        assert(spawned[i],tag)
        if once[kind] then
            assert(flags[kind] and not called[i][kind],tag..' '..kind)
            called[i][kind]=true
        end
        if kind=='land' then landed[i]=index end
        M.event(drop,kind,ball,index)
        if trace then
            trace[#trace+1]=table.concat({sim.tick,kind,i,index or 0},'/')
        end
    end

    local frame,done=0,false
    repeat
        local dt=steps[frame%#steps+1]
        frame=frame+1
        done=sim:update(dt,event)
        assert(sim.tick<=25*240 and frame<5000,'drop did not settle: '..tag)
    until done
    assert(#sim.active==0 and drop.launched==n and drop.landed==n,tag)
    local total=0
    for i,data in ipairs(batch) do
        local rec=assert(drop.records[i],tag)
        assert(rec.originX==spawned[i] and rec.charge==data.charge,tag)
        assert(rec.slot==landed[i] and M.pockets[rec.slot],tag)
        assert(rec.points==math.floor(data.charge*rec.boost*rec.multiplier/10),tag)
        total=total+rec.points
        if trace then
            trace[#trace+1]=table.concat({rec.originX,rec.slot,rec.boost,rec.multiplier,rec.points},'/')
        end
    end
    assert(total==drop.total,tag)
    for i=1,5 do
        local bonus=drop.bonus[i] or 0
        assert(bonus>=0 and bonus<=3 and (bonus==0 or flags.relay),tag)
        if trace then trace[#trace+1]=bonus end
    end
    for _,id in ipairs(ids) do
        local count=drop.triggers[id] or 0
        assert(count>=0 and (count==0 or flags[id]) and (not once[id] or count<=n),tag..' '..id)
        if count>0 then seen[id]=true end
        if trace then trace[#trace+1]=count end
    end
    if trace then
        trace[#trace+1]=table.concat({sim.tick,drop.hits,drop.total},'/')
        return table.concat(trace,',')
    end
end

for mask=0,2^#ids-1 do
    for n=1,17 do run(mask,n,{1/30}) end
    local standard=run(mask,18,{1/60})
    for _,steps in ipairs({{0,1/137,1/41,3/60},{25}}) do
        assert(run(mask,18,steps)==standard,'frame-dependent board effects for mask '..mask)
    end
end
for _,id in ipairs(ids) do assert(seen[id],'no trigger observed for '..id) end
print('OK: 64 board loadouts, 1-18 balls, bounded returns, event and score replay')

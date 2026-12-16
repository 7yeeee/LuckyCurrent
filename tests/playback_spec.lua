-- Feed the real table controller a partial first frame, pauses and speed
-- changes. A recording of all contacts must match ordinary playback.
local Table=require('src.pin_table')
local Board=require('src.pegboard')
local Run=require('src.voyage')
local function first() return 1 end
local function near(x,y)
    assert(math.abs(x-y)<1e-8,('%.12f ~= %.12f'):format(x,y))
end

local function run(speed,mixed)
    local u=Run.new(first,first,true,3)
    local a={game=u,speed=speed,audio={play=function() end}}
    assert(u:setCore('quad') and u:choose(1))
    u.items={'portal','pump','gild','arc','relay'}
    u:enter(6)
    u.target=1e8
    Table.reset(a)
    Table.update(a,0.09)
    assert(u:spin())
    for _=1,20 do Table.update(a,0.1) end
    near(a.pin.time,2.09)
    local remaining=1/150
    local start=a.pin.time+0.03
    assert(u:finish(start,1681))
    local sim=u.drop.sim
    local trace={}
    function u:updateDrop(dt,listener)
        return Run.updateDrop(self,dt,function(kind,ball,index,rec)
            trace[#trace+1]=table.concat({kind,sim.tick,ball.id,index,ball.x,ball.y},'/')
            listener(kind,ball,index,rec)
        end)
    end
    Table.update(a,0.03+remaining,remaining)
    local wall,played=remaining,remaining*(speed or 1)
    assert(u.drop.launched==1 and #u.batch==8)
    near(u.drop.records[1].originX,Board.track(start))
    near(a.pin.time,start+played)
    near(sim.tick/240+sim.accumulator,played)
    local frame=0
    while u.phase=='drop' do
        frame=frame+1
        assert(frame<1800 and u.score==0)
        if mixed and frame%7==0 then
            local tick,t,n=sim.tick,a.pin.time,#trace
            a.speed=({1,2,4})[frame%3+1]
            Table.update(a,0)
            assert(sim.tick==tick and a.pin.time==t and #trace==n)
        end
        local dt=mixed and (frame%2==0 and 0.049 or 1/113) or 1/60
        wall=wall+dt
        played=played+dt*(a.speed or 1)
        Table.update(a,dt)
        if u.phase=='drop' then
            near(a.pin.time,start+played)
            near(a.pin.x,Board.track(start+played))
            near(sim.tick/240+sim.accumulator,played)
        else
            local duration=sim.tick/240
            local idle=(played-duration)/(a.speed or 1)
            assert(idle>=-1e-8 and idle<dt+1e-8)
            near(a.pin.time,start+duration+idle)
            if not mixed then near(wall-idle,duration/(speed or 1)) end
        end
    end
    local total,rail=u.score,a.pin.time
    assert(total>0 and total==u.drop.total and u.drop.landed==#u.batch)
    for i,rec in ipairs(u.drop.records) do
        near(rec.originX,Board.track(start+(i-1)*sim.interval/240))
    end
    Table.update(a,0.08)
    near(a.pin.time,rail+0.08)
    assert(u.score==total and u.phase=='ready')
    return table.concat(trace,','),total
end

local baseline,score=run()
for _,speed in ipairs({1,2,4}) do
    local events,total=run(speed)
    assert(events==baseline and total==score)
end
local events,total=run(4,true)
assert(events==baseline and total==score)
print('OK: 1x/2x/4x playback, reel boundary, pauses, live switches, identical shots and scores')

-- The first batch is already in flight on entry. Follow the next complete
-- cycle, including the first batch again, to see every launch and landing.
local Board=require('src.pegboard')
local Marbles=require('src.marbles')
local Demo=require('src.arcade_demo')
local randomState=love and love.math and love.math.getRandomState
local before=randomState and randomState()
local standard=Board.new({},0,1).layout

local function run(fps)
    local demo=Demo.new()
    assert(demo.sim.layout~=standard and demo.field.height<standard.height)
    local events,emit={},demo.onEvent
    demo.onEvent=function(kind,ball,i)
        assert(not demo.reels.spinning)
        if kind=='spawn' then
            local x=Board.track(demo.lastStop+(i-1)*demo.sim.interval/240)
            assert(math.abs(ball.x-x)<1e-8 and i==demo.released+1)
        elseif kind=='land' then
            assert(i==Board.slotAt(ball.x) and ball.y==demo.field.height)
        end
        events[#events+1]=table.concat({demo.turn,demo.sim.tick,kind,ball.id,i},'/')
        emit(kind,ball,i)
    end
    for frame=1,60*fps do
        demo:update(1/fps)
        if demo.reels.spinning then
            assert(demo.landed==#demo.batch and #demo.sim.active==0)
        else
            assert(demo.released-demo.landed==#demo.sim.active)
            if demo.lastStop>0 and demo.landed==#demo.batch then
                local n=0
                for j,line in ipairs(demo.result.lines) do
                    for k,id in ipairs(line.symbols) do
                        local reel=demo.reels.list[j+k-1]
                        assert(reel.stopped and reel.strip[reel.pos]==id)
                    end
                    local count,symbol=Marbles.line(line)
                    for i=1,count do
                        n=n+1
                        assert(demo.batch[n].symbol==symbol and demo.batch[n].line==j)
                    end
                end
                assert(n==demo.released)
                if demo.turn==1 then return table.concat(events,',') end
            end
        end
    end
    error('Title demonstration did not loop')
end

assert(run(30)==run(144))
assert(Board.new({},0,1).layout==standard and standard.height==228 and standard.pegs==Board.pegs)
assert(not randomState or randomState()==before)
print('OK: isolated title demo, reel matches, release rail and identical contacts at 30/144 fps')

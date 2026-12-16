-- Follow immediate releases through a complete voyage without a display.
local Run=require('src.voyage')
local function first() return 1 end
local function six() return 6 end

local function start(core)
    local u=Run.new(first,first,true,3)
    assert(u:setCore(core) and u:choose(1))
    assert(u.phase=='ready' and not u:toggleLock(1))
    u.target=1e8
    return u
end

local function settle(u,before,time,expected)
    local d=u.drop
    assert(u.phase=='drop' and d.sim.startTime==time and u.score==before)
    assert(not u:finish(99,1))
    assert(not u:spin() and not u:edit(1,1,'add',6))
    assert(u.drop==d and d.sim.startTime==time and u.phase=='drop')
    local frames=0
    repeat
        assert(u.score==before and u.phase=='drop')
        frames=frames+1
        assert(frames<=3600,'shot did not settle')
    until u:updateDrop(1/60)
    assert(u.phase==expected and d.landed==#u.batch and d.launched==#u.batch)
    assert(d.total>0 and u.score==before+d.total)
    assert(not u:updateDrop(1) and not u:finish(time,3))
    assert(u.phase==expected and u.score==before+d.total)
    return d.total,frames
end

-- Identical launch data must yield the same shot, even when locks change
-- mid-flight. They affect future spins only.
local function replay(hold)
    local u=start('lock')
    assert(u:spin() and not u:edit(1,1,'remove'))
    assert(u:finish(0.056,8821) and u.phase=='drop')
    if hold then assert(u:toggleLock(1) and u:toggleLock(3) and not u:toggleLock(2)) end
    return settle(u,0,0.056,'ready')
end
local score,frames=replay(true)
local refScore,refFrames=replay(false)
assert(score==refScore and frames==refFrames)

-- Clear each stage on its second shot and verify the transitions.
for _,core in ipairs({'standard','quad','grid','lock'}) do
    local u=start(core)
    local earned=0
    for stage=1,6 do
        assert(u.stage==stage and u:total()==earned and u.phase=='ready')
        assert(u.score==0 and u.spins==0 and not next(u.locked))
        assert(not u:toggleLock(1))
        assert(u.core==core)
        u.target,u.rng=1e8,first
        local last=#u.symbols
        local time=stage%2==0 and 3 or 1
        assert(u:spin() and not u:toggleLock(1))
        assert(u:finish(time,100+stage) and u.phase=='drop')
        assert(not u:updateDrop(1/60) and u.score==0)
        if u.layout.lock then
            assert(u:toggleLock(1) and u:toggleLock(last) and not u:toggleLock(2))
        else
            assert(not u:toggleLock(1))
        end
        settle(u,0,time,'ready')
        if u.layout.lock then
            assert(u.locked[1] and u.locked[last])
            assert(u:toggleLock(last) and u:toggleLock(2) and not u:toggleLock(last))
        else
            assert(not u:toggleLock(last))
        end
        local before=u.score
        u.target,u.rng=before+1,six
        assert(u:spin() and u:finish(0,200+stage) and u.phase=='drop')
        assert(u.symbols[last]==6 and u.score==before)
        for i=1,2 do assert(u.symbols[i]==(u.layout.lock and 1 or 6)) end
        settle(u,before,0,stage==6 and 'won' or 'reward')
        earned=earned+u.score
        assert(u:total()==earned and not u:toggleLock(1))
        if stage<6 then
            assert(u:pick(1))
            if stage==5 then assert(u.phase=='ready' and u.stage==6)
            else assert(u.phase==(stage%2==0 and 'dock' or 'fusion') and u:pick(1)) end
        end
    end
    assert(u.phase=='won' and not u:spin())
end

-- Last-turn failure and last-turn rescue both wait for the final landing.
-- A lock set between turns cannot be changed once the last spin starts.
for _,rescue in ipairs({false,true}) do
    local u=start('lock')
    for t=1,u.maxSpins do
        local before,last=u.score,t==u.maxSpins
        if last then
            assert(u:toggleLock(1))
            if rescue then u.target=before+1 end
        end
        assert(u:spin() and u:finish(3.432,t+321))
        if last then
            assert(not u:toggleLock(1) and not u:toggleLock(2) and u.locked[1])
            assert(not u:edit(2,1,'remove') and not u:spin())
        end
        settle(u,before,3.432,last and (rescue and 'reward' or 'lost') or t==2 and 'reward' or 'ready')
        if t==2 then assert(u.mid and u:pick(1) and u.phase=='ready') end
    end
    assert(not u:toggleLock(1) and not u:spin())
end
print('OK: immediate release, 4 layouts, lock timing, final shots, one settlement')

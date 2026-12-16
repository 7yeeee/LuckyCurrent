-- Public voyage API only. Pin the draws and check the entire turn, not the
-- simulator's internal collision rules or the order in which balls spawn.
local Run=require('src.voyage')
local function first() return 1 end

-- Fixed paths isolate the scoring effects from the trajectory. The lemon's
-- distinguishing attribute is physical restitution, exercised by the board.
local M=require('src.marbles')
local Board=require('src.pegboard')
local pin={}
for i,p in ipairs(Board.pegs) do pin[p.kind]=i end
for id=1,6 do
    local data={symbol=id,charge=11}
    local d=M.new({data},150,5)
    local b={id=1,data=data}
    M.event(d,'spawn',b,1)
    for _,kind in ipairs({'peg','lit','bumper','peg'}) do M.event(d,'hit',b,pin[kind]) end
    local slot=id==4 and 1 or 3
    local rec=M.event(d,'land',b,slot)
    local boost=({23,20,26,20,24,20})[id]
    local factor=id==4 and 2.5 or id==6 and 5 or 3
    assert(rec.boost==boost and rec.hits==4 and rec.multiplier==factor)
    assert(d.total==math.floor(11*boost*factor/10))
    M.event(d,'land',b,slot)
    assert(d.landed==1 and d.total==rec.points)
end
assert(M.multiplier(4,5)==2.5 and M.multiplier(4,3)==3 and M.multiplier(6,1)==1.5)
local triple=M.make({kind='triple',match=2,score=47,mask={true,true,true}},{2,2,2})
assert(#triple==5 and M.energy(triple)==235)
for _,b in ipairs(triple) do assert(b.charge==47) end

local function start(core)
    local u=Run.new(first,first,true,3)
    assert(u:setCore(core) and u:choose(1) and u.phase=='ready')
    u.target=1e8
    return u
end

local extra={miss=0,pair=1,triple=2}
local function checkBatch(u)
    assert(u.phase=='drop')
    local width,height=u.layout.cols,u.layout.rows
    local n=width*height
    for y=1,height do
        for x=1,width do
            local strip,stop=u.strips[x],u.stops[x]
            local index=(stop-1+(height==3 and 2-y or 0))%#strip+1
            local ball=u.batch[(y-1)*width+x]
            assert(not ball.bonus and ball.col==x and ball.row==y and ball.symbol==strip[index])
            assert(ball.alias==u.fusion[ball.symbol])
        end
    end
    for i,line in ipairs(u.result.lines or {u.result}) do
        local charge=line.score*(u.result.doubled and u.result.doubled[line.row] and 2 or 1)
        for j=1,extra[line.kind] do
            n=n+1
            local b=u.batch[n]
            assert(b.bonus and b.line==i and b.charge==charge)
            assert(b.symbol==line.match or b.alias==line.match)
        end
    end
    assert(n==#u.batch and not u:spin())
end

local function spin(u,draws,time,seed)
    local before,n=u.score,0
    u.rng=function(size)
        n=n+1
        assert(draws[n] and draws[n]<=size,'extra or invalid draw')
        return draws[n]
    end
    assert(u.phase=='ready' and u:spin() and not u:spin())
    assert(u:finish(time or 0,seed or 1) and not u:finish() and n==#draws and u.score==before)
    checkBatch(u)
end

local function drop(u,time,seed,phase)
    local score,n,energy=u.score,#u.batch,u.result.score
    checkBatch(u)
    assert(#u.batch==n and u.result.score==energy and u.score==score)
    assert(u.phase=='drop' and not u:spin() and not u:edit(1,1,'remove'))
    assert(u.drop.sim.seed==seed and u.drop.sim.startTime==time)
    local frames,previous=0,0
    while true do
        frames=frames+1
        assert(frames<=3600,'drop did not settle within 60 seconds')
        local done=u:updateDrop(1/60)
        local landed=u.drop.landed
        -- A fork device can add children after the first collision.
        assert(#u.batch==n+(u.drop.triggers.fork or 0))
        assert(landed>=previous and landed<=#u.batch)
        previous=landed
        if done then break end
        assert(u.phase=='drop' and u.score==score)
    end
    assert(u.phase==phase and u.drop.landed==#u.batch)
    local total=u.drop.total
    assert(u.score==score+total)
    assert(not u:updateDrop(1/60) and u.score==score+total and u.phase==phase)
    return total,frames
end

-- Adding a second star to the second reel changes a future batch.
local function replay()
    local u=start('standard')
    spin(u,{5,2,3},0,332)
    assert(#u.batch==3 and u.batch[2].symbol==2 and M.energy(u.batch)==12)
    drop(u,0,332,'ready')
    assert(u:edit(2,4,'add',5))
    spin(u,{5,5,3},0,88665)
    assert(#u.batch==4 and u.batch[4].symbol==5 and M.energy(u.batch)==80)
    return drop(u,0,88665,'reward')
end
local sum,frames=replay()
local sameSum,sameFrames=replay()
assert(sum==sameSum and frames==sameFrames)

-- Four originals and two rewards per triple. All receive double energy.
local quad=start('quad')
spin(quad,{6,6,6,6},3,123)
assert(quad.result.score==328 and #quad.batch==8 and M.energy(quad.batch)==8*164)
drop(quad,3,123,'ready')

-- Get the wild mask via an actual reward. Only the rewards adopt the wild match.
local wild=start('standard')
wild.target=1
spin(wild,{6,6,6},1,321)
drop(wild,1,321,'reward')
assert(wild.offers[2]=='mask' and wild:pick(2))
assert(wild.phase=='fusion' and wild:pick(3))
wild.target=1e8
spin(wild,{5,6,6},0,567)
assert(#wild.batch==5 and wild.batch[1].symbol==5)
for i=2,5 do assert(wild.batch[i].symbol==6) end
drop(wild,0,567,'ready')

-- Locked columns cannot be edited even between turns.
local lock=start('lock')
spin(lock,{1,2,3},0.16,42)
assert(lock:toggleLock(1) and lock:toggleLock(3) and not lock:toggleLock(2))
local held=lock.symbols[1]
drop(lock,0.16,42,'ready')
assert(not lock:edit(1,1,'remove'))
spin(lock,{6},0.16,43)
assert(lock.symbols[1]==held and lock.symbols[2]==6 and lock.symbols[3]==3)
assert(lock:toggleLock(1) and lock:toggleLock(3))
drop(lock,0.16,43,'reward')
assert(lock.mid and lock:pick(1) and lock.phase=='ready')

-- Reaching the turn limit cannot discard the last batch.
local last=start('grid')
for i=1,last.maxSpins do
    spin(last,{1,2,3},3.92,i)
    if i==last.maxSpins then
        drop(last,3.92,i,'lost')
    else
        drop(last,3.92,i,i==2 and 'reward' or 'ready')
        if i==2 then assert(last.mid and last:pick(1) and last.phase=='ready') end
    end
end
assert(not last:spin() and not last:edit(1,1,'remove'))
last:reset()
assert(last.phase=='outfit' and last.score==0 and last.spins==0)
assert(last:setCore('standard') and last:choose(1))
spin(last,{1,2,3})

-- Each starting core stays installed through all rewards and both docks.
for _,core in ipairs({'quad','grid','lock'}) do
    local u=start(core)
    local earned=0
    for stage=1,6 do
        assert(u.stage==stage and u.score==0 and u:total()==earned)
        u.target=1
        local row={}
        for i=1,#u.symbols do row[i]=6 end
        spin(u,row,0,stage*513)
        assert(u.core==core)
        earned=earned+drop(u,0,stage*513,stage==6 and 'won' or 'reward')
        assert(u.history[stage]==u.score and u:total()==earned)
        if stage<6 then
            assert(u:pick(1))
            if stage==5 then assert(u.phase=='ready' and u.stage==6)
            else assert(u.phase==(stage%2==0 and 'dock' or 'fusion') and u:pick(1)) end
        end
    end
    assert(u.phase=='won' and not u:spin() and #u.history==6)
end
print('OK: marble energy, 4 core layouts, seed replay, lock, final shot, loss and victory')

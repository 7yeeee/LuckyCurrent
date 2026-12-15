local Run=require('src.voyage')
local R=require('src.relics')
local Strips=require('src.strips')
local Reels=require('src.reels')
local silent={play=function() end}

local function turn(game,ids,reels)
    local i=0
    game.rng=function(n)
        i=i+1
        assert(n==#game.strips[i] and ids[i]>=1 and ids[i]<=n)
        return ids[i]
    end
    local target=assert(game:spin())
    assert(not game:spin() and not game:edit(1,1,'remove'))
    if reels then
        reels:start(target,game.locked,game.move.stops)
        assert(reels:update(3,silent))
    end
    assert(game:finish() and not game:finish() and i==#ids)
    for j,id in ipairs(game.symbols) do
        local stop=game.stops[j]
        assert(game.strips[j][stop]==id)
        if reels then assert(reels.list[j].pos==stop) end
    end
end

local function fresh()
    local u=Run.new(nil,function() return 1 end)
    assert(not u:edit(1,1,'add',6) and u:choose(2))
    u.modules={'magnet','gearbox'}
    u:enter(1)
    assert(u.maxEdits==5 and u.edits==5 and u.used==0)
    return u
end

local function reject(u,col,slot,op,id)
    local left,used=u.edits,u.used
    local strip=table.concat(u.strips[1])
    local preview,reason=u:previewEdit(col,slot,op,id)
    assert(not preview and type(reason)=='string' and #reason>0)
    assert(not u:edit(col,slot,op,id))
    assert(left==u.edits and used==u.used and strip==table.concat(u.strips[1]))
end

local function limits()
    local u=fresh()
    reject(u,0,1,'remove')
    reject(u,4,1,'add',3)
    reject(u,1,7,'remove')
    reject(u,1,1,'add',7)
    reject(u,1,1,'bad')
    local original=table.concat(Strips[1])
    local preview=assert(u:previewEdit(1,1,'remove'))
    assert(preview.stop==1 and preview.strip[1]==Strips[1][2])
    assert(table.concat(u.strips[1])==original and u.edits==5)
    -- Removing the active symbol reveals the next physical symbol.
    for _=1,3 do assert(u:edit(1,1,'remove')) end
    assert(#u.strips[1]==3 and u.stops[1]==1 and u.symbols[1]==Strips[1][4])
    reject(u,1,1,'remove')
    u.target=1e8
    turn(u,{3,1,2},Reels.new(u.symbols,u.core,u.strips,u.stops))
    local score,spins=u.score,u.spins
    local receipt=table.concat(u.result.symbols)
    assert(u:edit(1,1,'add',6))
    assert(u.stops[1]==4 and u.symbols[1]==Strips[1][6])
    assert(u:edit(1,4,'remove'))
    assert(u.stops[1]==1 and u.symbols[1]==Strips[1][4])
    assert(u.score==score and u.spins==spins and u.edits==0 and u.used==5)
    assert(table.concat(u.result.symbols)==receipt and u.result.score==score)
    reject(u,1,1,'add',2)
    u:enter(2)
    assert(u.edits==5 and u.used==0 and #u.strips[1]==3)
    for _=1,5 do assert(u:edit(1,1,'add',6)) end
    u:enter(3)
    for _=1,4 do assert(u:edit(1,1,'add',6)) end
    assert(#u.strips[1]==12 and u.edits==1)
    reject(u,1,1,'add',5)
    u.target=1e8
    turn(u,{12,6,6},Reels.new(u.symbols,u.core,u.strips,u.stops))
    assert(u.stops[1]==12)
    local other=fresh()
    assert(table.concat(other.strips[1])==original and table.concat(Strips[1])==original)
    u:reset()
    assert(table.concat(u.strips[1])==original and u.stops[1]==1)
end
limits()

-- Each physical stop, including both copies of a symbol, has one outcome.
-- Try every edit location and verify that animation and scores agree.
for slot=1,6 do
    local u=fresh()
    u.items={'mask','cherry','shell','ring','lime'}
    u.modules={'wrench','magnet'}
    u:enter(1)
    local preview=assert(u:previewEdit(1,slot,'add',6))
    assert(u:edit(1,slot,'add',6))
    assert(preview.strip[slot+1]==6 and #preview.strip==7)
    assert(table.concat(preview.strip)==table.concat(u.strips[1]) and u.stops[1]==preview.stop)
    for j=1,6 do assert(u.strips[1][j>slot and j+1 or j]==Strips[1][j]) end
    local reels=Reels.new(u.symbols,u.core,u.strips,u.stops)
    local counts={0,0,0,0,0,0}
    for x=1,7 do for y=1,6 do for z=1,6 do
        u:enter(6)
        u.target=1e8
        turn(u,{x,y,z},reels)
        assert(u.stops[1]==x and u.symbols[2]==y and u.symbols[3]==z)
        local id=u.strips[1][x]
        counts[id]=counts[id]+1
        local expected=R.evaluate({id,y,z},u.plan,1,u.used,u.edits)
        assert(u.score==expected.score and u.score==u.result.score)
    end end end
    for id,n in ipairs(counts) do assert(n==(id==6 and 72 or 36)) end
end

local function testStageEnd()
    local u=Run.new(nil,function() return 1 end)
    assert(not u:spin() and not u:choose(0) and not u:choose(4))
    assert(u:choose(1) and not u:choose(2))
    for i=1,5 do turn(u,{1,2,3}) end
    assert(u.phase=='ready' and u.spins==5 and u.score==20)
    turn(u,{1,1,1})
    assert(u.spins==6 and u.score==67 and u.phase=='reward')
    assert(not u:spin() and not u:edit(1,1,'remove'))
    assert(not u:pick(0) and u:pick(1) and not u:pick(2))
    assert(u.items[1]=='cherry')
    assert(u.stage==2 and u.score==0 and u:total()==67 and u.gear=='sail')
    for i=1,6 do turn(u,{1,2,3}) end
    assert(u.phase=='lost' and not u:edit(1,1,'remove'))
    assert(not u:spin() and not u:pick(1))
end
testStageEnd()

-- A modified six-slot strip can contain duplicates and omit an original
-- symbol. Granting a new spin cannot silently restore the stock reel.
do
    local u=fresh()
    u.target=1e8
    assert(u:edit(1,1,'remove') and u:edit(1,1,'add',6))
    assert(#u.strips[1]==6)
    local counts={0,0,0,0,0,0}
    for stop=1,6 do
        turn(u,{stop,2,3})
        assert(u.stops[1]==stop)
        counts[u.symbols[1]]=counts[u.symbols[1]]+1
    end
    assert(counts[1]==0 and counts[6]==2)
end

-- The chart adds a separate red-seven edit, never another item pick.
local chart=Run.new(nil,function() return 1 end)
chart:choose(2)
chart.items={'cherry','citrus','bell','prism'}
chart.modules={'chart','hourglass'}
chart:enter(5)
assert(chart.maxSpins==7 and chart.plan.redSevens==1)
for i=1,5 do turn(chart,{6,6,6}) end
for _,id in ipairs(chart.offers) do
    assert(R.info[id].kind=='item' and not chart:has(id))
end
assert(chart:pick(1) and chart.stage==6)
for i=1,7 do turn(chart,{1,2,3}) end
assert(chart.spins==7 and chart.phase=='lost' and not chart:pick(1))

-- Seeded independent streams for repeatable full-run tests.
local random=love.math.newRandomGenerator(12704)
local function rng(n) return random:random(n) end
local won,lost=0,0
for trial=1,300 do
    local u=Run.new(rng,rng)
    local index=(trial-1)%3+1
    assert(u:choose(index))
    local actions=0
    while u.phase~='won' and u.phase~='lost' do
        actions=actions+1
        assert(actions<70)
        if u.phase=='reward' or u.phase=='dock' then
            local dock=u.phase=='dock'
            if dock then assert(u.docks[u.stage]==#u.modules+1) end
            local seen,types={},{}
            for _,id in ipairs(u.offers) do
                assert(not seen[id] and not u:has(id) and R.info[id])
                assert(R.info[id].kind==(dock and 'module' or 'item'))
                local category=R.info[id].group
                assert(category and not types[category])
                types[category]=true
                seen[id]=true
            end
            assert(#u.offers==3 and u:pick(rng(3)))
            if u.phase=='ready' then
                local extra=index==2 and (u:has('gearbox') and 2 or 1) or 0
                assert(u.edits==(u:has('magnet') and 3 or 1)+extra and u.used==0)
                assert(u.maxSpins==(u:has('hourglass') and 7 or 6))
            end
        else
            assert(u.phase=='ready')
            if u.edits>0 then
                local i=rng(3)
                local strip=u.strips[i]
                local remove=#strip==12 or (#strip>3 and rng(3)==1)
                local previous=u.edits
                assert(u:edit(i,rng(#strip),remove and 'remove' or 'add',6))
                assert(u.edits==previous-1 and u.used+u.edits==u.maxEdits)
            end
            assert(u:spin() and u:finish())
        end
        local slots=u.stage-(u.phase=='dock' and 0 or 1)
        assert(#u.items==slots and u.score>=0 and u.edits>=0 and u.gear==R.gear[index])
        assert(#u.modules==math.floor((u.stage-1)/2))
    end
    if u.phase=='won' then won=won+1 else lost=lost+1 end
    u:reset()
    assert(not u.gear and u.phase=='outfit' and not u:spin() and #u.items==0 and #u.modules==0)
end
assert(won>0 and lost>0)
print('OK: 1512 physical stops, edit limits, final spin settlement, 300 seeded voyages')

-- Pure Lua. The smoke runner calls the returned function once.
local Run=require('src.voyage')
local Relics=require('src.relics')
local Reels=require('src.reels')

local function first() return 1 end
local function start(core)
    local u=Run.new(first,first,false,3)
    assert(u.phase=='outfit' and u.core=='standard')
    assert(u:setCore(core) and u.phase=='outfit' and u.core==core)
    assert(u:choose(1) and u.phase=='ready' and u.core==core)
    assert(not u:setCore(core=='quad' and 'grid' or 'quad') and u.core==core)
    u.target=1e8
    return u
end

local function same(actual,expected)
    assert(#actual==#expected)
    for i,v in ipairs(expected) do assert(actual[i]==v,'column '..i) end
end

-- Only unlocked reels may consume the random stream.
local function turn(u,draws,expected)
    local sizes={}
    for i=1,#u.symbols do
        if not u.locked[i] then sizes[#sizes+1]=#u.strips[i] end
    end
    local n=0
    u.rng=function(size)
        n=n+1
        assert(size==sizes[n] and draws[n],'unexpected reel draw')
        return draws[n]
    end
    local reels=Reels.new(u.symbols,u.core,u.strips,u.stops)
    local target=assert(u:spin())
    assert(not u:toggleLock(1))
    reels:start(target,u.locked,u.move.stops)
    assert(reels:update(3,{play=function() end}))
    assert(u:finish() and not u:finish() and n==#draws)
    for i,drum in ipairs(reels.list) do
        assert(drum.pos==u.stops[i] and u.strips[i][drum.pos]==u.symbols[i])
    end
    same(u.symbols,expected or draws)
end

local function rows(u)
    local s=u.symbols
    if u.core=='quad' then
        return {{s[1],s[2],s[3]},{s[2],s[3],s[4]}}
    end
    local top,bottom={},{}
    for i=1,3 do
        local strip,stop=u.strips[i],u.stops[i]
        top[i]=strip[stop%#strip+1]
        bottom[i]=strip[(stop-2)%#strip+1]
    end
    return {top,s,bottom}
end

-- Score the physical rows separately, including positional effects,
-- score rounding and the actual per-stage edit counters.
local function checkLines(u)
    local s,result=u.symbols,u.result
    local lines=rows(u)
    assert(#result.lines==#lines)
    local sum=0
    for i,row in ipairs(lines) do
        local want=Relics.evaluate(row,u.plan,u.spins,u.used,u.edits)
        local got=result.lines[i]
        assert(got.score==want.score and got.kind==want.kind)
        same(got.symbols,row)
        same(got.mask,want.mask)
        sum=sum+want.score
    end
    if u.core=='quad' and s[1]==s[2] and s[2]==s[3] and s[3]==s[4] then sum=sum*2 end
    assert(result.score==sum and u.score==u.banked+sum)
end

local function multi(core,width)
    local u=start(core)
    u.items={'mask','cherry','coral','shell','flag'}
    u.modules={'stardust','wrench'}
    -- Cover every stock combination with position-sensitive equipment.
    for k=0,6^width-1 do
        u:enter(6)
        u.target=1e8
        local s={}
        for i=1,width do s[i]=1+math.floor(k/6^(i-1))%6 end
        turn(u,s)
        checkLines(u)
        assert(not u:toggleLock(1))
    end
end

-- Duplicate the first symbol of reel 1. The identical centre symbols
-- at stops 1 and 2 have different neighbours on both sides.
local function duplicates()
    local u=start('grid')
    assert(u:edit(1,1,'add',1))
    local strip=u.strips[1]
    assert(strip[1]==1 and strip[2]==1 and strip[3]~=strip[1])
    turn(u,{1,2,3},{1,2,3})
    checkLines(u)
    local first=u.result
    turn(u,{2,2,3},{1,2,3})
    checkLines(u)
    assert(u.stops[1]==2)
    assert(first.lines[1].symbols[1]~=u.result.lines[1].symbols[1])
    assert(first.lines[3].symbols[1]~=u.result.lines[3].symbols[1])
    u:enter(2)
    u.target=1e8
    assert(u:edit(2,2,'remove'))
    turn(u,{7,5,4},{strip[7],u.strips[2][5],4})
    checkLines(u)
    turn(u,{1,1,4},{strip[1],u.strips[2][1],4})
    checkLines(u)
end

local function lock()
    local u=start('lock')
    assert(not u:toggleLock(1))
    assert(u:edit(1,1,'add',1))
    turn(u,{2,2,3},{1,2,3})
    assert(u.stops[1]==2)
    assert(not u:toggleLock(0) and not u:toggleLock(4))
    assert(u:toggleLock(1) and u:toggleLock(3) and not u:toggleLock(2))
    assert(u.locked[1] and not u.locked[2] and u.locked[3])
    turn(u,{6},{1,6,3})
    assert(u.stops[1]==2)
    assert(u.locked[1] and u.locked[3])
    turn(u,{4},{1,4,3})
    assert(u:toggleLock(3) and not u.locked[3])
    turn(u,{1,2},{1,1,2})
    u.target=u.score+1
    turn(u,{5,6},{1,5,6})
    assert(u.phase=='reward' and not u:toggleLock(1))
    assert(u:pick(1) and u.stage==2 and u.core=='lock')
    assert(not u.locked[1] and not u.locked[2] and not u.locked[3])
    u.target=1e8
    assert(#u.strips[1]==7 and u.edits==1)
    turn(u,{2,4,5},{1,4,5})
    assert(u:toggleLock(1))
    assert(not u:edit(1,1,'remove') and u.edits==1)
    assert(u:toggleLock(1) and u:edit(1,1,'remove'))
    assert(u.stops[1]==1 and #u.strips[1]==6 and not u:toggleLock(1))
    assert(u:toggleLock(2))
    while u.spins<u.maxSpins do turn(u,{1,1},{1,4,1}) end
    assert(u.phase=='lost' and not u:toggleLock(1) and not u:toggleLock(2))
    u:reset()
    assert(u.phase=='outfit' and not u.gear and u.score==0 and not u.locked[2])
    assert(u:setCore('standard') and u:choose(1))
    turn(u,{1,2,3})
    assert(u.core=='standard' and u.score==4 and not u:toggleLock(1))
end

return function()
    local u=start('quad')
    turn(u,{6,6,6,6})
    assert(u.result.score==328)
    u.items={'mask'}
    u:enter(2)
    u.target=1e8
    turn(u,{6,5,6,6})
    assert(u.result.score==164) -- two wild-assisted triples, no physical four
    multi('quad',4)
    multi('grid',3)
    duplicates()
    lock()
    print('OK: 1512 multi-line outcomes, duplicate positions, seam wrapping, locks and reset')
end

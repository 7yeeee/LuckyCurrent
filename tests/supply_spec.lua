-- Test the actual drafts, including exhausted slots, not just
-- the scoring code for hand-authored maps.
local F=require('src.fusion')
local Run=require('src.voyage')
local Auto=require('src.auto_voyage')
local function first() return 1 end
local function shot(u,seed)
    assert(u.phase=='ready' and u:spin() and u:finish(0,seed))
    if u.marble then assert(u:updateDrop(30)) end
end

local all={}
local function inspect(u)
    local seen={}
    for _,card in ipairs(u.offers) do
        local a,b=card.from,card.to
        assert(a~=b and F.colors[a] and F.colors[b] and u.fusion[a]==0)
        local key=a*10+b
        assert(not seen[key])
        seen[key],all[key]=true,true
    end
    assert(#u.offers==3)
end
local state=387601
local function rng(n)
    state=state*48271%2147483647
    return math.floor(state*n/2147483647)+1
end
for trial=1,80 do
    local map=F.new()
    assert(F.limit==2 and F.count(map)==0)
    for round=1,F.limit do
        local cards=F.offers(map,rng)
        inspect({offers=cards,fusion=map})
        local rule=cards[rng(3)]
        assert(F.install(map,rule) and not F.install(map,rule))
        assert(F.has(map,rule.from,rule.from) and F.has(map,rule.from,rule.to))
    end
    assert(F.full(map) and #F.offers(map,rng)==0)
    for i,v in ipairs(map) do
        if v==0 then assert(not F.install(map,{from=i,to=i%6+1})) end
    end
    assert(F.count(map)==2)
end
for a=1,6 do
    for b=1,6 do assert((not not all[a*10+b])==(a~=b)) end
end

-- Half progress can trigger a first-pull reward, but a clear never stacks it.
local function opener(target)
    local u=Run.new(first,first,true)
    assert(u:choose(1))
    u.target=target
    shot(u,207)
    return u
end
local points=opener(1e8).score
local half=opener(points*2)
assert(half.mid and half.phase=='reward' and not half.history[1])
assert(Auto.advance(half,1) and half.spins==1 and half.stage==1)
assert(half.score==points and half.phase=='ready' and half.plan.owned==1)
assert(opener(points*2+1).phase=='ready')
local clear=opener(points)
assert(not clear.mid and clear.phase=='reward' and clear.history[1]==points)
assert(Auto.advance(clear,1) and clear.phase=='fusion' and not clear.mid)

-- Passing a draft carries the remaining budget forward. Re-entering an
-- island or opening a receipt cannot refresh it.
assert(Auto.advance(clear,'skip') and clear.stage==2 and F.count(clear.fusion)==0)
assert(not Auto.advance(clear,'skip'))
clear.target=1e8
shot(clear,302)
shot(clear,303)
assert(clear.phase=='fusion' and clear.mid)
local unchanged=clear.score
assert(Auto.advance(clear,'skip') and not clear.mid and clear.score==unchanged)
assert(clear.stage==2 and clear.spins==2 and not clear.supply and F.count(clear.fusion)==0)
shot(clear,305)
assert(clear.phase=='ready' and F.count(clear.fusion)==0)
clear:enter(5)
clear.target=1
shot(clear,310)
assert(clear:pick(1) and clear.phase=='fusion' and clear:pick(1))
assert(clear.stage==6 and clear.supply=='fusion' and F.count(clear.fusion)==1)
clear.target=1e8
shot(clear,311)
shot(clear,312)
assert(clear.phase=='fusion' and clear:pick(2) and F.full(clear.fusion) and clear.stage==6)

-- Play all six supplies and every separate post-stage choice. Nothing
-- about a mid-stage choice may reset the machine or re-score the volley.
for core=1,3 do
    local u=Run.new(rng,rng,true,3)
    assert(Auto.start(u,1,core) and u.slots==8)
    local displayed={}
    local function fresh()
        for _,id in ipairs(u.offers) do
            assert(not displayed[id],id)
            displayed[id]=true
        end
    end
    for stage=1,6 do
        u.target=1e8
        shot(u,stage)
        assert(u.phase=='ready' and not u.mid)
        Auto.hold(u)
        shot(u,stage+6)
        assert(u.stage==stage and u.mid and u.spins==2 and not u.history[stage])
        assert(u.phase==(stage%2==1 and 'reward' or stage==2 and 'fusion' or 'trial'))
        assert(not u.trial and (stage==2 or not Auto.advance(u,'skip')))
        assert(not u:spin() and not Auto.advance(u,4))
        if u.phase=='fusion' then inspect(u) else fresh() end
        local card=u.offers[3]
        local score,drop,result,plan=u.score,u.drop,u.result,u.plan
        local changes,stops,strips,gilded=u.changes,u.stops,u.strips,u.gilded
        assert(Auto.advance(u,3) and not Auto.advance(u,3))
        assert(not u.mid and not u.supply and u.phase=='ready' and u.spins==2 and u.stage==stage)
        assert(u.score==score and u.drop==drop and u.result==result and u.plan~=plan)
        assert(u.changes==changes and u.stops==stops and u.strips==strips and u.gilded==gilded)
        if u.trial then
            assert(stage==4 or stage==6)
            assert(u.trial==card and u:has(card) and u.seen[card])
            assert(u.plan.owned==#u.items and u.plan.board[card] and not plan.board[card])
            assert(#u.items==(stage==4 and 5 or 8))
        elseif type(card)=='table' then
            assert(u.plan.fusion[card.from]==card.to and plan.fusion[card.from]==0)
        else
            assert(u.plan.board[card] and not plan.board[card])
        end
        shot(u,stage+12)
        assert(u.phase=='ready' and not u.mid and u.spins==3)
        if u.trial then assert(u.drop.sim.rules[u.trial]) end
        u.target=u.score+1
        shot(u,stage+18)
        if stage<6 then
            assert(u.phase=='reward' and not u.mid)
            fresh()
            assert(Auto.advance(u,1))
            if stage==1 or stage%2==0 then
                if stage==1 then inspect(u) else fresh() end
                assert(Auto.advance(u,2))
            end
            assert(u.phase=='ready' and u.stage==stage+1 and not u.trial)
            if stage==4 then assert(not u:has(card) and not u.plan.board[card]) end
        end
    end
    assert(u.phase=='won' and #u.items==8 and #u.modules==2)
    assert(F.count(u.fusion)==2 and u.trial)
    u:reset()
    assert(table.concat(u.fusion)=='000000' and #u.items==0 and not u.mid and not u.trial)
end

local direct=Run.new(first,first,false,3)
assert(Auto.start(direct,1,3) and direct.slots==5)
direct.target=1e8
for i=1,3 do shot(direct,i) end
assert(direct.phase=='ready' and not direct.mid)

local held=Run.new(first,first,true,3)
assert(held:setCore('lock') and held:choose(1))
held.spins,held.symbols,held.fusion[6]=1,{6,4,2},4
assert(Auto.hold(held) and held.locked[1] and held.locked[2])
print('OK: all 30 drafts, halfway or second-pull supply, two-link cap, passes, loans, eight items, snapshot, holds and reset')

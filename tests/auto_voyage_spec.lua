-- Full runs from the starter pick onward. Separate small deterministic
-- random streams keep this suite independent of LÖVE and the visual RNG.
local Run=require('src.voyage')
local Auto=require('src.auto_voyage')
local R=require('src.relics')
local Stock=require('src.strips')
local Cores=require('src.cores')

local function random(seed)
    return function(n)
        seed=seed*48271%2147483647
        return 1+math.floor(seed*n/2147483647)
    end
end

local seen={loadouts={},op={},docks={}}
local function inspect(u)
    assert(#u.strips==u.layout.cols and #u.stops==#u.strips)
    for i,strip in ipairs(u.strips) do
        assert(#strip>=3 and #strip<=12)
        for _,id in ipairs(strip) do assert(id>=1 and id<=6 and id%1==0) end
        assert(strip[u.stops[i]]==u.symbols[i])
    end
end

-- Observe real edits so an edit followed by its inverse cannot hide a
-- failed change. Old columns must survive island transitions.
local function traceEdits(u)
    local expected={}
    for i,row in ipairs(Stock) do expected[i]={unpack(row)} end
    local edit=u.edit
    function u:edit(i,slot,op,symbol)
        local strip=expected[i]
        assert(table.concat(strip)==table.concat(self.strips[i]))
        local left=self.edits
        local ok,reason=edit(self,i,slot,op,symbol)
        if ok then
            if op=='add' then table.insert(strip,slot+1,symbol)
            elseif op=='replace' then
                assert(#strip==12 and slot~=self.stops[i] and strip[slot]~=symbol)
                strip[slot]=symbol
            else assert(op=='remove'); table.remove(strip,slot) end
            seen.op[op]=true
            assert(self.edits==left-1)
            inspect(self)
        else
            assert(self.edits==left)
        end
        assert(table.concat(strip)==table.concat(self.strips[i]))
        return ok,reason
    end
    return expected
end

local function pull(u,seed)
    local before,spins=u.score,u.spins
    assert(u.phase=='ready' and u:spin() and not u:spin())
    assert(u.spins==spins+1 and u.phase=='spin')
    assert(u:finish(seed/60,seed))
    inspect(u)
    if u.marble then
        assert(u.phase=='drop' and not u:spin() and u.score==before)
        assert(u:updateDrop(25))
        assert(u.drop.launched==#u.batch and u.drop.landed==#u.batch)
        assert(u.score==before+u.drop.total)
    else
        assert(u.score==before+u.result.score)
    end
    local phase,score=u.phase,u.score
    assert(not u:finish(0,1) and not u:updateDrop(25))
    assert(u.phase==phase and u.score==score)
end

-- A missing or invalid selection must not spend a draw or install a core.
local function unexpected() error('invalid choice consumed RNG') end
local invalid={0,4,-1,1.5,'2',false,{}}
do
    local u=Run.new(unexpected,unexpected,true,3)
    assert(Auto.start(u)==false and not Auto.start(u,1) and not Auto.start(u,nil,1))
    for _,index in ipairs(invalid) do
        assert(Auto.start(u,index,1)==false and Auto.start(u,1,index)==false)
    end
    assert(u.phase=='outfit' and not u.gear and not u.selected and u.core=='standard')
    assert(not u.favorite and not u.changes and u.used==0)
end

-- Sweep the entire third-card pool with and without owned board items.
-- A group accidentally replacing the previous one would miss some IDs.
local function checkBoardOffers(owned)
    local u=Run.new(unexpected,unexpected,true)
    u.items=owned
    local seen={}
    for i=1,#R.board-#owned do
        u.lootRng=function(n) return math.min(i,n) end
        u:offersForStage('item')
        local a,b,id=unpack(u.offers)
        assert(R.info[a].kind=='item' and R.info[b].kind=='item')
        assert(R.info[a].group~=R.info[b].group)
        assert(R.info[id].kind=='board' and not u:has(id) and not seen[id])
        seen[id]=true
    end
    for _,id in ipairs(R.board) do assert(seen[id] or u:has(id)) end
end
checkBoardOffers({})
checkBoardOffers({R.board[1],R.board[#R.board]})

local function waiting(u,phase,count)
    local offers,gear,core,changes=u.offers,u.gear,u.core,u.changes
    local items,modules=#u.items,#u.modules
    local stage,score=u.stage,u.score
    assert(u.phase==phase and #offers==count and not u:spin())
    local rng=u.lootRng
    u.lootRng=unexpected
    assert(Auto.advance(u)==false and Auto.advance(u,count+1)==false)
    for _,bad in ipairs(invalid) do assert(Auto.advance(u,bad)==false) end
    assert(not Auto.start(u,2,2))
    u.lootRng=rng
    assert(u.phase==phase and u.stage==stage and u.score==score and u.offers==offers)
    assert(u.gear==gear and u.core==core and #u.items==items and #u.modules==modules)
    assert(u.changes==changes)
end

for _,marble in ipairs({false,true}) do
    for trial=1,48 do
        local u=Run.new(random(733*trial+1),random(7919*trial+13),marble,3)
        local expected=traceEdits(u)
        local first=(trial-1)%#R.gear+1
        assert(u:dealStarters(function(n) return n==#R.gear and first or 1 end))
        local coreIndex=math.floor((trial-1)/#R.gear)%3+1
        assert(Auto.start(u,1,coreIndex) and not Auto.start(u,2,coreIndex))
        assert(u.core==Cores.order[coreIndex])
        assert(u.gear==R.gear[first] and u.plan.starter==R.info[u.gear])
        assert(u.used==(u.gear=='helm' and 2 or u.gear=='parrot' and 1+#u.strips or 1))
        local core,gear,favorite=u.core,u.gear,u.favorite
        assert(favorite>=1 and favorite<=6)
        assert(core=='quad' or core=='grid' or core=='lock')
        assert(R.info[gear].kind=='starter')
        seen.loadouts[gear..':'..core]=true
        local total=0
        for stage=1,6 do
            assert(u.stage==stage and u.phase=='ready' and not u.spinning and not u.offers)
            assert(u.spins==0 and u.score==0 and u.gear==gear and not next(u.locked))
            assert(u.edits==0 and u.used==u.maxEdits and u.used>=1)
            assert(u.favorite==favorite and #u.changes==u.used)
            for _,change in ipairs(u.changes) do
                assert(u.strips[change.column])
                if change.source=='chart' then assert(u:has('chart') and change.amount==1 and change.symbol==6)
                elseif change.source then
                    assert(u:has(change.source) and (change.source=='spyglass' or change.amount==1))
                elseif change.amount==1 then assert(change.symbol==favorite)
                else assert(change.amount==-1 and change.symbol~=favorite) end
            end
            assert(#u.items==stage-1 and #u.modules==math.floor((stage-1)/2))
            local owned={}
            for _,id in ipairs(u.items) do
                local kind=R.info[id].kind
                assert(not owned[id] and (kind=='item' or (marble and kind=='board')))
                owned[id]=true
            end
            for _,id in ipairs(u.modules) do
                assert(not owned[id] and R.info[id].kind=='module')
                owned[id]=true
            end
            assert(u.core==core and not u:setCore(Cores.order[coreIndex%3+1]))
            inspect(u)
            for i,strip in ipairs(u.strips) do
                assert(table.concat(strip)==table.concat(expected[i]))
            end
            u.target=1
            pull(u,trial*6+stage)
            assert(u.history[stage]==u.score)
            total=total+u.score
            assert(u:total()==total)
            if stage<6 then
                waiting(u,'reward',3)
                local index=(stage+trial)%3+1
                local choice=u.offers[index]
                local changes,result=u.changes,u.result
                assert(Auto.advance(u,index)==true)
                assert(choice==u.items[stage] and #u.items==stage)
                local board=marble and index==3
                assert(R.info[choice].kind==(board and 'board' or 'item'))
                if stage==2 or stage==4 then
                    waiting(u,'dock',3)
                    assert(u.stage==stage and #u.modules==stage/2-1)
                    assert(u.result==result and u.changes==changes and u.score==u.history[stage])
                    local slot=stage==2 and (trial-1)%3+1 or coreIndex
                    local module=u.offers[slot]
                    assert(R.info[module].kind=='module' and not u:has(module))
                    assert(Auto.advance(u,slot) and u.modules[stage/2]==module)
                    seen.docks[stage..':'..slot]=true
                elseif marble and stage<5 then
                    waiting(u,'fusion',3)
                    assert(u.stage==stage and u.result==result and u.changes==changes)
                    assert(u.score==u.history[stage])
                    local choice=index%3+1
                    local rule=u.offers[choice]
                    assert(u.fusion[rule.from]==0 and rule.from~=rule.to)
                    assert(Auto.advance(u,choice) and u.fusion[rule.from]==rule.to)
                end
                assert(u.phase=='ready' and not u.offers and not Auto.advance(u,index))
                assert(u.core==core and u.layout==Cores.layouts[core])
                assert(u.changes~=changes and #u.items==stage and u.items[stage]==choice)
                if u:has('chart') then assert(u.changes[#u.changes].source=='chart') end
                assert(u:total()==total and u.stage==stage+1)
            end
        end
        assert(not Auto.advance(u) and u.phase=='won' and not u:spin() and #u.history==6)
        u:reset()
        assert(u.phase=='outfit' and #u.items==0 and #u.modules==0 and not u.gear)
        assert(not next(u.locked) and u:total()==0)
        for i,row in ipairs(u.strips) do assert(table.concat(row)==table.concat(Stock[i])) end
    end
end
for _,id in ipairs(R.gear) do
    for i=1,3 do assert(seen.loadouts[id..':'..Cores.order[i]]) end
end
for i=1,3 do assert(seen.docks['2:'..i] and seen.docks['4:'..i]) end
assert(seen.op.add and seen.op.remove)

-- Hold the exact pair for the next roll. A row with no pair clears stale
-- locks, and an ordinary core cannot hold a pair.
local function fixed(core,row)
    local n=0
    local u=Run.new(function() n=n+1; return assert(row[n]) end,random(71),false,3)
    assert(u:setCore(core) and u:choose(1))
    u.target=1e8
    pull(u,1)
    return u
end
local lock=fixed('lock',{4,1,4,5})
Auto.hold(lock)
assert(lock.locked[1] and not lock.locked[2] and lock.locked[3])
pull(lock,2)
assert(lock.symbols[1]==4 and lock.symbols[2]==5 and lock.symbols[3]==4)
local miss=fixed('lock',{4,1,3})
miss.locked[2]=true
Auto.hold(miss)
assert(not next(miss.locked))
local plain=fixed('grid',{4,1,4})
Auto.hold(plain)
assert(not next(plain.locked))

for _,marble in ipairs({false,true}) do
    local u=Run.new(random(307),random(563),marble,3)
    assert(Auto.start(u,2,3))
    u.target=1e8
    for i=1,u.maxSpins do
        pull(u,i)
        if i==2 and marble then
            assert(u.phase=='reward' and u.mid and Auto.advance(u,2))
        end
        if i<u.maxSpins then
            Auto.hold(u)
            assert(u.phase=='ready')
        end
    end
    assert(not Auto.advance(u) and u.phase=='lost' and not u:spin() and #u.history==0 and #u.items==(marble and 1 or 0))
end
print('OK: 96 voyages, all starter/core combinations, manual items, fusion and docks, edit persistence, pair holds and terminal states')

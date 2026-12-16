local R=require('src.relics')
local Chance=require('src.chance')
local Run=require('src.voyage')
local Auto=require('src.auto_voyage')
local function first() return 1 end

-- Resolve an overfilled test loadout in both orders to exercise every roll.
local items,modules={unpack(R.list,37,48)},{'jester','roulette','token','cometgear','sundial','cannon'}
local function reverse(t)
    local out={}
    for i=#t,1,-1 do out[#out+1]=t[i] end
    return out
end
local function entries(res)
    local map={}
    for _,e in ipairs(res.entries) do
        assert(not map[e.id] and res.active[e.id])
        map[e.id]=e
    end
    return map
end
local plan=R.build('dicecup',items,modules)
local other=R.build('dicecup',reverse(items),reverse(modules))
local rolls,seen={},{}
for seed=1,240 do
    plan.seed,other.seed=seed,seed
    local rows={{3,3,3},{1,6,5},{2,2,4},{5,4,6}}
    local luckySpins=0
    for spin=1,3 do
        local common,cannons=nil,0
        for i,row in ipairs(rows) do
            local a=R.evaluate(row,plan,spin,1,0,i,#rows)
            local b=R.evaluate(row,other,spin,1,0,i,#rows)
            local x,y=entries(a),entries(b)
            assert(a.score==b.score and a.score==math.floor((a.base+a.bonus)*a.factor))
            assert(#a.entries==#b.entries and R.notice(a))
            for id,e in pairs(x) do
                assert(e.note and y[id].value==e.value and y[id].op==e.op and y[id].note==e.note,id)
                seen[id]=true
            end
            assert(x.dicecup.value>=2 and x.dicecup.value<=7)
            assert(x.roulette.value>=#items and x.roulette.value<=#items*4)
            rolls[x.dicecup.value]=(rolls[x.dicecup.value] or 0)+1
            local copy=false
            for _,id in ipairs(items) do
                if x[id] and x[id].value==x.jester.value and x[id].op==x.jester.op and
                    x.jester.note=='复刻'..R.info[id].name then copy=true end
            end
            assert(copy)
            if x.cannon then cannons=cannons+1 end
            if i==1 then
                common=x
                if x.sundial then luckySpins=luckySpins+1 end
            else
                assert(x.token.op==common.token.op and x.token.value==common.token.value)
                for _,id in ipairs({'sundial','cometgear'}) do assert((x[id]~=nil)==(common[id]~=nil)) end
            end
        end
        assert(cannons==(spin==1 and 1 or 0))
    end
    assert(luckySpins==1)
end
for _,ids in ipairs({items,modules}) do for _,id in ipairs(ids) do assert(seen[id],id) end end
for v=2,7 do assert(rolls[v]>360 and rolls[v]<600) end
local masked=R.evaluate({1,5,6},R.build(nil,{'mask'},{'jester'}),1)
assert(masked.active.mask and not masked.active.jester)
local sextant=R.build('sextant')
for spin=1,6 do
    local total,note=0
    for id=1,6 do
        local a=R.evaluate({id,id,id},sextant,spin,0,0,id,6)
        assert(a.targetNote and (not note or note==a.targetNote))
        total,note=total+a.bonus,a.targetNote
    end
    assert(total==30)
end

-- Track the actual tile changes and the real stops consumed by the cores.
for _,id in ipairs({'windmill','shuffler','horseshoe'}) do
    local hits=0
    for seed=1,240 do
        local draws=id=='horseshoe' and {1,1,3} or {1,2,3}
        local i=0
        local u=Run.new(function() i=i+1 return draws[i] end,first)
        assert(u:choose(1))
        u.seed,u.modules=seed,{id}
        u:enter(3)
        u:spin()
        assert(u:finish())
        for _,e in ipairs(u.result.redirects) do
            assert(e.id==id and u.result.active[id] and R.notice(u.result))
            assert(u.strips[e.column][u.stops[e.column]]==e.symbol and u.symbols[e.column]==e.symbol)
            assert(u.result.kind==(id=='horseshoe' and 'triple' or 'pair'))
            hits=hits+1
        end
        u.locked={true,true,true}
        assert(#Chance.redirect(u,draws,{1,2,3})==0)
        u.locked,u.strips={},{{1,1,1},{2,2,2},{3,3,3}}
        assert(#Chance.redirect(u,draws,{1,2,3})==0)
    end
    assert(hits>30 and hits<165,id)
end

-- In particular, the parrot should never monopolize all free cells and
-- silently cancel a later barrel, stamp or chart at the 12-cell ceiling.
for _,id in ipairs({'barrel','stamp','chart','spyglass'}) do
    local u=Run.new(first,first,false,3)
    u.starters[1]='parrot'
    assert(Auto.start(u,1,1) and u.autoNote:find('鹦鹉'))
    u.modules={'gearbox',id}
    u:enter(6)
    for i=1,4 do
        u.strips[i]={1,2,3,4,5,6,1,2,3,4,5,6}
        u.stops[i],u.symbols[i]=i,i
    end
    u.edits,u.maxEdits,u.changes=0,0,{}
    Chance.prepare(u)
    local counts={}
    for _,e in ipairs(u.changes) do
        counts[e.source]=(counts[e.source] or 0)+1
        if e.source=='spyglass' then assert(e.symbol~=u.favorite)
        else assert(e.replaced and e.symbol~=e.replaced and u.symbols[e.column]==e.column) end
    end
    assert(counts.parrot==8 and counts[id]==(id=='chart' and 1 or 2))
    assert(u.used==#u.changes and u.edits==0)
    local symbol=u.changes[1].symbol
    assert(R.evaluate({symbol,symbol,symbol},u.plan,1).bonus==36)
end

-- A skipped card also leaves the available pool for that run.
local offered={}
for seed=1,36 do
    local state=seed*1987
    local function draw(n)
        state=state*48271%2147483647
        return 1+math.floor(state*n/2147483647)
    end
    local u=Run.new(draw,draw,seed%2==1,3)
    assert(u:dealStarters() and not u:dealStarters())
    local visited={}
    local function fresh(ids)
        assert(#ids==3)
        for _,id in ipairs(ids) do
            assert(not visited[id],id)
            visited[id],offered[id]=true,true
        end
    end
    fresh(u.starters)
    assert(Auto.start(u,draw(3),draw(3)))
    for stage=1,6 do
        u.target=1
        assert(u:spin() and u:finish(0,seed*10+stage))
        if u.marble then assert(u:updateDrop(50)) end
        if stage<6 then
            assert(u.phase=='reward')
            fresh(u.offers)
            assert(Auto.advance(u,draw(3)))
            if u.phase=='dock' then
                fresh(u.offers)
                assert(Auto.advance(u,draw(3)))
            elseif u.marble and stage<5 then
                assert(u.phase=='fusion' and Auto.advance(u,draw(3)))
            end
        end
    end
    assert(u.phase=='won' and #u.items==5 and #u.modules==2)
end
for _,id in ipairs(R.gear) do assert(offered[id]) end
print('OK: seeded rolls, shared targets, order, copies, physical redirects, full drums and non-repeating offers')


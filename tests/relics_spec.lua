-- From the project root: lua tests/relics_spec.lua
local R = require('src.relics')
local function width(text)
    local n = 0
    for i = 1, #text do
        local byte = text:byte(i)
        if byte < 128 then n = n + 1 elseif byte >= 192 then n = n + 2 end
    end
    return n
end

-- Each item has exactly one family. Modules and the starter are separate slots.
local families = {
    {'cherry','citrus','bell','prism','seven','lemon'},
    {'mask','scrap','anchor','mirror','crown','rainbow'},
    {'ruby','lime','cone','pie','juice','cookie'},
    {'nebula','comet','tiara','ring','twin','jackpot'},
    {'buoy','flag','crab','shell','coral','fish'},
    {'joystick','ticket','soda','headset','cartridge','ufo'},
    {'compass','engine','clock','battery','moon','dice'},
    {'hourglass','magnet','stardust','gloves','wrench','chart'},
    {'gearbox','lens','coil','forge','pearl','chest'},
    {'portal','pump','gild','tide','arc','relay'},
    {'split','spring','flare','frost','lantern','rainbowrail'},
    {'luckycat','scratch','bunny','gumball','wheel','jackbox'},
    {'pepper','bubble','mint','puzzle','rocket','kaleido'},
    {'barrel','spyglass','windmill','shuffler','stamp','horseshoe'},
    {'cannon','sundial','cometgear','jester','token','roulette'},
    {'potluck','bullseye','firefly','meteor','clover','pinata'},
    {'glider','lifering','balloon','compassrose','sonar','beacon'},
    {'fork','nova','mirrorboard'},
    {'palette','waxseal','film','macaron','sunmoon','chain'},
    {'solo','coupler','safety','boost','duet','pilot'},
    {'amber','windchime','paddle','sluice','mooring','net'}
}
assert(#R.gear == 6 and #R.list == 54 and #R.modules == 36 and #R.groups == #families and #R.board == 33)
local seen = {}
local function checkPool(pool,kind)
    for _,id in ipairs(pool) do
        assert(not seen[id],id)
        seen[id] = true
        local card = assert(R.info[id],id)
        assert(card.id == id and card.kind == kind,id)
        assert(width(card.name) <= 10 and #card.lines == 2,id)
        for _,line in ipairs(card.lines) do assert(width(line) <= 20,line) end
        assert(#card.color == 6 and tonumber(card.color,16),id)
        assert((card.group == nil) == (kind == 'starter'),id)
    end
end
checkPool(R.gear,'starter')
checkPool(R.list,'item')
checkPool(R.board,'board')
checkPool(R.modules,'module')
for id in pairs(R.info) do assert(seen[id],id) end
for i,ids in ipairs(families) do
    local group = R.groups[i]
    local kind=(i<=6 or i==12 or i==13 or i==19) and 'item' or (i==10 or i==11 or (i>=16 and i<=18) or i==21) and 'board' or 'module'
    assert(group.kind==kind and #group.ids==#ids)
    local members = {}
    for _,id in ipairs(group.ids) do members[id] = true end
    for _,id in ipairs(ids) do assert(members[id] and R.info[id].group == i,id) end
end

local defaults = R.build()
assert(defaults.spins == 6 and defaults.edits == 1 and defaults.redSevens == 0)
assert(defaults.distinct == 0 and defaults.starterBoost == 1)
assert(not pcall(R.build,'mask',{},{}))
assert(not pcall(R.build,'helm',{'magnet'},{}))
assert(not pcall(R.build,'sail',{}, {'cherry'}))
assert(not pcall(R.build,nil,{'mask','mask'},{}))
assert(not pcall(R.build,nil,{}, {'hourglass','hourglass'}))
assert(not pcall(R.build,nil,{'unknown'},{}))

local triples = {35, 40, 45, 50, 55, 70}
for i, v in ipairs(triples) do assert(R.triples[i] == v) end
assert(R.pair == 14 and R.miss == 4)

-- Independent brute-force reference, replacing each wild star separately.
local function expected(row, wild)
    local best, match = 0, nil
    local function test(a,b,c)
        local id, base = nil, 4
        if a == b and b == c then id, base = a, triples[a]
        elseif a == b or a == c then id, base = a, 14
        elseif b == c then id, base = b, 14 end
        if base > best or (base == best and id and id > match) then
            best, match = base, id
        end
    end
    local function options(v)
        if wild and v == 5 then return {1,2,3,4,5,6} end
        return {v}
    end
    for _, a in ipairs(options(row[1])) do
        for _, b in ipairs(options(row[2])) do
            for _, c in ipairs(options(row[3])) do test(a,b,c) end
        end
    end
    return best, match
end

-- Independent item ledger: all counts and positional tests refer to the
-- physical row. Only the hand category uses the wildcard substitution.
local function itemLedger(row,wild,base)
    local a,b,c = row[1],row[2],row[3]
    local function count(id)
        return (a==id and 1 or 0) + (b==id and 1 or 0) + (c==id and 1 or 0)
    end
    local cherries,lemons,bells = count(1),count(2),count(3)
    local diamonds,stars,sevens = count(4),count(5),count(6)
    local fruit = cherries+lemons
    local add = {
        cherry=8*cherries, citrus=4*fruit, bell=7*bells, seven=9*sevens,
        lemon=lemons>0 and 6*fruit, scrap=base==4 and 12, anchor=base==14 and 9,
        mirror=a==c and 13, ruby=5*(cherries+sevens), lime=9*lemons,
        cone=cherries>0 and lemons>0 and 24, cookie=b<=2 and 14,
        nebula=9*stars, comet=stars>0 and diamonds>0 and 24,
        ring=8*diamonds, twin=bells>=2 and 32,
        buoy=(a==3 or a==4) and 14, flag=c>=5 and 14,
        crab=(a==b or b==c) and 12, shell=(a==3 and 12 or 0)+(c==3 and 12 or 0),
        fish=(a<=2 or a==5) and 9,
        ticket=b==6 and 24, soda=bells>0 and fruit*12,
        cartridge=sevens+stars>=2 and 25, ufo=fruit==0 and 14,
    }
    local multiply = {
        prism=diamonds>0 and 1.5, crown=base>14 and 1.5, rainbow=base==4 and 2.5,
        pie=cherries>=2 and 2, juice=fruit>0 and 1.25, tiara=diamonds>=2 and 2,
        jackpot=sevens>0 and 1.5, coral=(b==4 or b==6) and 1.5,
        joystick=a==b and 2, headset=a<=2 and c<=2 and 2,
    }
    local countOn,best = 0,0
    for _,n in pairs(add) do
        if n and n>0 then countOn,best = countOn+1,math.max(best,n) end
    end
    for _,n in pairs(multiply) do if n then countOn = countOn+1 end end
    local mask = wild and stars>0
    if mask then countOn = countOn+1 end
    return add,multiply,mask,countOn,best
end

-- Compare by id, since receipt order can follow equipment order.
local triggered = {}
local function verifyReceipt(result,add,multiply,mask)
    local seen,bonus,factor = {},0,1
    for _,entry in ipairs(result.entries) do
        local id = entry.id
        assert(not seen[id] and result.active[id] == true,id)
        seen[id],triggered[id] = true,true
        if entry.op == 'wild' then
            assert(id == 'mask' and mask and entry.value == 5)
        elseif entry.op == 'add' then
            assert(entry.value == add[id] and entry.value > 0,id)
            bonus = bonus + entry.value
        else
            assert(entry.op == 'factor' and entry.value == multiply[id],id)
            factor = factor * entry.value
        end
    end
    for id in pairs(result.active) do assert(seen[id],id) end
    for id in pairs(R.info) do
        local expectedOn = (add[id] or 0)>0 or multiply[id] or (id=='mask' and mask)
        assert(seen[id] == (expectedOn and true or nil),id)
    end
    assert(result.bonus == bonus and result.factor == factor)
    assert(result.score == math.floor((result.base+bonus)*factor))
end

local function reverse(ids)
    local out = {}
    for i=#ids,1,-1 do out[#out+1] = ids[i] end
    return out
end

-- Exhaust the original deterministic rules against the independent ledger.
-- The additional seeded effects are covered by chance_spec.
local fixedItems,fixedModules={unpack(R.list,1,36)},{unpack(R.modules,1,18)}
-- Deliberately overfill the resolver to exercise every interaction together.
-- Reuse compiled plans across rows, including active/inactive transitions.
for _,wild in ipairs({false,true}) do
    local items = {}
    for _,id in ipairs(fixedItems) do
        if wild or id~='mask' then items[#items+1] = id end
    end
    local plain = R.build(nil,wild and {'mask'} or {})
    local full = R.build('sail',items,fixedModules)
    local reversed = R.build('sail',reverse(items),reverse(fixedModules))
    assert(full.distinct == 6 and full.spins == 7 and full.edits == 3)
    assert(full.redSevens == 1 and full.starterBoost == 2)
    local function verify(a,b,c)
        local row = {a,b,c}
        local base,match = expected(row,wild)
        local kind = base==4 and 'miss' or base==14 and 'pair' or 'triple'
        local bare = R.evaluate(row,plain,1)
        assert(bare.score == base and bare.bonus == 0 and bare.factor == 1)
        local add,multiply,mask,on,best = itemLedger(row,wild,base)
        add.sail = base==14 and 6 or base>14 and 12 or 0
        add.gearbox = add.sail
        add.lens,add.coil,add.forge = best,on*5,(#items-on)*3
        add.pearl,add.chest = #items*2,12
        for spin=1,7 do
            local used,remaining = spin%3,math.max(0,4-spin)
            add.stardust,add.wrench = (a==5 and 6 or 0)+(b==5 and 6 or 0)+(c==5 and 6 or 0),used*10
            add.clock = (spin==2 or spin==4 or spin==6) and 9
            add.dice = (spin==3 or spin==6) and 16
            add.battery = spin*2
            multiply.gloves = used>0 and 1.5
            multiply.engine = spin==7 and 3
            multiply.compass = spin<=2 and 2
            multiply.moon = spin>=5 and 1.5
            for _,plan in ipairs({full,reversed}) do
                local result = R.evaluate(row,plan,spin,used,remaining)
                assert(result.base == base and result.match == match and result.kind == kind)
                for i,symbol in ipairs(row) do
                    local hit = symbol == match or (wild and symbol==5)
                    assert(result.mask[i] == hit and bare.mask[i] == hit)
                end
                verifyReceipt(result,add,multiply,mask)
            end
        end
        assert(row[1]==a and row[2]==b and row[3]==c)
    end
    for a=1,6 do
        for b=1,6 do
            for c=1,6 do verify(a,b,c) end
        end
    end
end
for _,id in ipairs(fixedItems) do assert(triggered[id],id) end
for _,id in ipairs(fixedModules) do
    if R.info[id].op~='setup' then assert(triggered[id],id) end
end

-- Compact examples pin down important edge cases without the full loadout.
local function score(want,row,gear,items,modules,spin,used,remaining)
    local result = R.evaluate(row,R.build(gear,items,modules),spin or 1,used,remaining)
    assert(result.score == want,'expected '..want..', got '..result.score)
    return result
end
local miss = {1,2,3}
score(47,{1,1,1},'sail')
score(20,{1,1,3},'sail')
score(65,miss,'diver',{'rainbow','scrap'})
score(14,{1,2,5},'diver',{'rainbow','mask'})
score(39,{5,6,3},nil,{'mask','scrap','anchor','seven','bell'})
score(70,{5,5,5},nil,{'mask','seven'})
score(225,{5,5,4},nil,{'mask','prism'},{'engine'},6)
score(49,{4,3,1},nil,{'bell','prism'},{'engine'},6)
score(4,miss,'helm',{}, {'stardust','gloves','wrench'},1,0,3)
score(42,miss,'helm',{}, {'stardust','gloves','wrench'},1,2,1)

-- Gearbox copies starter effects only, including the helm's extra edit.
assert(R.build('helm',{}, {'gearbox','magnet'}).edits == 5)
assert(R.build('helm',{}, {'magnet','gearbox'}).edits == 5)
score(58,{1,1,3},'sail',{'cherry'},{'gearbox','lens'})
score(24,miss,'diver',{}, {'gearbox','coil','forge','lens','chest','pearl'})
score(12,miss,'helm',{}, {'gearbox'},1,1,2)
score(4,miss,'helm',{}, {'gearbox'},1,0,4)

-- Wild and factor triggers count for the coil but cannot feed the lens.
-- A module's own points never count as item points or triggers.
score(40,{5,4,6},nil,{'mask','prism','twin'},{'coil','forge','lens'})
score(44,miss,nil,{'cone','twin'},{'coil','forge','pearl','chest'})
score(24,miss,nil,{'bell','seven'},{'chest','pearl','lens'})
score(4,miss,nil,{}, {'magnet','pearl','chest','lens','coil','forge'})
score(113,{3,3,3},nil,{'twin','shell','crab'})
score(16,miss,nil,{'lemon'})
score(27,{1,6,1},nil,{'mirror'})
score(67,{3,3,3},nil,{'crown'})
score(10,{2,5,4},nil,{'rainbow'})

-- Last-spin and last-three timing must move when the hourglass is installed.
for _,extra in ipairs({false,true}) do
    local plan = R.build(nil,{},extra and {'hourglass','moon','engine'} or {'moon','engine'})
    local limit = extra and 7 or 6
    assert(plan.spins == limit)
    for spin=1,limit do
        local result = R.evaluate(miss,plan,spin)
        assert(result.score == (spin==limit and 18 or spin>limit-3 and 6 or 4))
    end
end
print('OK: 6 starters, 87 items, 36 modules, 216 rows, wilds, 6/7 spins, receipts and order')
